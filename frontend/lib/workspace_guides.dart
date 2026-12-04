part of 'main.dart';

class _CurrentRules extends StatelessWidget {
  const _CurrentRules(this.data, this.region, this.district);
  final Json data;
  final _Region region;
  final String district;

  @override
  Widget build(BuildContext context) {
    final sources = _DistrictSources(region, district);
    if (region != _Region.andhra || district != 'guntur') return sources;
    final checkedOn = _ruleDate(context, data['as_of']);
    return _WorkspaceSplit(
      primaryFirst: true,
      primary: panel('Active CivicOS rules', [
        const Text(
          'These example rules show how CivicOS checks a proposed home in the Guntur demo. For a real property, ask the relevant local office which rules apply.',
          style: TextStyle(color: muted, height: 1.45),
        ),
        if (checkedOn != null) ...[
          const SizedBox(height: 10),
          _StatusTag('Demo reports use the rules in effect on $checkedOn'),
        ],
        const SizedBox(height: 14),
        for (final rule in (data['rules'] as List).cast<Json>())
          _ruleCard(context, rule),
      ], icon: Icons.fact_check_outlined),
      aside: sources,
    );
  }

  Widget _ruleCard(BuildContext context, Json rule) {
    final id = rule['id'];
    final assertion = rule['assertion'] as Json?;
    final limit = _ruleLimit(assertion);
    final (title, explanation) = switch (id) {
      'road' => (
        'Width of the road beside the plot',
        'Compare the entered road width with the limit shown above. For a real project, confirm which road measurement the planning office uses.',
      ),
      'height' => (
        'Height of the planned building',
        'The demo compares the total height entered for the building. Ask the planning office how it defines building height for a real proposal.',
      ),
      'area' => (
        'Size of the plot',
        'Use the land area entered for the plot. CivicOS also compares it with width × depth when both measurements are available.',
      ),
      'floors' => (
        'Number of floors',
        'Use the number of floors entered for the proposed building.',
      ),
      'front' => (
        'Space between the road and the building',
        'This is called the front setback. Measure from the road-facing plot boundary to the proposed building.',
      ),
      'housing-demo' => (
        'Home ownership question · demo only',
        'The fictional housing check asks whether the sample applicant already owns a home. Use Housing assistance for official scheme information.',
      ),
      _ => (
        rule['title'] as String,
        'Open the archived wording below for the exact check.',
      ),
    };
    final summary = id == 'housing-demo' && assertion?['value'] == false
        ? 'The sample applicant says they do not own a home'
        : limit;
    final source = rule['source'] as Json;
    final effective = _ruleDate(context, rule['effective_from']);
    return _DetailDisclosure(
      storageId: 'rule/$id',
      icon: id == 'housing-demo'
          ? Icons.home_outlined
          : Icons.straighten_outlined,
      title: title,
      subtitle: summary == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                summary,
                style: const TextStyle(
                  color: accentGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
      children: [
        Text(explanation, style: const TextStyle(color: muted, height: 1.45)),
        const SizedBox(height: 10),
        Text(
          'Demo version ${rule['version']}${effective == null ? '' : ' · Used from $effective'}',
        ),
        const SizedBox(height: 10),
        _DetailDisclosure(
          storageId: 'rule-source/$id',
          icon: Icons.description_outlined,
          title: 'Archived rule text',
          children: [
            Text(source['excerpt'] as String),
            const SizedBox(height: 6),
            Text(
              'Archive ${source['source_id']} · Section ${source['clause']} · Page ${source['page']}',
            ),
            if (rule['reviewer'] case final String reviewer)
              Text(
                reviewer == 'Built-in synthetic fixture'
                    ? 'Review record: included with the demo'
                    : 'Demo review recorded by $reviewer',
              ),
          ],
        ),
      ],
    );
  }
}

String? _ruleDate(BuildContext context, Object? value) {
  if (value is! String) return null;
  final date = DateTime.tryParse(value);
  return date == null
      ? value
      : MaterialLocalizations.of(context).formatFullDate(date);
}

String? _ruleLimit(Json? assertion) {
  final value = assertion?['value'];
  if (value is! String && value is! num) return null;
  final comparison = switch (assertion?['op']) {
    'ge' => 'At least',
    'gt' => 'More than',
    'le' => 'At most',
    'lt' => 'Less than',
    'eq' => 'Exactly',
    _ => null,
  };
  if (comparison == null) return null;
  final unit = switch (assertion?['unit']) {
    'm2' => ' m²',
    'm' => ' m',
    'yd2' => ' yd²',
    'ft' => ' ft',
    'count' when assertion?['field'] == 'floors' =>
      value.toString() == '1' ? ' floor' : ' floors',
    _ => '',
  };
  return '$comparison $value$unit';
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
        'Planning a real project in $name, ${region.title}? Start with the district portal '
        'to find the office responsible for your property. Ask that office which building '
        'rules and recent changes apply to your plot.',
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
      final uri = Uri.tryParse(url);
      final opened =
          uri != null &&
          uri.scheme == 'https' &&
          uri.host.isNotEmpty &&
          uri.userInfo.isEmpty &&
          await launchUrl(uri);
      if (!opened && context.mounted) {
        _showToast(context, 'Could not open $title.', error: true);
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
    'Review registration and step order',
    'Use Registration to see the records attached to your property and track the checklist. '
        'Step order explains which tasks are easier after you gather the records.',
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
                      color: Color(0xffdcece0),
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
                    color: cream,
                    backgroundColor: const Color(0xff38634d),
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
      selectedTileColor: sageTint,
      selectedColor: accentGreen,
      leading: CircleAvatar(
        radius: 15,
        backgroundColor: selected ? accentGreen : const Color(0xffeff5ee),
        foregroundColor: selected ? Colors.white : muted,
        child: Text('${step + 1}'),
      ),
      title: Text(title),
      onTap: () => select(step),
    );
  }
}
