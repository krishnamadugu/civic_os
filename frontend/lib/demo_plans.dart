part of 'main.dart';

class _DemoPlans extends StatelessWidget {
  const _DemoPlans({super.key, required this.preview});
  final ValueChanged<_WalkthroughStage> preview;

  @override
  Widget build(BuildContext context) {
    final cards = [
      for (final (stage, name, price, unit, detail, action, features) in const [
        (
          _WalkthroughStage.records,
          'Record Review',
          '₹0',
          'demo access',
          'For owners getting their property records in order.',
          'Preview record review',
          ['Deed and tax record comparison', 'Flag conflicting plot details'],
        ),
        (
          _WalkthroughStage.preflight,
          'Plot Preflight',
          '₹499',
          'per plot check',
          'For owners checking a proposal before they build.',
          'Preview a plot check',
          ['Check plot dimensions and setbacks', 'Compare dated rule versions'],
        ),
        (
          _WalkthroughStage.concierge,
          'Captain Assist',
          _demoCoordinationFee,
          'per pickup request',
          'For owners who want help coordinating paperwork.',
          'Preview the Captain workflow',
          ['Prepare a document handoff brief', 'Simulate pickup and return'],
        ),
      ])
        _PlanCard(
          name: name,
          price: price,
          unit: unit,
          detail: detail,
          action: action,
          features: features,
          featured: stage == _WalkthroughStage.preflight,
          onPreview: () => preview(stage),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: const Text('Plans and pricing', style: _homeHeading),
        ),
        const SizedBox(height: 8),
        const Text(
          'Illustrative prices for the CivicOS demo. All previews are free.',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 790) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: cards,
              );
            }
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [for (final card in cards) Expanded(child: card)],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.name,
    required this.price,
    required this.unit,
    required this.detail,
    required this.action,
    required this.features,
    required this.featured,
    required this.onPreview,
  });

  final String name;
  final String price;
  final String unit;
  final String detail;
  final String action;
  final List<String> features;
  final bool featured;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: featured ? _homeSage : cream,
      border: Border.all(color: featured ? _homeGreen : _homeRule),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(
                color: ink,
                fontWeight: FontWeight.w700,
                fontSize: 19,
              ),
            ),
            const SizedBox(height: 10),
            Text(detail, style: const TextStyle(color: muted)),
            const Divider(height: 28, color: _homeRule),
            for (final feature in features)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 3, right: 8),
                      child: Icon(Icons.check, size: 16, color: _homeGreen),
                    ),
                    Expanded(child: Text(feature)),
                  ],
                ),
              ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Divider(height: 24, color: _homeRule),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(price, style: _homeHeading.copyWith(fontSize: 40)),
                Text(unit, style: const TextStyle(color: muted)),
              ],
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: featured
                  ? FilledButton(
                      onPressed: onPreview,
                      style: FilledButton.styleFrom(
                        backgroundColor: _homeGreen,
                      ),
                      child: Text(action, textAlign: TextAlign.center),
                    )
                  : OutlinedButton(
                      onPressed: onPreview,
                      child: Text(action, textAlign: TextAlign.center),
                    ),
            ),
          ],
        ),
      ],
    ),
  );
}
