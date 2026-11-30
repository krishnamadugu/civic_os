part of 'main.dart';

class _JourneyTracker {
  _JourneyTracker() {
    try {
      final saved = jsonDecode(readJourneyState() ?? '{}') as Json;
      values.addAll(saved.map((key, value) => MapEntry(key, value as String)));
    } on FormatException {
      values.clear();
    } on TypeError {
      values.clear();
    }
  }

  final values = <String, String>{};
  bool savedLocally = true;

  String get district => _districts.containsKey(values['district'])
      ? values['district']!
      : 'guntur';

  _Journey get journey => _Journey.values.firstWhere(
    (item) => item.name == values['journey'],
    orElse: () => _Journey.build,
  );

  String? get(String key) => values['$district/${journey.name}/$key'];

  void update(Map<String, String> changes) {
    values.addAll(changes);
    savedLocally = writeJourneyState(jsonEncode(values));
  }

  void record(Map<String, String> changes) => update({
    for (final entry in changes.entries)
      '$district/${journey.name}/${entry.key}': entry.value,
  });
}

const _stageStatuses = {
  'pending': 'To do',
  'working': 'In progress',
  'complete': 'Complete',
  'skip': 'Not applicable',
};
const _documentStatuses = {
  'missing': 'To collect',
  'ready': 'I have it',
  'requested': 'Requested in demo',
  'skip': 'Not applicable',
};
const _pickupWindows = {
  'morning': 'Morning · 9 am–12 pm',
  'afternoon': 'Afternoon · 2 pm–5 pm',
};
const _serviceTimeline = [
  (
    'Request saved',
    'The demo request records the district, property path and pickup preference.',
  ),
  (
    'Pickup recorded',
    'Simulates checking the document inventory and issuing a pickup receipt.',
  ),
  (
    'Work in progress',
    'Simulates coordinating with the relevant offices and tracking outstanding items.',
  ),
  (
    'Ready for return',
    'Simulates preparing the completed records and receipts for handover.',
  ),
  (
    'Handover complete',
    'Simulates returning the document bundle and closing the request.',
  ),
];

class _PropertyJourneyPage extends StatelessWidget {
  const _PropertyJourneyPage({
    super.key,
    required this.tracker,
    required this.change,
    required this.selectJourney,
    required this.openRelatedPage,
    this.concierge = false,
  });

  final _JourneyTracker tracker;
  final void Function(Map<String, String>) change;
  final ValueChanged<_Journey> selectJourney;
  final VoidCallback openRelatedPage;
  final bool concierge;

  String get district => _districts[tracker.district]!;
  List<_Stage> get stages => tracker.journey.stages;

  @override
  Widget build(BuildContext context) {
    final resolved = stages.where((stage) {
      final status = tracker.get(stage.id);
      return status == 'complete' || status == 'skip';
    }).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        panel(concierge ? 'Property Concierge' : 'Plan your property journey', [
          DropdownButtonFormField<_Journey>(
            key: ValueKey(tracker.journey),
            initialValue: tracker.journey,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Property journey'),
            items: [
              for (final journey in _Journey.values)
                DropdownMenuItem(
                  value: journey,
                  child: Text(journey.title, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (journey) => selectJourney(journey!),
          ),
          const SizedBox(height: 12),
          Text(
            concierge
                ? 'Request a fictional home pickup and follow the demo through document return.'
                : 'Use this planning checklist for $district. Confirm the authority, order and document requirements for your parcel.',
          ),
          TextButton(
            onPressed: openRelatedPage,
            child: Text(
              concierge ? 'Open Government process' : 'Open Property Concierge',
            ),
          ),
          if (!tracker.savedLocally)
            const _Notice(
              icon: Icons.info_outline,
              text:
                  'Browser storage is unavailable. Progress is saved for this session.',
            ),
        ]),
        if (concierge) _booking(context),
        panel('Journey progress', [
          Text('$resolved of ${stages.length} stages resolved'),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: resolved / stages.length,
            semanticsLabel: 'Journey progress',
          ),
          const SizedBox(height: 8),
          _guideLink(
            '$district district portal',
            _districtPortal(tracker.district),
          ),
          if (tracker.district == 'guntur')
            _guideLink(
              'Guntur municipal services',
              'https://guntur.cdma.ap.gov.in/services',
            ),
          if (!concierge)
            for (final (index, stage) in stages.indexed) _stage(index, stage),
        ]),
      ],
    );
  }

  Widget _stage(int index, _Stage stage) {
    final status = tracker.get(stage.id);
    return ExpansionTile(
      key: PageStorageKey(
        '${tracker.district}/${tracker.journey.name}/${stage.id}',
      ),
      tilePadding: EdgeInsets.zero,
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      title: Text('${index + 1}. ${stage.title}'),
      subtitle: Text(_stageStatuses[status] ?? 'To do'),
      children: [
        Text(stage.detail),
        if (stage.portal case (final title, final url)) _guideLink(title, url),
        const SizedBox(height: 12),
        _statusField(
          'Stage progress',
          _stageStatuses,
          status,
          (value) => change({stage.id: value}),
        ),
        const SizedBox(height: 12),
        const Text(
          'Document checklist',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _ResponsiveGrid(
          minColumnWidth: 280,
          children: [
            for (final (index, document) in stage.documents.indexed)
              _document(stage.id, index, document),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _document(String stage, int index, String document) {
    final id = '$stage/document/$index';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(document),
        const SizedBox(height: 4),
        _statusField(
          'Document status',
          _documentStatuses,
          tracker.get(id),
          (value) => change({id: value}),
        ),
        if (tracker.get(id) == 'requested')
          const Text('Added to your local concierge checklist.')
        else if (tracker.get(id) != 'ready' && tracker.get(id) != 'skip')
          TextButton(
            onPressed: () => change({id: 'requested'}),
            child: const Text('Request help obtaining it'),
          ),
      ],
    );
  }

  Widget _statusField(
    String label,
    Map<String, String> options,
    String? status,
    ValueChanged<String> setStatus,
  ) {
    final current = options.containsKey(status) ? status! : options.keys.first;
    return DropdownButtonFormField<String>(
      key: ValueKey(current),
      initialValue: current,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final option in options.entries)
          DropdownMenuItem(
            value: option.key,
            child: Text(option.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (value) => setStatus(value!),
    );
  }

  Widget _booking(BuildContext context) {
    final date = tracker.get('pickup-date');
    final milestone = (int.tryParse(tracker.get('pickup-status') ?? '') ?? 0)
        .clamp(0, _serviceTimeline.length - 1);
    return _ResponsiveGrid(
      minColumnWidth: 370,
      children: [
        panel('Home document pickup', [
          const Text(
            '₹1,499 example coordination fee',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Text(
            'Illustrative pricing. Government, lender and professional fees would be separate.',
          ),
          const SizedBox(height: 8),
          const Text(
            'This local demo does not take payments, collect addresses or dispatch anyone. Owners may still need to sign or attend when required.',
          ),
          const SizedBox(height: 12),
          if (date == null) ...[
            _statusField(
              'Preferred pickup window',
              _pickupWindows,
              tracker.get('pickup-window'),
              (value) => change({'pickup-window': value}),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => _pickDate(context),
              child: const Text('Choose date and save demo request'),
            ),
          ] else ...[
            Text(
              'Pickup preference · $date · ${_pickupWindows[tracker.get('pickup-window')] ?? _pickupWindows.values.first}',
            ),
            Text('Status · ${_serviceTimeline[milestone].$1}'),
          ],
        ]),
        panel('Service progress', [
          if (date == null)
            const Text('Save a demo pickup request to start tracking.')
          else ...[
            for (final (index, step) in _serviceTimeline.indexed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  index <= milestone
                      ? Icons.check_circle_outline
                      : Icons.circle_outlined,
                ),
                title: Text(step.$1),
                subtitle: Text(step.$2),
                selected: index == milestone,
              ),
            if (milestone + 1 < _serviceTimeline.length)
              OutlinedButton(
                onPressed: () => change({'pickup-status': '${milestone + 1}'}),
                child: const Text('Simulate next service update'),
              ),
          ],
        ]),
        panel('Requested documents', [
          for (final stage in stages)
            for (final (index, document) in stage.documents.indexed)
              if (tracker.get('${stage.id}/document/$index') == 'requested')
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(document),
                  subtitle: Text(stage.title),
                ),
          TextButton(
            onPressed: openRelatedPage,
            child: const Text('Manage document checklist'),
          ),
        ]),
      ],
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final district = tracker.district;
    final journey = tracker.journey;
    final today = DateUtils.dateOnly(DateTime.now());
    final date = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: today,
      lastDate: DateTime(today.year, today.month, today.day + 60),
      helpText: 'Choose a demo pickup date',
    );
    if (date == null ||
        !context.mounted ||
        tracker.district != district ||
        tracker.journey != journey) {
      return;
    }
    change({
      'pickup-date': date.toIso8601String().split('T').first,
      'pickup-window':
          tracker.get('pickup-window') ?? _pickupWindows.keys.first,
      'pickup-status': '0',
    });
  }
}
