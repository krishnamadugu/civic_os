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
      final wide = constraints.maxWidth >= 760;
      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      final options = [
        for (final option in _WalkthroughStage.values)
          Semantics(
            selected: stage == option,
            child: OutlinedButton(
              onPressed: () => selectStage(option),
              style: OutlinedButton.styleFrom(
                alignment: wide ? Alignment.centerLeft : Alignment.center,
                foregroundColor: stage == option ? _homeGreen : cream,
                backgroundColor: stage == option ? cream : _homeGreen,
                side: BorderSide(color: stage == option ? cream : _homeSage),
              ),
              child: Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ExcludeSemantics(child: Text('${option.index + 1}.')),
                  Text(option.label),
                ],
              ),
            ),
          ),
      ];
      final controls = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Demo walkthrough',
              style: _homeHeading.copyWith(color: cream),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Follow a sample plot from record review to pickup.',
            style: TextStyle(color: _homeSage),
          ),
          const SizedBox(height: 14),
          if (wide)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: options,
            )
          else
            Wrap(spacing: 8, runSpacing: 8, children: options),
        ],
      );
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
      return Container(
        padding: EdgeInsets.all(wide ? 28 : 16),
        decoration: BoxDecoration(
          color: _homeGreen,
          borderRadius: BorderRadius.circular(4),
        ),
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: controls),
                  const SizedBox(width: 28),
                  Expanded(flex: 3, child: preview),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [controls, const SizedBox(height: 16), preview],
              ),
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
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cream,
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                'assets/icons/${stage.asset}.svg',
                width: 24,
                height: 24,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  stage.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(stage.description, style: const TextStyle(color: muted)),
          const Divider(height: 22),
          for (final (label, value) in stage.facts)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(label, style: const TextStyle(color: muted)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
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
          if (next != null) ...[
            const Divider(height: 20, color: _homeRule),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: next,
                icon: const Icon(Icons.arrow_forward, size: 17),
                iconAlignment: IconAlignment.end,
                label: const Text('Continue walkthrough'),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
