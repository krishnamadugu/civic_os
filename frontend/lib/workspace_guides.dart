part of 'main.dart';

class _CurrentRules extends StatelessWidget {
  const _CurrentRules(this.data, this.region, this.district);
  final Json data;
  final _Region region;
  final String district;

  @override
  Widget build(BuildContext context) => _ResponsiveGrid(
    minColumnWidth: 430,
    children: [
      if (region == _Region.andhra && district == 'guntur')
        panel('Active CivicOS rules', [
          Text(
            'Fictional thresholds used by the Guntur demonstration on '
            '${data['as_of']}. An amendment appears here after synthetic approval.',
          ),
          for (final rule in (data['rules'] as List).cast<Json>())
            _DetailDisclosure(
              storageId: 'rule/${rule['id']}',
              icon: Icons.gavel_outlined,
              title: rule['title'] as String,
              subtitle: Text(
                'Version ${rule['version']} · Effective ${rule['effective_from']}',
              ),
              children: [
                Text(rule['source']['excerpt'] as String),
                Text(
                  'Source ${rule['source']['source_id']} · '
                  'Clause ${rule['source']['clause']} · Page ${rule['source']['page']}',
                ),
                Text('Reviewed by ${rule['reviewer']}'),
                const SizedBox(height: 12),
              ],
            ),
        ]),
      _DistrictSources(region, district),
    ],
  );
}

class _DistrictSources extends StatelessWidget {
  const _DistrictSources(this.region, this.district);
  final _Region region;
  final String district;

  @override
  Widget build(BuildContext context) {
    final name = region.districts[district]!;
    return panel('$name regulations and services', [
      Text(
        'District research for $name, ${region.title}. CivicOS has no verified parcel-specific '
        'rule package for this district. Use the district portal to identify '
        'the responsible office, then confirm applicable rules and amendments.',
      ),
      _guideLink('$name district portal', region.districtPortal(district)),
      if (region == _Region.andhra && district == 'guntur') ...[
        _guideLink(
          'Guntur municipal services',
          'https://guntur.cdma.ap.gov.in/services',
        ),
        _guideLink(
          'Guntur Registration and Stamps',
          'https://guntur.ap.gov.in/registrations-and-stamps-department/',
        ),
        _guideLink(
          'APCRDA orders and rules',
          'https://crda.ap.gov.in/APCRDAV2/Views/DynamicHorizantalGovTab.aspx',
        ),
      ],
      if (region == _Region.andhra) ...[
        _guideLink('Andhra Pradesh Gazette', 'https://apegazette.cgg.gov.in/'),
        _guideLink('AP Registration and Stamps', _registration),
        _guideLink('CDMA municipal and VLT services', _municipal),
        _guideLink('APDPMS building permissions', _permits),
        _guideLink('Andhra Pradesh RERA', _rera),
      ] else ...[
        _guideLink('Telangana eGazette', 'https://tggazette.cgg.gov.in/'),
        _guideLink(
          'Telangana Government Orders',
          'https://goir.telangana.gov.in/',
        ),
        for (final (title, url) in [
          _tgRegistration,
          _tgLand,
          _tgMunicipal,
          _tgPermit,
          _tgRera,
        ])
          _guideLink(title, url),
        if (district == 'hyderabad')
          _guideLink('GHMC services', 'https://www.ghmc.gov.in/'),
      ],
      _guideLink(
        'PMAY-U 2.0 guidelines',
        'https://pmay-urban.gov.in/guideline',
      ),
    ]);
  }
}

Widget _guideLink(String title, String url) => Builder(
  builder: (context) => TextButton.icon(
    onPressed: () async {
      final opened = await launchUrl(Uri.parse(url));
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not open $title.')));
      }
    },
    icon: const Icon(Icons.open_in_new, size: 18),
    label: Text(title),
  ),
);

const _tutorialSteps = [
  (
    'Create the demo property',
    'Choose Fill the 120 sq yd example and save. To try document import, choose '
        'Try a sample document, review the suggested fields and apply the details '
        'you want to keep.',
    2,
  ),
  (
    'Review the Digital twin',
    'Select the saved property. Check the declared area and dimensions, road '
        'width and proposed building details before evaluating it.',
    3,
  ),
  (
    'Check construction and documents',
    'Construction compares the proposal with fictional thresholds. In '
        'Documents, add fictional text records and investigate conflicting or '
        'ambiguous fields before confirming values.',
    4,
  ),
  (
    'Review registration and dependencies',
    'Use Registration to record progress through the demo checklist. '
        'Dependencies shows how unresolved items affect later steps.',
    6,
  ),
  (
    'Read the preflight report',
    'Review the overall result, source clauses and missing inputs. Update the '
        'property or documents to resolve issues, then reopen the report.',
    8,
  ),
  (
    'Explore a rule change',
    'RegulationDiff compares the fictional source versions and shows which '
        'saved demo profiles would change. Rule review lets you inspect and '
        'approve the fictional amendment for the local demonstration.',
    9,
  ),
];

class _Tutorial extends StatelessWidget {
  const _Tutorial({
    required this.index,
    required this.select,
    required this.go,
  });

  final int index;
  final ValueChanged<int> select;
  final ValueChanged<int> go;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 760;
      final (title, details, destination) = _tutorialSteps[index];
      final last = index == _tutorialSteps.length - 1;
      final active = Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: ink,
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Step ${index + 1} of ${_tutorialSteps.length}',
                    style: const TextStyle(
                      color: Color(0xffc9e7d6),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: (index + 1) / _tutorialSteps.length,
                    semanticsLabel: 'Tutorial position',
                    minHeight: 5,
                    borderRadius: BorderRadius.circular(8),
                    color: const Color(0xffd9efbe),
                    backgroundColor: const Color(0xff31534e),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    details,
                    style: const TextStyle(
                      fontSize: 16,
                      color: ink,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () => go(destination),
                    icon: Icon(destinations[destination].$2),
                    label: Text('Open ${destinations[destination].$1}'),
                  ),
                  const Divider(height: 32),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: index == 0 ? null : () => select(index - 1),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Back'),
                      ),
                      OutlinedButton.icon(
                        onPressed: last ? () => go(0) : () => select(index + 1),
                        icon: Icon(
                          last
                              ? Icons.space_dashboard_outlined
                              : Icons.arrow_forward,
                        ),
                        iconAlignment: IconAlignment.end,
                        label: Text(last ? 'Back to dashboard' : 'Next step'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
      if (wide) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 272,
              child: panel('Tutorial steps', [
                for (final (step, lesson) in _tutorialSteps.indexed) ...[
                  _stepTile(step, lesson.$1),
                  if (step < _tutorialSteps.length - 1)
                    Padding(
                      padding: const EdgeInsets.only(left: 22),
                      child: Container(width: 2, height: 11, color: line),
                    ),
                ],
              ], icon: Icons.format_list_numbered),
            ),
            const SizedBox(width: 16),
            Expanded(child: active),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<int>(
            key: ValueKey(index),
            initialValue: index,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Tutorial step'),
            items: [
              for (final (step, lesson) in _tutorialSteps.indexed)
                DropdownMenuItem(
                  value: step,
                  child: Text(
                    '${step + 1}. ${lesson.$1}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (step) => select(step!),
          ),
          const SizedBox(height: 12),
          active,
        ],
      );
    },
  );

  Widget _stepTile(int step, String title) {
    final selected = step == index;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      horizontalTitleGap: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      selected: selected,
      selectedTileColor: const Color(0xffe2f1e8),
      selectedColor: teal,
      leading: CircleAvatar(
        radius: 15,
        backgroundColor: selected ? teal : const Color(0xffedf3ef),
        foregroundColor: selected ? Colors.white : muted,
        child: Text('${step + 1}'),
      ),
      title: Text(title),
      onTap: () => select(step),
    );
  }
}
