part of 'main.dart';

enum _WalkthroughStage {
  records(
    'Compare records',
    'property-record',
    'The records disagree on plot area',
    'The sample deed and tax record differ by 8 m². Check the area on the original records before using it in a report.',
    'Check that both documents refer to the same parcel. Compare their survey references and units, then confirm the area against the original records.',
    'Where to look',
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
    'The front setback is the gap from the road-facing boundary to the building. The dashed line marks the updated limit. The footprint stays in the same place, so you can see exactly where it crosses that line.',
    'How to read the diagram',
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
    'List the ownership papers you need help with, then choose a sample pickup date. The brief keeps the document list and return status together so you can follow the simulated handoff.',
    'What goes in the brief',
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
    this.detail,
    this.detailLabel,
    this.facts,
  );

  final String label;
  final String asset;
  final String title;
  final String description;
  final String detail;
  final String detailLabel;
  final List<(String, String)> facts;
}

class _WalkthroughTabs extends StatelessWidget {
  const _WalkthroughTabs({required this.stage, required this.onSelect});

  final _WalkthroughStage stage;
  final ValueChanged<_WalkthroughStage> onSelect;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      for (final option in _WalkthroughStage.values)
        Expanded(
          child: Semantics(
            key: ValueKey(option),
            selected: stage == option,
            child: OutlinedButton(
              onPressed: () => onSelect(option),
              style:
                  OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    foregroundColor: stage == option ? cream : _homeGreen,
                    backgroundColor: stage == option ? _homeGreen : cream,
                    side: BorderSide(
                      color: stage == option ? _homeGreen : _homeRule,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                  ).copyWith(
                    animationDuration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                  ),
              child: Text(option.label, textAlign: TextAlign.center),
            ),
          ),
        ),
    ],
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
      final visual = switch (stage) {
        _WalkthroughStage.records => const _MarketplacePhoto(
          _recordIllustration,
          height: 174,
          radius: 10,
        ),
        _WalkthroughStage.preflight => const ClipRRect(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          child: SizedBox(
            height: 174,
            child: CustomPaint(painter: _PlotDrawing(3)),
          ),
        ),
        _WalkthroughStage.concierge => ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          child: Image.asset(
            'assets/properties/document-handoff.jpg',
            width: double.infinity,
            height: 174,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
        ),
      };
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
          const SizedBox(height: 8),
          Text(
            stage.detailLabel,
            style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
          ),
          Text(
            stage.detail,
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
      final evidence = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [visual, facts],
      );
      return Container(
        padding: EdgeInsets.all(wide ? 22 : 14),
        decoration: BoxDecoration(
          color: switch (stage) {
            _WalkthroughStage.records => const Color(0xffefe9d9),
            _WalkthroughStage.preflight => _homeSage,
            _WalkthroughStage.concierge => _homeClayTint,
          },
          border: Border.all(color: _homeRule),
          borderRadius: BorderRadius.circular(14),
        ),
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: 24,
                children: [
                  Expanded(child: story),
                  Expanded(child: evidence),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [story, evidence, if (next != null) _continue()],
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
