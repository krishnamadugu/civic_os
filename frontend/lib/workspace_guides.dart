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
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(rule['title'] as String),
              subtitle: Text(
                'Version ${rule['version']} · Effective ${rule['effective_from']}',
              ),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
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

Widget _guideStep(String title, String details, [Widget? action]) =>
    panel(title, [Text(details), ?action]);

class _Tutorial extends StatelessWidget {
  const _Tutorial(this.go);
  final ValueChanged<int> go;

  Widget step(String title, String details, int destination) => _guideStep(
    title,
    details,
    TextButton(
      onPressed: () => go(destination),
      child: Text('Open ${destinations[destination].$1}'),
    ),
  );

  @override
  Widget build(BuildContext context) => _ResponsiveGrid(
    minColumnWidth: 350,
    children: [
      step(
        '1. Create the demo property',
        'Choose Fill the 120 sq yd example and save. To try document import, '
            'choose Try a sample document, review the suggested fields and '
            'apply the details you want to keep.',
        2,
      ),
      step(
        '2. Review the Digital twin',
        'Select the saved property. Check the declared area and dimensions, '
            'road width and proposed building details before evaluating it.',
        3,
      ),
      step(
        '3. Check construction and documents',
        'Construction compares the proposal with fictional thresholds. In '
            'Documents, add fictional text records and investigate conflicting '
            'or ambiguous fields before confirming values.',
        4,
      ),
      step(
        '4. Review registration and dependencies',
        'Use Registration to record progress through the demo checklist. '
            'Dependencies shows how unresolved items affect later steps.',
        6,
      ),
      step(
        '5. Read the preflight report',
        'Review the overall result, source clauses and missing inputs. Update '
            'the property or documents to resolve issues, then reopen the report.',
        8,
      ),
      step(
        '6. Explore a rule change',
        'RegulationDiff compares the fictional source versions and shows which '
            'saved demo profiles would change. Rule review lets you inspect '
            'and approve the fictional amendment for the local demonstration.',
        9,
      ),
    ],
  );
}
