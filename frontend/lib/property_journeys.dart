part of 'main.dart';

const _demoCoordinationFee = '₹1,499';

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

  _Region get region => values['state'] == _Region.telangana.name
      ? _Region.telangana
      : _Region.andhra;

  // Keep the existing Andhra Pradesh key and journey records.
  String get districtKey =>
      region == _Region.andhra ? 'district' : 'tg-district';
  String get district => region.districts.containsKey(values[districtKey])
      ? values[districtKey]!
      : region.defaultDistrict;

  String get districtName => region.districts[district]!;
  bool get isGuntur => region == _Region.andhra && district == 'guntur';
  String? get ownedProperty => values['owned-property'];

  String get _journeyKey {
    final regionPrefix = region == _Region.andhra ? '' : '${region.name}/';
    final propertySuffix = journey == _Journey.owned
        ? '/${ownedProperty ?? ""}'
        : '';
    return '$regionPrefix$district/${journey.name}$propertySuffix';
  }

  _Journey get journey => _Journey.values.firstWhere(
    (item) => item.name == values['journey'],
    orElse: () => _Journey.build,
  );

  String? get(String key) => values['$_journeyKey/$key'];

  void update(Map<String, String> changes) {
    values.addAll(changes);
    savedLocally = writeJourneyState(jsonEncode(values));
  }

  void record(Map<String, String> changes) => update({
    for (final entry in changes.entries)
      '$_journeyKey/${entry.key}': entry.value,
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
    required this.registry,
    required this.ownedProperties,
    required this.addOwnedProperty,
    required this.openOwnedDocuments,
    required this.selectOwnedProperty,
    required this.openDirectory,
    required this.change,
    required this.selectJourney,
    required this.openRelatedPage,
    this.concierge = false,
  });

  final _JourneyTracker tracker;
  final _ProviderRegistry registry;
  final Map<String, String> ownedProperties;
  final VoidCallback addOwnedProperty;
  final ValueChanged<String> openOwnedDocuments;
  final ValueChanged<String> selectOwnedProperty;
  final VoidCallback openDirectory;
  final void Function(Map<String, String>) change;
  final ValueChanged<_Journey> selectJourney;
  final VoidCallback openRelatedPage;
  final bool concierge;

  String get district => tracker.districtName;
  List<_Stage> get stages => _stagesFor(tracker.region, tracker.journey);

  @override
  Widget build(BuildContext context) {
    final owned = tracker.journey == _Journey.owned;
    final selected = ownedProperties.containsKey(tracker.ownedProperty)
        ? tracker.ownedProperty
        : null;
    final canTrack = !owned || selected != null;
    final pending = stages.where((stage) {
      final status = tracker.get(stage.id);
      return status != 'complete' && status != 'skip';
    }).toList();
    final resolved = stages.length - pending.length;
    final next = pending.firstOrNull;
    final progress = _progress(resolved, next);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        panel(
          concierge ? 'Your concierge request' : 'Plan your property journey',
          [
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: _ResponsiveGrid(
                  minColumnWidth: 310,
                  children: [
                    DropdownButtonFormField<_Journey>(
                      key: ValueKey(tracker.journey),
                      initialValue: tracker.journey,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Property journey',
                      ),
                      items: [
                        for (final journey in _Journey.values)
                          DropdownMenuItem(
                            value: journey,
                            child: Text(
                              journey.title,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (journey) => selectJourney(journey!),
                    ),
                    if (owned && ownedProperties.isNotEmpty)
                      DropdownButtonFormField<String>(
                        initialValue: selected,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Saved property',
                        ),
                        items: [
                          for (final entry in ownedProperties.entries)
                            DropdownMenuItem(
                              value: entry.key,
                              child: Text(entry.value),
                            ),
                        ],
                        onChanged: (id) => selectOwnedProperty(id!),
                      ),
                  ],
                ),
              ),
            ),
            if (owned) ...[
              if (!canTrack)
                TextButton(
                  onPressed: addOwnedProperty,
                  child: const Text('Add an existing property'),
                ),
              if (selected != null)
                TextButton(
                  onPressed: () => openOwnedDocuments(selected),
                  child: const Text('Manage property documents'),
                ),
            ],
            const SizedBox(height: 12),
            Text(
              concierge
                  ? 'Request a fictional home pickup and follow the demo through document return.'
                  : 'Use this planning checklist for $district, ${tracker.region.title}. Confirm the authority, order and document requirements for your parcel.',
            ),
            TextButton(
              onPressed: openRelatedPage,
              child: Text(
                concierge
                    ? 'Open Government process'
                    : 'Open Property Concierge',
              ),
            ),
            if (!tracker.savedLocally)
              const _Notice(
                icon: Icons.info_outline,
                text: 'Browser storage is unavailable. Progress is saved for this session.',
              ),
          ],
          icon: Icons.tune_outlined,
        ),
        if (concierge && selected != null)
          _ConciergeHandoff(
            api: registry.api,
            propertyId: selected,
            openRecords: () => openOwnedDocuments(selected),
            isIncluded: (id) => tracker.get('handoff/$id') == 'yes',
            include: (id, included) =>
                change({'handoff/$id': included ? 'yes' : 'no'}),
          ),
        if (canTrack && concierge) _booking(context, progress),
        if (canTrack && !concierge)
          _WorkspaceSplit(
            primary: panel('Approval checklist', [
              for (final (index, stage) in stages.indexed)
                _stage(index, stage, next?.id == stage.id),
            ], icon: Icons.checklist_outlined),
            aside: progress,
            support: _officialLinks(),
          ),
      ],
    );
  }

  Widget _progress(int resolved, _Stage? next) => panel('Journey progress', [
    Row(
      children: [
        SizedBox.square(
          dimension: 46,
          child: CircularProgressIndicator(
            value: resolved / stages.length,
            strokeWidth: 5,
            strokeCap: StrokeCap.round,
            backgroundColor: sageTint,
            semanticsLabel: 'Journey progress',
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            '$resolved of ${stages.length} stages resolved',
            style: const TextStyle(
              color: ink,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
        ),
      ],
    ),
    const SizedBox(height: 14),
    _StatusTag(
      next == null ? 'Checklist resolved' : 'Next step',
      icon: next == null ? Icons.check_circle_outline : Icons.arrow_forward,
    ),
    if (next != null)
      Padding(
        padding: const EdgeInsets.only(top: 7),
        child: Text(
          next.title,
          style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
        ),
      ),
  ], icon: Icons.donut_large_outlined);

  Widget _officialLinks() => panel('Official sources', [
    _guideLink(
      '$district district portal',
      tracker.region.districtPortal(tracker.district),
    ),
    if (tracker.isGuntur)
      _guideLink(
        'Guntur municipal services',
        'https://guntur.cdma.ap.gov.in/services',
      ),
    if (tracker.region == _Region.telangana && tracker.district == 'hyderabad')
      _guideLink('GHMC services', 'https://www.ghmc.gov.in/'),
  ], icon: Icons.account_balance_outlined);

  Widget _stage(int index, _Stage stage, bool next) {
    final status = tracker.get(stage.id);
    final (tone, icon) = switch (status) {
      'complete' => (successGreen, Icons.check_circle_outline),
      'skip' => (muted, Icons.remove_circle_outline),
      'working' => (const Color(0xff714717), Icons.timelapse_outlined),
      _ => (muted, Icons.circle_outlined),
    };
    return _DetailDisclosure(
      storageId:
          '${tracker.district}/${tracker.journey.name}/${tracker.ownedProperty}/${stage.id}',
      highlighted: next,
      icon: icon,
      title: '${index + 1}. ${stage.title}',
      subtitle: Align(
        alignment: Alignment.centerLeft,
        child: _StatusTag(_stageStatuses[status] ?? 'To do', tone: tone),
      ),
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
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(document, style: const TextStyle(fontWeight: FontWeight.w700)),
            if (_journeyDocumentHelp[document] case final String detail)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  detail,
                  style: const TextStyle(color: muted, height: 1.4),
                ),
              ),
            const SizedBox(height: 10),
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
        ),
      ),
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

  Map<String, String> get _captains => {
    for (final captain in registry.verified)
      if (captain.region == tracker.region &&
          captain.role == _PartnerRole.captain)
        captain.id: captain.name,
  };

  Widget _booking(BuildContext context, Widget progress) {
    final date = tracker.get('pickup-date');
    final captains = _captains;
    final captainId = tracker.get('pickup-captain');
    final specialists = {
      'none': 'No specialist',
      for (final partner in registry.verified)
        if (partner.region == tracker.region &&
            partner.role != _PartnerRole.captain)
          partner.id: '${partner.name} · ${partner.role.title}',
    };
    final specialistId = tracker.get('pickup-specialist');
    final milestone = (int.tryParse(tracker.get('pickup-status') ?? '') ?? 0)
        .clamp(0, _serviceTimeline.length - 1);
    return _WorkspaceSplit(
      primaryFirst: true,
      primary: panel('Home document pickup', [
        const Text(
          '$_demoCoordinationFee example coordination fee',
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
          if (captains.isEmpty)
            const _Notice(
              icon: Icons.info_outline,
              text: 'No verified demo captains are available in this state.',
            )
          else
            _statusField(
              'Choose a captain',
              captains,
              captainId,
              (value) => change({'pickup-captain': value}),
            ),
          const SizedBox(height: 12),
          _statusField(
            'Specialist support (optional)',
            specialists,
            specialistId,
            (value) => change({'pickup-specialist': value}),
          ),
          TextButton(
            onPressed: openDirectory,
            child: const Text('Browse verified demo partners'),
          ),
          const SizedBox(height: 12),
          _statusField(
            'Preferred pickup window',
            _pickupWindows,
            tracker.get('pickup-window'),
            (value) => change({'pickup-window': value}),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: captains.isEmpty ? null : () => _pickDate(context),
            child: const Text('Choose date and save demo request'),
          ),
        ] else ...[
          Text(
            'Pickup preference · $date · ${_pickupWindows[tracker.get('pickup-window')] ?? _pickupWindows.values.first}',
          ),
          if (captainId != null)
            Text('Captain · ${captains[captainId] ?? 'Demo captain'}'),
          if (specialistId != null && specialistId != 'none')
            Text(
              'Specialist · ${specialists[specialistId] ?? 'Demo specialist'}',
            ),
          Text('Status · ${_serviceTimeline[milestone].$1}'),
        ],
      ]),
      aside: panel('Service progress', [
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
              selectedTileColor: sageTint,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          if (milestone + 1 < _serviceTimeline.length)
            OutlinedButton(
              onPressed: () => change({'pickup-status': '${milestone + 1}'}),
              child: const Text('Simulate next service update'),
            ),
        ],
      ]),
      support: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
          progress,
          _officialLinks(),
        ],
      ),
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final region = tracker.region;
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
        tracker.region != region ||
        tracker.district != district ||
        tracker.journey != journey) {
      return;
    }
    final captains = _captains;
    final chosen = tracker.get('pickup-captain');
    change({
      'pickup-captain': captains.containsKey(chosen)
          ? chosen!
          : captains.keys.first,
      'pickup-date': date.toIso8601String().split('T').first,
      'pickup-window':
          tracker.get('pickup-window') ?? _pickupWindows.keys.first,
      'pickup-status': '0',
    });
  }
}
