part of 'main.dart';

extension _RuleReview on _WorkspaceState {
  Widget amendment(Json values) {
    final review = section == 12;
    final approval = values['approval'] as Json?;
    final ready = values['candidate'] != null;
    final rawDate = values['effective_from'] as String;
    final date = DateTime.tryParse(rawDate);
    final effectiveDate = date == null
        ? rawDate
        : MaterialLocalizations.of(context).formatFullDate(date);
    final changes = (values['changes'] as List).cast<Json>();
    final impact = (values['projected_changes'] as List).cast<Json>();

    return _WorkspaceSplit(
      primaryFirst: true,
      primary: panel('What changed', [
        const Text(
          'The front setback is the space between the road-facing plot boundary and the proposed building. This demo change increases the minimum space the report checks for.',
          style: TextStyle(color: muted, height: 1.45),
        ),
        const SizedBox(height: 14),
        for (final change in changes) _amendmentChange(change),
        if (changes.isEmpty)
          const Text('There is no archived rule change to compare.'),
        if (!review) ...[
          const Divider(),
          const SizedBox(height: 8),
          const Text(
            'Effect on saved demo properties',
            style: TextStyle(color: ink, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          if (impact.isEmpty)
            const Text('No saved property changes result for this rule.')
          else
            for (final change in impact)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(change['property'] as String),
                subtitle: Text(
                  '${_reviewOutcome(change['before'])} → ${_reviewOutcome(change['after'])}',
                ),
              ),
        ],
      ], icon: Icons.difference_outlined),
      aside: panel('Which rule will reports use?', [
        _StatusTag(
          approval != null
              ? 'Updated rule active in the demo'
              : ready
              ? 'Ready to review'
              : 'Earlier rule active in the demo',
          icon: approval != null
              ? Icons.verified_outlined
              : Icons.history_outlined,
        ),
        const SizedBox(height: 12),
        Text(
          approval != null
              ? 'Demo reports dated on or after $effectiveDate use the updated minimum. Earlier reports still use the original minimum.'
              : 'Demo reports keep using the original minimum until you activate the update. Activation applies the new minimum to reports dated on or after $effectiveDate.',
          style: const TextStyle(color: muted, height: 1.45),
        ),
        const SizedBox(height: 8),
        const Text(
          'A saved demo property with a prior approval or pending application can still need review under the updated rule.',
          style: TextStyle(color: muted, height: 1.45),
        ),
        if (approval?['rule']?['reviewer'] case final String reviewer) ...[
          const SizedBox(height: 8),
          Text('Recorded by $reviewer'),
        ],
        const SizedBox(height: 16),
        if (!review)
          FilledButton.tonalIcon(
            onPressed: () => go(12),
            icon: const Icon(Icons.rate_review_outlined, size: 18),
            label: const Text('Open rule review'),
          )
        else if (widget.admin && changes.isNotEmpty && approval == null)
          FilledButton(
            onPressed: busy
                ? null
                : ready
                ? approve
                : _prepareAmendment,
            child: Text(
              ready
                  ? 'Activate updated demo rule'
                  : 'Prepare update for review',
            ),
          ),
        if (review && !widget.admin && approval == null)
          const Text('A demo admin can prepare and activate this update.'),
        if (review)
          TextButton.icon(
            onPressed: () => go(9),
            icon: const Icon(Icons.analytics_outlined, size: 18),
            label: const Text('See effect on saved properties'),
          ),
        TextButton.icon(
          onPressed: () => go(11),
          icon: const Icon(Icons.inventory_2_outlined, size: 18),
          label: const Text('Open rule archives'),
        ),
      ], icon: Icons.fact_check_outlined),
    );
  }

  void _prepareAmendment() => mutate(() async {
    await api.call('amendment/import', method: 'POST');
  });

  Widget _amendmentChange(Json change) {
    final before = change['before'] as Json?;
    final after = change['after'] as Json?;
    final original = _frontMinimum(before?['text']);
    final updated = _frontMinimum(after?['text']);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (change['clause'] == 'front' &&
            original != null &&
            updated != null) ...[
          _ResponsiveGrid(
            minColumnWidth: 235,
            children: [
              _minimumCard('Earlier minimum', original, false),
              _minimumCard('Updated minimum', updated, true),
            ],
          ),
          const SizedBox(height: 14),
          if (updated > original) ...[
            _Notice(
              icon: Icons.straighten,
              text:
                  'Example: a ${_metres((original + updated) / 2)} m front setback meets the earlier minimum and falls short of the updated minimum.',
            ),
          ],
        ],
        _DetailDisclosure(
          storageId: 'amendment/${change['clause']}',
          title:
              'Read the archived rule text · ${change['clause'] == 'front' ? 'Front setback' : label(change['clause'])}',
          icon: Icons.description_outlined,
          children: [
            for (final (title, clause) in [
              ('Earlier version', before),
              ('Updated version', after),
            ]) ...[
              Text(
                clause == null ? title : '$title · page ${clause['page']}',
                style: const TextStyle(color: ink, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                clause?['text'] as String? ??
                    'This version has no matching clause.',
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ],
    );
  }
}

// The archived fixture stores CivicLang operators in its excerpt.
double? _frontMinimum(Object? text) {
  if (text is! String) return null;
  final match = RegExp(
    r'^SYNTHETIC ONLY\. Proposed front setback: ge ([0-9]+(?:\.[0-9]+)?) m\.$',
  ).firstMatch(text);
  return match == null ? null : double.tryParse(match.group(1)!);
}

String _metres(double value) =>
    value.toString().replaceFirst(RegExp(r'\.0$'), '');

Widget _minimumCard(String title, double value, bool updated) => Container(
  padding: const EdgeInsets.all(15),
  decoration: BoxDecoration(
    color: updated ? petrolTint : const Color(0xfff8faf9),
    border: Border.all(color: line),
    borderRadius: BorderRadius.circular(12),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(color: muted, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 4),
      Text(
        'At least ${_metres(value)} m',
        style: const TextStyle(
          color: ink,
          fontSize: 24,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  ),
);

String _reviewOutcome(Object? status) => switch (status) {
  'satisfied' => 'Meets the rule',
  'violated' => 'Falls short of the rule',
  'professional_review_required' => 'Needs review',
  'unknown' => 'Needs more information',
  'not_applicable' => 'Rule does not apply',
  _ => label(status),
};
