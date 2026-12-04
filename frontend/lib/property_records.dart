part of 'main.dart';

const _recordFields = {
  'property_reference': (
    'Property reference',
    'A label used to link records to the same property.',
  ),
  'survey_number': (
    'Survey number',
    'An identifier for a parcel in land records. Compare it across records to make sure they describe the same plot.',
  ),
  'plot_area': (
    'Plot area',
    'The land area written in the record. Check the unit before comparing it with another record or with the plot measurements.',
  ),
  'document_date': (
    'Document date',
    'Helps you tell which record came first and spot an older copy.',
  ),
  'registration_reference': (
    'Registration reference',
    'The reference used to look up a registered document with the registration office.',
  ),
};

const _registrationHelp = {
  'collect': (
    'Gather records for this property',
    'Start with the deed or ownership record, parcel details and any tax or approval papers you already have. These give you something to compare before discussing a transaction.',
    'Open document register',
    5,
  ),
  'compare': (
    'Check that the records agree',
    'Compare the survey number, property reference and area. If anything differs, check the original records and ask the issuing office or a qualified reviewer to explain the difference.',
    'Review document details',
    5,
  ),
  'contact': (
    'Confirm the checklist with the registrar',
    'Ask the office that records property transactions which documents, fees and appointment steps apply. Keep the answer with your records so you know what to prepare.',
    null,
    null,
  ),
};

String _recordTitle(Json record, int index) {
  final reference = (record['fields'] as Json)['registration_reference'];
  return reference is String
      ? 'Registration record · $reference'
      : 'Property record ${index + 1}';
}

extension _PropertyRecords on _WorkspaceState {
  Widget documentScreen(Json values) => _WorkspaceSplit(
    primaryFirst: true,
    primary: _documentRegister(values, manage: true),
    aside: panel('Start with records you already have', [
      const Text(
        'Upload a fictional text record to preview details such as the survey number and plot area. Add a second record to see which values agree or need review.',
        style: TextStyle(color: muted, height: 1.45),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton.icon(
            icon: const Icon(Icons.upload_file_outlined, size: 18),
            label: const Text('Add a demo record'),
            onPressed: busy ? null : _uploadRecord,
          ),
          OutlinedButton(
            onPressed: () => go(6),
            child: const Text('Open registration'),
          ),
        ],
      ),
      const SizedBox(height: 16),
      const _DetailDisclosure(
        storageId: 'record-upload-guide',
        title: 'See a sample text file',
        icon: Icons.code,
        children: [
          Text(
            'Use a .txt file with one detail per line. Copy this fictional example to try an upload.',
          ),
          SizedBox(height: 8),
          SelectableText(
            'property_reference: DEMO-GUNTUR-120\n'
            'survey_number: DEMO-12\n'
            'plot_area: 120 yd2\n'
            'document_date: 2026-02-01\n'
            'registration_reference: DEMO-DEED-001',
            style: TextStyle(fontFamily: 'monospace', color: ink),
          ),
        ],
      ),
      TextButton.icon(
        onPressed: busy ? null : () => openOwnedProperty(propertyId!),
        icon: const Icon(Icons.support_agent_outlined, size: 18),
        label: const Text('Track paperwork with a captain'),
      ),
    ], icon: Icons.folder_open_outlined),
    support: _recordExamples(),
  );

  void _uploadRecord() {
    final id = propertyId;
    mutate(() async {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['txt'],
      );
      if (file == null) return;
      final size = await file.length();
      if (size == null || size > 256000) {
        throw Exception('Choose a text file of 256 KB or less.');
      }
      final bytes = await file.readAsBytes();
      if (bytes.length > 256000) {
        throw Exception('Choose a text file of 256 KB or less.');
      }
      await api.call(
        'properties/$id/documents',
        method: 'POST',
        body: {'text': _validatedDocumentText(bytes), 'synthetic': true},
      );
    });
  }

  Widget _documentRegister(Json values, {bool manage = false}) {
    final records = (values['documents'] as List? ?? []).cast<Json>();
    final checks = (values['checks'] as List? ?? []).cast<Json>();
    return panel('Document register', [
      Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _StatusTag(
            records.length == 1
                ? '1 saved record'
                : '${records.length} saved records',
            icon: Icons.description_outlined,
          ),
          const Text(
            'For the selected property',
            style: TextStyle(color: muted),
          ),
        ],
      ),
      const SizedBox(height: 14),
      if (records.isEmpty)
        const _Notice(
          icon: Icons.folder_open_outlined,
          text: 'This property has no attached records. Choose Add a demo record to compare the details from a fictional file.',
        ),
      for (final check in checks)
        if (check['conflict'] == true)
          _Notice(
            icon: Icons.compare_arrows_rounded,
            text:
                '${_recordFields[check['field']]?.$1 ?? label(check['field'])} differs between records. Compare the original details before marking the review complete.',
            tone: rust,
          )
        else if (const {
              'property_reference',
              'survey_number',
              'plot_area',
            }.contains(check['field']) &&
            (check['missing_or_unusable'] as List).isNotEmpty &&
            records.any(
              (record) =>
                  (record['fields'] as Json).containsKey(check['field']),
            ))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              '${_recordFields[check['field']]?.$1 ?? label(check['field'])} could not be compared in every record. Check the source if this detail matters.',
              style: const TextStyle(color: muted, height: 1.4),
            ),
          ),
      for (final (index, record) in records.indexed)
        _record(record, index, manage: manage),
      if (!manage)
        OutlinedButton.icon(
          onPressed: () => go(5),
          icon: const Icon(Icons.folder_open_outlined, size: 18),
          label: Text(
            records.isEmpty
                ? 'Add a record in Documents'
                : 'Manage records in Documents',
          ),
        ),
    ], icon: Icons.folder_copy_outlined);
  }

  Widget _record(Json record, int index, {required bool manage}) {
    final fields = record['fields'] as Json;
    final confirmed = record['confirmed'] as List;
    final docId = record['id'] as String;
    final id = propertyId;
    final attachment = 'properties/$id/documents/$docId';
    final review = record['review_required'] == true;
    return _DetailDisclosure(
      storageId: 'record/$id/$docId',
      icon: Icons.description_outlined,
      title: _recordTitle(record, index),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Wrap(
          spacing: 8,
          runSpacing: 5,
          children: [
            if (fields['document_date'] case final String date)
              _StatusTag(date, tone: muted),
            _StatusTag(
              review
                  ? 'Extraction needs review'
                  : '${confirmed.length} of ${fields.length} fields checked',
              tone: review ? rust : accentGreen,
            ),
          ],
        ),
      ),
      children: [
        if (review)
          const _Notice(
            icon: Icons.info_outline,
            text: 'Some details could not be read reliably. Compare the extracted fields with your original demo record.',
            tone: rust,
          ),
        for (final entry in fields.entries) ...[
          const Divider(),
          Text(
            _recordFields[entry.key]?.$1 ?? label(entry.key),
            style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
          ),
          SelectableText(
            entry.value.toString(),
            style: const TextStyle(fontSize: 18, height: 1.4),
          ),
          if (_recordFields[entry.key] case (_, final String explanation))
            Text(
              explanation,
              style: const TextStyle(color: muted, height: 1.4),
            ),
          if (confirmed.contains(entry.key))
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: _StatusTag('Checked against record', icon: Icons.check),
            )
          else if (manage)
            TextButton.icon(
              onPressed: busy
                  ? null
                  : () => mutate(() async {
                      await api.call(
                        '$attachment/confirm',
                        method: 'POST',
                        body: {'field': entry.key},
                      );
                    }),
              icon: const Icon(Icons.check, size: 18),
              label: const Text('Mark field as checked'),
            ),
        ],
        if (manage) ...[
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: busy ? null : () => _removeRecord(attachment),
            icon: const Icon(Icons.delete_outline, size: 18),
            label: const Text('Remove demo record'),
            style: TextButton.styleFrom(foregroundColor: rust),
          ),
        ],
      ],
    );
  }

  Future<void> _removeRecord(String attachment) async {
    final remove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove this record?'),
        content: const Text(
          'This removes the saved details and their field checks from the selected property.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove record'),
          ),
        ],
      ),
    );
    if (remove == true && mounted) {
      await mutate(() async {
        await api.call(attachment, method: 'DELETE');
      });
    }
  }

  Widget registration(Json values) {
    final steps = (values['steps'] as List).cast<Json>();
    final complete = steps.where((step) => step['complete'] == true).length;
    final next = steps.indexWhere((step) => step['suggested_next'] == true);
    final checklist = panel('Prepare for registration', [
      const Text(
        'Registration is how a property transaction is recorded with the registration office. Use these demo steps to organize your paperwork and questions.',
        style: TextStyle(color: muted, height: 1.45),
      ),
      const SizedBox(height: 14),
      for (final (index, step) in steps.indexed)
        _registrationStep(
          step,
          index,
          steps,
          values['authority_url'] as String?,
          open: index == next,
        ),
      TextButton.icon(
        onPressed: () => go(7),
        icon: const Icon(Icons.account_tree_outlined, size: 18),
        label: const Text('See what to do first'),
      ),
    ], icon: Icons.checklist_rounded);
    final authority = values['authority_url'] as String?;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _registrationNextStep(
          next < 0 ? null : steps[next],
          authority,
          complete: complete,
          total: steps.length,
        ),
        checklist,
        _PaperworkHandoff(
          register: values,
          openRecords: () => go(5),
          openConcierge: busy ? null : () => openOwnedProperty(propertyId!),
        ),
        _documentRegister(values),
        _recordExamples(wideLayout: true),
      ],
    );
  }

  Widget _registrationNextStep(
    Json? step,
    String? authority, {
    required int complete,
    required int total,
  }) {
    final id = step?['id'];
    final guidance = _registrationHelp[id];
    final description = switch (id) {
      'collect' => 'Add the records you already have so you can compare details such as the plot number and area.',
      'compare' => 'Check that the area and property details agree before you ask about registering a transaction.',
      'contact' => 'Ask the registrar which records, fees and appointments apply to the transaction.',
      _ when total > 0 && complete == total => 'You’ve finished the demo checklist. Review the saved records or check which documents apply with the registration office.',
      _ => null,
    };
    final done = total > 0 && complete == total;
    return panel('What to do next', [
      if (total > 0) ...[
        _StatusTag(
          '$complete of $total steps complete',
          icon: done ? Icons.check_circle_outline : Icons.checklist_rounded,
          tone: done ? successGreen : accentGreen,
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: complete / total,
          borderRadius: BorderRadius.circular(8),
          minHeight: 5,
          semanticsLabel: 'Registration checklist progress',
        ),
        const SizedBox(height: 14),
      ],
      Text(
        guidance?.$1 ??
            step?['title'] as String? ??
            (done ? 'Demo checklist complete' : 'Review the checklist'),
        style: const TextStyle(
          color: accentGreen,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      if (description != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Text(
              description,
              style: const TextStyle(color: muted, height: 1.45),
            ),
          ),
        ),
      const SizedBox(height: 12),
      if (guidance case (_, _, final String action, final int page))
        FilledButton(onPressed: () => go(page), child: Text(action))
      else if ((done || id == 'contact') && authority != null)
        _guideLink('Open Guntur District Registrar', authority),
    ], icon: Icons.arrow_forward_rounded);
  }

  Widget _registrationStep(
    Json step,
    int index,
    List<Json> steps,
    String? authority, {
    required bool open,
  }) {
    final guidance = _registrationHelp[step['id']];
    final complete = step['complete'] == true;
    final next = step['suggested_next'] == true;
    final prerequisites = steps.where(
      (prior) =>
          (step['suggested_dependencies'] as List? ?? []).contains(prior['id']),
    );
    return _DetailDisclosure(
      storageId: 'registration/$propertyId/${step['id']}',
      highlighted: next,
      initiallyExpanded: open,
      icon: complete ? Icons.check_circle_outline : Icons.circle_outlined,
      title: '${index + 1}. ${guidance?.$1 ?? step['title']}',
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Align(
          alignment: Alignment.centerLeft,
          child: _StatusTag(
            complete
                ? 'Complete'
                : next
                ? 'Can start now'
                : 'Gather records first',
            tone: complete ? successGreen : (next ? accentGreen : muted),
          ),
        ),
      ),
      children: [
        if (guidance != null)
          Text(guidance.$2, style: const TextStyle(color: muted, height: 1.45)),
        for (final prior in prerequisites)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Suggested first step · ${_registrationHelp[prior['id']]?.$1 ?? prior['title']}',
            ),
          ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (guidance case (_, _, final String action, final int page))
              OutlinedButton(onPressed: () => go(page), child: Text(action)),
            if (step['id'] == 'contact' && authority != null)
              _guideLink('Guntur District Registrar', authority),
            if (!complete)
              FilledButton.tonal(
                onPressed: busy
                    ? null
                    : () => mutate(() async {
                        await api.call(
                          'properties/$propertyId/registration/${step['id']}',
                          method: 'POST',
                        );
                      }),
                child: const Text('Mark step as complete'),
              ),
          ],
        ),
      ],
    );
  }

  Widget dependencyGraph(Json values) {
    final graph = values['graph'] as Json;
    final steps = {
      for (final step in (values['steps'] as List).cast<Json>())
        step['id']: step,
    };
    String title(Object? id) =>
        _registrationHelp[id]?.$1 ?? steps[id]?['title']?.toString() ?? 'Step';
    return _WorkspaceSplit(
      primaryFirst: true,
      primary: panel('What to do first', [
        const Text(
          'Some tasks are easier after you have the paperwork in front of you. Use the suggested order below to plan your review.',
          style: TextStyle(color: muted, height: 1.45),
        ),
        const SizedBox(height: 14),
        if (graph['status'] == 'unknown' ||
            graph['status'] == 'conflicting_rules')
          const _Notice(
            icon: Icons.info_outline,
            text: 'The suggested order could not be resolved. You can still review the registration checklist.',
            tone: rust,
          ),
        for (final edge in (graph['edges'] as List).cast<Json>())
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Notice(
                icon: Icons.folder_open_outlined,
                text: title(edge['from']),
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(left: 14, bottom: 8),
                  child: Icon(
                    Icons.arrow_downward,
                    color: accentGreen,
                    semanticLabel: 'Then',
                  ),
                ),
              ),
              _Notice(icon: Icons.fact_check_outlined, text: title(edge['to'])),
            ],
          ),
        const SizedBox(height: 6),
        FilledButton.tonal(
          onPressed: () => go(6),
          child: const Text('Open registration checklist'),
        ),
      ], icon: Icons.account_tree_outlined),
      aside: panel('What you can start now', [
        for (final step in steps.values.where(
          (step) => step['suggested_next'] == true,
        )) ...[
          Text(
            title(step['id']),
            style: const TextStyle(fontWeight: FontWeight.w700, color: ink),
          ),
          if (_registrationHelp[step['id']]?.$2 case final String detail)
            Text(detail, style: const TextStyle(color: muted, height: 1.45)),
          const SizedBox(height: 12),
        ],
        if (!steps.values.any((step) => step['suggested_next'] == true))
          const Text('Open the checklist to review the status of your steps.'),
      ], icon: Icons.playlist_play_rounded),
    );
  }
}

Widget _recordExamples({bool wideLayout = false}) {
  final examples = <Widget>[
    for (final (title, detail) in const [
      (
        'Sale deed',
        'Records the transfer and describes the property and the parties. Compare its reference and parcel details with your other records.',
      ),
      (
        'Encumbrance certificate (EC)',
        'Summarizes entries found for a property over a search period. It helps a reviewer look for registered transactions or charges that need follow-up.',
      ),
      (
        'Survey sketch or plot plan',
        'Shows the recorded parcel shape and boundaries. Use it when comparing the land on site with the description in the deed.',
      ),
      (
        'Property tax or vacant land tax record',
        'Shows the local tax account, assessment or payment history. It helps identify the account and any amounts to verify with the local body.',
      ),
      (
        'Approved building plan and occupancy record',
        'The approved plan shows what the authority permitted to be built. An occupancy certificate records permission to occupy a building where applicable.',
      ),
    ])
      _DetailDisclosure(
        storageId: 'record-example/$title',
        icon: Icons.info_outline,
        title: title,
        children: [
          Text(detail, style: const TextStyle(color: muted, height: 1.45)),
        ],
      ),
  ];
  return panel('Common property records', [
    const Text(
      'Open a record to see what it contains and when it helps. Confirm which records apply with the relevant office.',
      style: TextStyle(color: muted, height: 1.45),
    ),
    const SizedBox(height: 12),
    if (wideLayout)
      _ResponsiveGrid(
        minColumnWidth: 340,
        columnSlots: 2,
        gap: 12,
        children: examples,
      )
    else
      ...examples,
    _guideLink(
      'AP Seva · Encumbrance certificate guide',
      'https://apseva.ap.gov.in/assets/User-Manuals/Encumbrance-Certificate.pdf#page=5',
    ),
    _guideLink(
      'India Code · Real Estate Act definitions',
      'https://www.indiacode.nic.in/indiacode/handle/123456789/2158?view_type=browse',
    ),
  ], icon: Icons.menu_book_outlined);
}
