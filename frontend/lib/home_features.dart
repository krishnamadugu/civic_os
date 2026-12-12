part of 'main.dart';

const _recordIllustration = 'assets/properties/record-review.jpg';

class _FeatureReveal extends InheritedWidget {
  const _FeatureReveal({required this.progress, required super.child});

  final double progress;

  @override
  bool updateShouldNotify(_FeatureReveal oldWidget) =>
      oldWidget.progress != progress;
}

class _HomeFeature extends StatelessWidget {
  const _HomeFeature({
    required this.stage,
    required this.open,
    this.compact = false,
  });

  final _WalkthroughStage stage;
  final VoidCallback open;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (topic, heading, summary, action) = switch (stage) {
      _WalkthroughStage.records => (
        'Property records',
        'Check whether your records agree',
        'Start with a plot you own or a sample listing. Keep its records together and compare details like plot area before using them in a report.',
        'See the record comparison',
      ),
      _WalkthroughStage.preflight => (
        'Building preflight',
        'See how a rule affects your plans',
        'Check your proposed dimensions against sample building rules. Compare earlier and updated limits, read the source clauses, and see which saved plots could be affected.',
        'See the setback example',
      ),
      _WalkthroughStage.concierge => (
        'Document pickup',
        'Get your paperwork ready for pickup',
        'Use the registration checklist to identify what’s missing. Turn those items into a brief for a demo Captain, then follow the simulated pickup and return.',
        'See the pickup example',
      ),
    };

    final progress =
        context
            .dependOnInheritedWidgetOfExactType<_FeatureReveal>()
            ?.progress ??
        1.0;
    final actionButton = TextButton.icon(
      onPressed: open,
      iconAlignment: IconAlignment.end,
      icon: const Icon(Icons.arrow_forward, size: 17),
      style: TextButton.styleFrom(padding: EdgeInsets.zero),
      label: Text(action),
    );
    if (compact) {
      final (surface, art, result, description) = switch (stage) {
        _WalkthroughStage.records => (
          const Color(0xfff0e9d7),
          Image.asset(
            _recordIllustration,
            fit: BoxFit.cover,
            width: double.infinity,
          ),
          '154 vs 162 m² · 8 m² difference',
          'Compare the plot area on a deed and tax record before using it in a report.',
        ),
        _WalkthroughStage.preflight => (
          const Color(0xffe7eee5),
          const SizedBox.expand(child: CustomPaint(painter: _PlotDrawing(3))),
          '2.5 m proposed · 3 m minimum',
          'See how a change in the minimum distance from the road affects a building plan.',
        ),
        _WalkthroughStage.concierge => (
          const Color(0xfff1e7dd),
          Image.asset(
            'assets/properties/document-handoff.jpg',
            fit: BoxFit.contain,
          ),
          'Brief → pickup → return',
          'Use a checklist to prepare a brief and follow a simulated document pickup.',
        ),
      };
      final delay = stage.index * .10;
      final artProgress = Interval(delay, .8 + delay).transform(progress);
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _homeRule),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: SizedBox(
                height: 155,
                width: double.infinity,
                child: Transform.translate(
                  offset: Offset(0, 36 * (1 - artProgress)),
                  child: Opacity(opacity: .26 + .74 * artProgress, child: art),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              result,
              style: const TextStyle(
                color: _homeGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(heading, style: _homeHeading.copyWith(fontSize: 23)),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: const TextStyle(color: muted, height: 1.4),
            ),
            const Spacer(),
            actionButton,
          ],
        ),
      );
    }

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          topic,
          style: const TextStyle(
            color: _homeGreen,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(heading, style: _homeHeading.copyWith(fontSize: 31)),
        ),
        const SizedBox(height: 10),
        Text(summary, style: const TextStyle(color: muted, fontSize: 16)),
        const SizedBox(height: 10),
        actionButton,
      ],
    );

    final illustration = switch (stage) {
      _WalkthroughStage.records => const _RecordVisual(),
      _WalkthroughStage.preflight => const _SetbackVisual(),
      _WalkthroughStage.concierge => const _PickupVisual(),
    };
    final visual = Transform.translate(
      offset: Offset(0, 56 * (1 - progress)),
      child: Opacity(opacity: .38 + .62 * progress, child: illustration),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1, color: _homeRule),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 720) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [copy, visual],
              );
            }
            final reversed = stage == _WalkthroughStage.preflight;
            return Row(
              spacing: 28,
              children: [
                if (reversed) Expanded(flex: 3, child: visual),
                Expanded(flex: 2, child: copy),
                if (!reversed) Expanded(flex: 3, child: visual),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _FeatureVisual extends StatelessWidget {
  const _FeatureVisual({
    required this.title,
    required this.child,
    this.illustration,
    this.surface = const Color(0xffecf0e9),
  });

  final String title;
  final Widget child;
  final Widget? illustration;
  final Color surface;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: surface,
      border: Border.all(color: _homeRule),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          title,
          style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
        ),
        ?illustration,
        child,
      ],
    ),
  );
}

class _RecordVisual extends StatelessWidget {
  const _RecordVisual();

  @override
  Widget build(BuildContext context) => _FeatureVisual(
    title: 'Sample plot area comparison',
    surface: const Color(0xfff2ecdc),
    illustration: const _MarketplacePhoto(
      _recordIllustration,
      height: 210,
      radius: 4,
    ),
    child: Column(
      spacing: 10,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            for (final (document, area) in const [
              ('Sale deed', '154 m² area'),
              ('Tax record', '162 m² area'),
            ])
              Expanded(
                child: Container(
                  color: cream,
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      const Icon(Icons.description_outlined, color: _homeGreen),
                      Text(document, style: const TextStyle(color: muted)),
                      Text(
                        area,
                        style: const TextStyle(
                          fontSize: 21,
                          color: ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const _FeatureOutcome('8 m² difference · Check the original records'),
      ],
    ),
  );
}

class _SetbackVisual extends StatelessWidget {
  const _SetbackVisual();

  @override
  Widget build(BuildContext context) => _FeatureVisual(
    title: 'Riverstone Plot · Updated rule',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            const photo = _MarketplacePhoto(_heroPhoto, height: 154, radius: 4);
            const diagram = ExcludeSemantics(
              child: SizedBox(
                height: 154,
                child: CustomPaint(painter: _PlotDrawing(3)),
              ),
            );
            const example = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                photo,
                Text(
                  'Illustrative home',
                  style: TextStyle(color: muted, fontSize: 13),
                ),
              ],
            );
            return constraints.maxWidth >= 420
                ? const Row(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: example),
                      Expanded(child: diagram),
                    ],
                  )
                : const Column(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [example, diagram],
                  );
          },
        ),
        const _FeatureOutcome('2.5 m proposed · 3 m required · 0.5 m short'),
      ],
    ),
  );
}

class _PickupVisual extends StatelessWidget {
  const _PickupVisual();

  @override
  Widget build(BuildContext context) => _FeatureVisual(
    title: 'Sample document handoff',
    surface: const Color(0xfff1ebe2),
    illustration: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: AspectRatio(
          aspectRatio: 3 / 2,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.asset(
              'assets/properties/document-handoff.jpg',
              fit: BoxFit.contain,
              semanticLabel:
                  'A homeowner and courier exchange a document envelope',
            ),
          ),
        ),
      ),
    ),
    child: Stack(
      children: [
        const Positioned(
          left: 15,
          top: 22,
          bottom: 32,
          child: VerticalDivider(width: 1, color: _homeGreen),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            for (final (icon, label, detail) in const [
              (
                Icons.assignment_outlined,
                'Prepare brief',
                'List the ownership papers you need help with',
              ),
              (
                Icons.local_shipping_outlined,
                'Schedule pickup',
                'Choose a date for the simulated handoff',
              ),
              (
                Icons.assignment_return_outlined,
                'Track return',
                'Follow the papers through to return',
              ),
            ])
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: _homeGreen,
                    foregroundColor: cream,
                    child: Icon(icon, size: 17),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(detail, style: const TextStyle(color: muted)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    ),
  );
}

class _FeatureOutcome extends StatelessWidget {
  const _FeatureOutcome(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: _homeClayTint,
    padding: const EdgeInsets.all(10),
    child: Text(
      label,
      style: const TextStyle(color: _homeClay, fontWeight: FontWeight.w700),
    ),
  );
}
