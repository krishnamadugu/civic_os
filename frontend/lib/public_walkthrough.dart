part of 'main.dart';

enum _WalkthroughStage {
  records(
    'Property records',
    'One plot, two area figures',
    'CivicOS flags an 8 m² mismatch. Before using either figure in a report, compare the survey numbers and units on the original deed and tax record.',
    [('Sale deed', '154 m²'), ('Tax record', '162 m²')],
    Color(0xffefe9d9),
  ),
  preflight(
    'Building preflight',
    'The plan stayed put. The rule moved.',
    'Riverstone’s 2.5 m gap from the road meets the earlier rule and falls 0.5 m short under the update. The report points to the sample clause behind that result.',
    [('Earlier minimum', '2 m'), ('Updated minimum', '3 m')],
    _homeSage,
  ),
  concierge(
    'Document pickup',
    'Give the Captain a clear brief',
    'List the missing ownership papers in a brief, choose a demo pickup date, and follow the documents until the Captain returns them.',
    [('Sample Captain', 'Asha'), ('Brief requests', 'Ownership records')],
    _homeClayTint,
  );

  const _WalkthroughStage(
    this.label,
    this.title,
    this.description,
    this.facts,
    this.surface,
  );

  final String label;
  final String title;
  final String description;
  final List<(String, String)> facts;
  final Color surface;
}

class _WalkthroughReveal extends StatelessWidget {
  const _WalkthroughReveal({required this.fromRight, required this.child});

  final bool fromRight;
  final Widget child;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) {
      if (MediaQuery.disableAnimationsOf(context)) {
        return SliverToBoxAdapter(child: child);
      }
      final fraction = (constraints.remainingPaintExtent / 180).clamp(0.0, 1.0);
      final progress = Curves.easeOutCubic.transform(fraction);
      final distance = constraints.crossAxisExtent >= 700 ? 36.0 : 16.0;
      return SliverToBoxAdapter(
        child: ClipRect(
          child: Transform.translate(
            key: const ValueKey('walkthrough-slide-motion'),
            offset: Offset(
              (fromRight ? distance : -distance) * (1 - progress),
              0,
            ),
            child: Opacity(opacity: .85 + .15 * progress, child: child),
          ),
        ),
      );
    },
  );
}

class _WalkthroughPreview extends StatelessWidget {
  const _WalkthroughPreview({
    super.key,
    required this.stage,
    required this.onScroll,
    required this.scrollHint,
  });

  final _WalkthroughStage stage;
  final VoidCallback onScroll;
  final String scrollHint;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 700;
      final story = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(
            stage.label,
            style: const TextStyle(
              color: _homeGreen,
              fontWeight: FontWeight.w700,
            ),
          ),
          Semantics(
            header: true,
            child: Text(
              stage.title,
              style: _homeHeading.copyWith(fontSize: wide ? 37 : 23),
            ),
          ),
          Text(
            stage.description,
            style: TextStyle(
              color: ink,
              height: 1.42,
              fontSize: wide ? 17 : 15,
            ),
          ),
          const Text(
            'Scroll',
            style: TextStyle(
              color: _homeGreen,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
            ),
          ),
        ],
      );
      final evidence = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          _HomeIllustration(stage, height: wide ? 238 : 132),
          Row(
            spacing: 8,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (label, value) in stage.facts)
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: cream,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _homeRule),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 3,
                        children: [
                          Text(label, style: const TextStyle(color: muted)),
                          Text(
                            value,
                            style: TextStyle(
                              color: ink,
                              fontSize: wide ? 22 : 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
      return Material(
        color: stage.surface,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: _homeRule),
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          hint: scrollHint,
          child: InkWell(
            onTap: onScroll,
            child: Padding(
              padding: EdgeInsets.all(wide ? 32 : 16),
              child: wide
                  ? Row(
                      spacing: 40,
                      children: [
                        Expanded(child: story),
                        Expanded(child: evidence),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [story, evidence],
                    ),
            ),
          ),
        ),
      );
    },
  );
}
