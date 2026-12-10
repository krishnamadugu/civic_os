part of 'main.dart';

enum _DemoPlan {
  records(
    _WalkthroughStage.records,
    Icons.fact_check_outlined,
    'Review paperwork',
    'Fictional deed and tax records',
    'A record comparison with follow-up tasks',
    'Compare a deed showing 154 m² with a tax record showing 162 m².',
    'Preview record review',
  ),
  proposal(
    _WalkthroughStage.preflight,
    Icons.architecture_outlined,
    'Check a building proposal',
    'Plot dimensions and a proposal',
    'A preflight result with dated rule sources',
    'Check a 2.5 m setback against two versions of a fictional rule.',
    'Preview a plot check',
  ),
  handoff(
    _WalkthroughStage.concierge,
    Icons.support_agent_outlined,
    'Plan a Captain handoff',
    'Saved records and a list of issues',
    'A copyable brief and a pickup timeline',
    'Choose a document issue and prepare a brief for a simulated pickup.',
    'Preview the Captain workflow',
  );

  const _DemoPlan(
    this.stage,
    this.icon,
    this.title,
    this.input,
    this.result,
    this.example,
    this.action,
  );
  final _WalkthroughStage stage;
  final IconData icon;
  final String title;
  final String input;
  final String result;
  final String example;
  final String action;
}

class _DemoPlans extends StatelessWidget {
  const _DemoPlans({required this.preview});
  final ValueChanged<_WalkthroughStage> preview;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'What would you like to do?',
        style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: ink),
      ),
      const SizedBox(height: 8),
      const Text(
        'Explore each task with sample information before you sign in.',
        style: TextStyle(color: muted, fontSize: 18),
      ),
      const SizedBox(height: 20),
      LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 850) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, plan) in _DemoPlan.values.indexed) ...[
                  if (index > 0) const SizedBox(height: 14),
                  _planCard(plan),
                ],
              ],
            );
          }
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, plan) in _DemoPlan.values.indexed) ...[
                  if (index > 0) const SizedBox(width: 16),
                  Expanded(child: _planCard(plan, alignAction: true)),
                ],
              ],
            ),
          );
        },
      ),
    ],
  );

  Widget _planCard(_DemoPlan plan, {bool alignAction = false}) {
    final featured = plan == _DemoPlan.proposal;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                _IconTile(plan.icon, size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    plan.title,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _planFact(Icons.folder_open_outlined, 'Start with', plan.input),
                const Divider(height: 22),
                _planFact(
                  Icons.assignment_turned_in_outlined,
                  'You get',
                  plan.result,
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: paper,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    plan.example,
                    style: const TextStyle(color: muted),
                  ),
                ),
              ],
            ),
          ),
          if (alignAction) const Spacer(),
          Padding(
            padding: const EdgeInsets.all(18),
            child: FilledButton.icon(
              onPressed: () => preview(plan.stage),
              style: featured
                  ? null
                  : FilledButton.styleFrom(
                      backgroundColor: sageTint,
                      foregroundColor: accentGreen,
                    ),
              icon: const Icon(Icons.arrow_forward, size: 18),
              iconAlignment: IconAlignment.end,
              label: Text(plan.action, textAlign: TextAlign.center),
            ),
          ),
        ],
      ),
    );
  }

  Widget _planFact(IconData icon, String label, String detail) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: accentGreen, size: 18),
      const SizedBox(width: 9),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
            ),
            Text(detail, style: const TextStyle(color: muted)),
          ],
        ),
      ),
    ],
  );
}
