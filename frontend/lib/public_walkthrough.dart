part of 'main.dart';

enum _WalkthroughStage {
  records(
    'Compare records',
    'property-record',
    'Review the details that identify your plot',
    'CivicOS extracts values from fictional records so you can check whether the deed and tax record describe the same property.',
    [
      ('Deed', '154 m²'),
      ('Tax record', '162 m²'),
      ('Next step', 'Check the original area figures'),
    ],
  ),
  preflight(
    'Run a preflight',
    'paperwork-check',
    'See what changed in a sample rule',
    'A proposed increase to the front setback would change the result for Riverstone Plot. The report shows the measurement, the limit and the rule source.',
    [
      ('Proposed setback', '2.5 m'),
      ('Earlier minimum', '2 m'),
      ('Updated minimum', '3 m'),
    ],
  ),
  concierge(
    'Plan a pickup',
    'document-pickup',
    'Organize a handover with a demo captain',
    'Choose a fictional captain, specify which records you need help with, and follow the simulated pickup and return.',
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

  void selectStage(_WalkthroughStage option) => setState(() => stage = option);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 760;
      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      final controls = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'See CivicOS in action',
            style: TextStyle(
              color: ink,
              fontSize: wide ? 32 : 26,
              height: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Explore three steps using fictional property data.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in _WalkthroughStage.values)
                Semantics(
                  selected: stage == option,
                  child: OutlinedButton(
                    onPressed: () => selectStage(option),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: stage == option ? cream : accentGreen,
                      backgroundColor: stage == option ? accentGreen : cream,
                      side: BorderSide(
                        color: stage == option ? accentGreen : line,
                      ),
                    ),
                    child: Text(option.label),
                  ),
                ),
            ],
          ),
        ],
      );
      final selected = _WalkthroughPreview(key: ValueKey(stage), stage: stage);
      final preview = reduceMotion
          ? selected
          : AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeIn,
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.topLeft,
                children: [
                  for (final child in previous) ExcludeSemantics(child: child),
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
            );
      return Container(
        padding: EdgeInsets.all(wide ? 28 : 16),
        decoration: BoxDecoration(
          color: sageTint,
          border: Border.all(color: line),
          borderRadius: BorderRadius.circular(20),
        ),
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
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
  const _WalkthroughPreview({super.key, required this.stage});

  final _WalkthroughStage stage;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cream,
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(14),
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
              child: Wrap(
                spacing: 8,
                runSpacing: 2,
                children: [
                  Text(label, style: const TextStyle(color: muted)),
                  Text(
                    value,
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}
