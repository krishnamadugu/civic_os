part of 'main.dart';

bool _useWalkthroughSlider(BuildContext context, double viewportHeight) =>
    !MediaQuery.disableAnimationsOf(context) &&
    MediaQuery.textScalerOf(context).scale(14) <= 18 &&
    MediaQuery.sizeOf(context).width >= 340 &&
    viewportHeight >= 610;

double _walkthroughStride(double viewportHeight) =>
    (viewportHeight * .25).clamp(172, 230);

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

class _WalkthroughSlider extends StatelessWidget {
  const _WalkthroughSlider({required this.stage, required this.onSelect});

  final _WalkthroughStage stage;
  final ValueChanged<_WalkthroughStage> onSelect;

  @override
  Widget build(BuildContext context) {
    final stages = _WalkthroughStage.values;
    final index = stage.index;
    const duration = Duration(milliseconds: 260);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Row(
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  '${index + 1} of ${stages.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _homeGreen,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              if (index < stages.length - 1)
                const Expanded(
                  child: Text(
                    'Scroll for the next example',
                    style: TextStyle(color: muted),
                  ),
                )
              else
                const Spacer(),
              IconButton.outlined(
                tooltip: 'Previous example',
                onPressed: index == 0
                    ? null
                    : () => onSelect(stages[index - 1]),
                icon: const Icon(Icons.arrow_back),
              ),
              const SizedBox(width: 8),
              IconButton.outlined(
                tooltip: 'Next example',
                onPressed: index == stages.length - 1
                    ? null
                    : () => onSelect(stages[index + 1]),
                icon: const Icon(Icons.arrow_forward),
              ),
            ],
          ),
        ),
        ClipRect(
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              for (final option in stages)
                IgnorePointer(
                  ignoring: option != stage,
                  child: ExcludeSemantics(
                    excluding: option != stage,
                    child: AnimatedSlide(
                      key: ValueKey(option),
                      offset: Offset((option.index - index).sign * .14, 0),
                      curve: Curves.easeOutCubic,
                      duration: duration,
                      child: AnimatedOpacity(
                        opacity: option == stage ? 1 : 0,
                        duration: duration,
                        curve: Curves.easeOutCubic,
                        child: _WalkthroughPreview(stage: option),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WalkthroughPreview extends StatelessWidget {
  const _WalkthroughPreview({super.key, required this.stage});

  final _WalkthroughStage stage;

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
      return Container(
        padding: EdgeInsets.all(wide ? 32 : 16),
        decoration: BoxDecoration(
          color: stage.surface,
          border: Border.all(color: _homeRule),
          borderRadius: BorderRadius.circular(16),
        ),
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
      );
    },
  );
}
