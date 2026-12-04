part of 'main.dart';

class _HandoffTask {
  const _HandoffTask(
    this.id,
    this.title,
    this.action, {
    this.comparison = const [],
  });

  final String id;
  final String title;
  final String action;
  final List<(String, String)> comparison;
}

class _PaperworkHandoff extends StatelessWidget {
  const _PaperworkHandoff({
    required this.register,
    required this.openRecords,
    this.openConcierge,
    this.isIncluded,
    this.include,
  });

  final Json register;
  final VoidCallback openRecords;
  final VoidCallback? openConcierge;
  final bool Function(String id)? isIncluded;
  final void Function(String id, bool included)? include;

  List<_HandoffTask> _tasks(List<Json> records) {
    if (records.isEmpty) {
      return const [
        _HandoffTask(
          'collect',
          'Collect a first record',
          'Add a fictional deed or tax record in Documents.',
        ),
      ];
    }

    final tasks = <_HandoffTask>[
      if (records.length == 1)
        const _HandoffTask(
          'compare',
          'Add another record to compare',
          'Gather a second fictional record for the same property.',
        ),
      if (records.any((record) => record['review_required'] == true))
        const _HandoffTask(
          'extraction',
          'Check the extracted details',
          'Open the records marked for extraction review and compare them with the original files.',
        ),
    ];
    final checks = (register['checks'] as List? ?? []).cast<Json>();
    for (final field in const [
      'property_reference',
      'survey_number',
      'plot_area',
    ]) {
      final check = checks
          .where((check) => check['field'] == field)
          .firstOrNull;
      if (check == null) continue;
      final name = _recordFields[field]!.$1;
      if (check['conflict'] == true) {
        tasks.add(
          _HandoffTask(
            field,
            '$name differs across records',
            'Compare the original records and ask which value needs to be corrected.',
            comparison: [
              for (final (index, record) in records.indexed)
                if ((record['fields'] as Json)[field] case final String value)
                  (_recordTitle(record, index), value),
            ],
          ),
        );
      } else if ((check['missing_or_unusable'] as List? ?? []).isNotEmpty) {
        tasks.add(
          _HandoffTask(
            field,
            '$name needs more evidence',
            'Check the original paperwork for missing or unreadable values.',
          ),
        );
      } else if ((check['awaiting_confirmation'] as List? ?? []).isNotEmpty) {
        tasks.add(
          _HandoffTask(
            field,
            'Confirm the ${name.toLowerCase()} values',
            'Open each record in Documents and mark the value once you’ve checked it.',
          ),
        );
      }
    }
    return tasks;
  }

  Future<void> _copy(
    BuildContext context,
    List<_HandoffTask> selected,
    int recordCount,
  ) async {
    final text = [
      'CivicOS fictional paperwork handoff',
      '$recordCount attached demo records.',
      'Follow-up requests:',
      for (final task in selected) '- ${task.title}. ${task.action}',
    ].join('\n');
    try {
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) _showToast(context, 'Demo handoff copied.');
    } catch (_) {
      if (context.mounted) {
        _showToast(context, 'Could not copy the demo handoff.', error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final records = (register['documents'] as List? ?? []).cast<Json>();
    final tasks = _tasks(records);
    final selected = tasks
        .where((task) => isIncluded?.call(task.id) == true)
        .toList();
    return panel('Paperwork handoff', [
      Text(
        include == null
            ? 'See which details need attention before you plan the next step.'
            : 'Select the follow-up tasks for your demo Captain. Your choices stay in this browser.',
        style: const TextStyle(color: muted),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _StatusTag(
            '${records.length} attached demo records',
            icon: Icons.description_outlined,
          ),
          _StatusTag(
            tasks.isEmpty
                ? 'No open document checks shown'
                : '${tasks.length} follow-up ${tasks.length == 1 ? 'task' : 'tasks'}',
            icon: tasks.isEmpty
                ? Icons.check_circle_outline
                : Icons.playlist_add_check,
            tone: tasks.isEmpty ? successGreen : accentGreen,
          ),
        ],
      ),
      const SizedBox(height: 12),
      if (tasks.isEmpty)
        const Text(
          'The demo found no open checks for the plot identifiers and area shown here. Confirm the official document checklist separately.',
        ),
      for (final task in tasks)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: task.comparison.isNotEmpty
                ? Color.alphaBlend(rust.withValues(alpha: .045), cream)
                : paper,
            shape: RoundedRectangleBorder(
              side: const BorderSide(color: line),
              borderRadius: BorderRadius.circular(10),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (include case final setIncluded?)
                  CheckboxListTile(
                    value: isIncluded?.call(task.id) == true,
                    onChanged: (value) => setIncluded(task.id, value ?? false),
                    title: Text(task.title),
                    subtitle: Text(task.action),
                    controlAffinity: ListTileControlAffinity.leading,
                  )
                else
                  ListTile(
                    leading: Icon(
                      task.comparison.isNotEmpty
                          ? Icons.compare_arrows
                          : Icons.checklist,
                      color: task.comparison.isNotEmpty ? rust : accentGreen,
                    ),
                    title: Text(task.title),
                    subtitle: Text(task.action),
                  ),
                if (task.comparison.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final (record, value) in task.comparison)
                          _StatusTag('$record · $value', tone: rust),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: openRecords,
            icon: const Icon(Icons.folder_open_outlined),
            label: const Text('Open records in Documents'),
          ),
          if (openConcierge != null)
            FilledButton.tonalIcon(
              onPressed: openConcierge,
              icon: const Icon(Icons.support_agent_outlined),
              label: const Text('Prepare a Captain handoff'),
            ),
          if (include != null && tasks.isNotEmpty)
            FilledButton.tonalIcon(
              onPressed: selected.isEmpty
                  ? null
                  : () => _copy(context, selected, records.length),
              icon: const Icon(Icons.copy_outlined),
              label: Text(
                selected.isEmpty
                    ? 'Copy handoff'
                    : 'Copy handoff (${selected.length})',
              ),
            ),
        ],
      ),
    ], icon: Icons.assignment_outlined);
  }
}

class _ConciergeHandoff extends StatefulWidget {
  const _ConciergeHandoff({
    required this.api,
    required this.propertyId,
    required this.openRecords,
    required this.isIncluded,
    required this.include,
  });

  final CivicApi api;
  final String propertyId;
  final VoidCallback openRecords;
  final bool Function(String) isIncluded;
  final void Function(String, bool) include;

  @override
  State<_ConciergeHandoff> createState() => _ConciergeHandoffState();
}

class _ConciergeHandoffState extends State<_ConciergeHandoff> {
  late Future<dynamic> register = _load();

  Future<dynamic> _load() {
    final request = widget.api.call(
      'properties/${widget.propertyId}/documents',
    );
    request.ignore();
    return request;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<dynamic>(
    future: register,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return panel('Paperwork handoff', [
          const LinearProgressIndicator(
            semanticsLabel: 'Loading saved records',
          ),
        ], icon: Icons.assignment_outlined);
      }
      if (snapshot.hasError) {
        return panel('Paperwork handoff', [
          const Text('Could not load this property’s document checks.'),
          TextButton(
            onPressed: () => setState(() => register = _load()),
            child: const Text('Retry document checks'),
          ),
        ], icon: Icons.assignment_outlined);
      }
      return _PaperworkHandoff(
        register: snapshot.requireData as Json,
        openRecords: widget.openRecords,
        isIncluded: widget.isIncluded,
        include: widget.include,
      );
    },
  );
}
