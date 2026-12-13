part of 'main.dart';

enum _WalkthroughStage {
  records(
    'Compare records',
    'property-record',
    'The records disagree on plot area',
    'The sample deed and tax record differ by 8 m². Check the area on the original records before using it in a report.',
    [
      ('Deed', '154 m²'),
      ('Tax record', '162 m²'),
      ('Next step', 'Check the original area figures'),
    ],
  ),
  preflight(
    'Run a preflight',
    'paperwork-check',
    'The setback minimum rises by 1 m',
    'Riverstone’s 2.5 m proposal clears the earlier minimum by 0.5 m and falls short of the updated minimum by 0.5 m.',
    [
      ('Proposed setback', '2.5 m'),
      ('Earlier minimum', '2 m'),
      ('Updated minimum', '3 m'),
    ],
  ),
  concierge(
    'Plan a pickup',
    'document-pickup',
    'Prepare a document handoff',
    'Select the records you need help with and use the brief to plan a simulated pickup and return.',
    [
      ('Sample captain', 'Asha · Jasmine Records Desk'),
      ('Request', 'Ownership records'),
      ('Next step', 'Choose a simulated pickup date'),
    ],
  );

  const _WalkthroughStage(
    this.label,
    this.asset,
    this.title,
    this.description,
    this.facts,
  );

  final String label;
  final String asset;
  final String title;
  final String description;
  final List<(String, String)> facts;
}

class _PublicWalkthrough extends StatefulWidget {
  const _PublicWalkthrough({super.key});

  @override
  State<_PublicWalkthrough> createState() => _PublicWalkthroughState();
}

class _PublicWalkthroughState extends State<_PublicWalkthrough> {
  _WalkthroughStage stage = _WalkthroughStage.records;

  void selectStage(_WalkthroughStage option) {
    if (stage != option) setState(() => stage = option);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 700;
      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      final options = [
        for (final option in _WalkthroughStage.values)
          Semantics(
            selected: stage == option,
            child: OutlinedButton(
              onPressed: () => selectStage(option),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 48),
                foregroundColor: stage == option ? cream : _homeGreen,
                backgroundColor: stage == option ? _homeGreen : cream,
                side: BorderSide(
                  color: stage == option ? _homeGreen : _homeRule,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              child: Text(option.label, textAlign: TextAlign.center),
            ),
          ),
      ];
      final next = _WalkthroughStage.values.skip(stage.index + 1).firstOrNull;
      final selected = _WalkthroughPreview(
        key: ValueKey(stage),
        stage: stage,
        next: next == null ? null : () => selectStage(next),
      );
      final preview = reduceMotion
          ? selected
          : AnimatedSize(
              alignment: Alignment.topCenter,
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                reverseDuration: const Duration(milliseconds: 150),
                switchOutCurve: Curves.easeOutCubic,
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.topLeft,
                  children: [
                    for (final child in previous)
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: IgnorePointer(
                          child: ExcludeSemantics(child: child),
                        ),
                      ),
                    ?current,
                  ],
                ),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(.025, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: selected,
              ),
            );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
              header: true,
              child: const Text('Demo walkthrough', style: _homeHeading),
            ),
          ),
          const Text(
            'Follow Riverstone Plot from record review to a simulated pickup.',
            style: TextStyle(color: muted),
          ),
          if (wide)
            Row(
              spacing: 8,
              children: [for (final option in options) Expanded(child: option)],
            )
          else
            Wrap(spacing: 6, runSpacing: 4, children: options),
          preview,
        ],
      );
    },
  );
}

class _WalkthroughPreview extends StatelessWidget {
  const _WalkthroughPreview({
    super.key,
    required this.stage,
    required this.next,
  });

  final _WalkthroughStage stage;
  final VoidCallback? next;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 700;
      final story = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Row(
            spacing: 10,
            children: [
              SvgPicture.asset(
                'assets/icons/${stage.asset}.svg',
                width: 22,
                height: 22,
                excludeFromSemantics: true,
              ),
              Expanded(
                child: Text(
                  stage.title,
                  style: _homeHeading.copyWith(fontSize: 23),
                ),
              ),
            ],
          ),
          Text(
            stage.description,
            style: const TextStyle(color: muted, height: 1.45),
          ),
          if (wide && next != null) _continue(),
        ],
      );
      final facts = DecoratedBox(
        decoration: BoxDecoration(
          color: cream,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _homeRule),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, (label, value)) in stage.facts.indexed) ...[
                if (index > 0) const Divider(height: 1, color: _homeRule),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 10,
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: const TextStyle(color: muted),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          value,
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      );
      return Semantics(
        liveRegion: true,
        child: Container(
          padding: EdgeInsets.all(wide ? 22 : 14),
          decoration: BoxDecoration(
            color: _homeSage,
            border: Border.all(color: _homeRule),
            borderRadius: BorderRadius.circular(14),
          ),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  spacing: 24,
                  children: [
                    Expanded(child: story),
                    Expanded(child: facts),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [story, facts, if (next != null) _continue()],
                ),
        ),
      );
    },
  );

  Widget _continue() => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: next,
      icon: const Icon(Icons.arrow_forward, size: 17),
      iconAlignment: IconAlignment.end,
      label: const Text('Continue walkthrough'),
    ),
  );
}
