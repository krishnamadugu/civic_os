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
  const _DemoPlans({super.key, required this.preview});
  final ValueChanged<_WalkthroughStage> preview;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'Choose a demo plan',
        style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: ink),
      ),
      const SizedBox(height: 8),
      const Text(
        'Compare what each workflow needs and what you’ll get. Open any preview without signing in.',
        style: TextStyle(color: muted),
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
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: featured ? accentGreen : line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(color: featured ? ink : sageTint),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _IconTile(plan.icon, background: cream, size: 38),
                  const SizedBox(height: 12),
                  Text(
                    plan.title,
                    style: TextStyle(
                      color: featured ? cream : ink,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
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

class _PlotStudy extends StatelessWidget {
  const _PlotStudy({required this.progress, required this.open});
  final double progress;
  final VoidCallback open;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: sageTint,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(20),
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final copy = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'See a rule change on a plot',
              style: TextStyle(
                fontSize: 29,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Riverstone’s proposed front setback is 2.5 m. It clears the earlier 2 m minimum and falls short of the updated 3 m minimum in this fictional example.',
              style: TextStyle(color: muted, height: 1.45),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: open,
              icon: const Icon(Icons.arrow_forward),
              iconAlignment: IconAlignment.end,
              label: const Text('See the rule comparison'),
            ),
          ],
        );
        final diagram = DecoratedBox(
          decoration: BoxDecoration(
            color: cream,
            border: Border.all(color: line),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Front edge of Riverstone Plot',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 158,
                  child: CustomPaint(painter: _SetbackStudyPainter(progress)),
                ),
                const SizedBox(height: 8),
                const Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _StatusTag('2 m earlier minimum', tone: muted),
                    _StatusTag('2.5 m proposed'),
                    _StatusTag('3 m updated minimum', tone: rust),
                  ],
                ),
              ],
            ),
          ),
        );
        return constraints.maxWidth >= 680
            ? Row(
                children: [
                  Expanded(child: copy),
                  const SizedBox(width: 24),
                  Expanded(flex: 2, child: diagram),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [copy, const SizedBox(height: 16), diagram],
              );
      },
    ),
  );
}

class _SetbackStudyPainter extends CustomPainter {
  const _SetbackStudyPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 32 || size.height <= 46) return;
    final plot = Rect.fromLTRB(8, 26, size.width - 8, size.height - 10);
    canvas.drawRect(
      Rect.fromLTWH(plot.left, 10, plot.width, 16),
      Paint()..color = line,
    );
    final boundary = Paint()
      ..color = muted
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawRect(plot, boundary);

    double atDepth(double metres) => plot.top + metres * plot.height / 5;
    final envelope = Rect.fromLTRB(
      plot.left + plot.width * .18,
      atDepth(2.5),
      plot.right - plot.width * .18,
      plot.bottom - 5,
    );
    canvas.drawRect(
      envelope,
      Paint()..color = sageTint.withValues(alpha: progress),
    );
    for (final (distance, tone) in const [
      (2.0, muted),
      (2.5, accentGreen),
      (3.0, rust),
    ]) {
      final y = atDepth(distance);
      final stroke = Paint()
        ..color = tone
        ..strokeWidth = distance == 2.5 ? 2.5 : 1.5;
      canvas.drawLine(
        Offset(plot.left + 8, y),
        Offset(plot.left + 8 + (plot.width - 16) * progress, y),
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_SetbackStudyPainter oldDelegate) =>
      progress != oldDelegate.progress;
}
