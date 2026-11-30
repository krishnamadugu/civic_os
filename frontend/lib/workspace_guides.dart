part of 'main.dart';

class _CurrentRules extends StatelessWidget {
  const _CurrentRules(this.data);
  final Json data;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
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
      panel('Government regulations', [
        const Text(
          'CivicOS has no verified current rule package for real Guntur parcels. '
          'Confirm the operative orders, amendments and parcel applicability '
          'with the responsible authority.',
        ),
        _guideLink(
          'APCRDA orders and rules',
          'https://crda.ap.gov.in/APCRDAV2/Views/DynamicHorizantalGovTab.aspx',
        ),
        _guideLink('Andhra Pradesh Gazette', 'https://apegazette.cgg.gov.in/'),
        _guideLink(
          'PMAY-U 2.0 guidelines',
          'https://pmay-urban.gov.in/guideline',
        ),
      ]),
    ],
  );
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

class _GovernmentProcess extends StatelessWidget {
  const _GovernmentProcess();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _Notice(
        icon: Icons.info_outline,
        text:
            'Use this Guntur guide to identify what to verify with the '
            'authority. The applicable sequence and requirements depend on '
            'the parcel and application type.',
      ),
      _guideStep(
        '1. Confirm the parcel and planning authority',
        'Gather the survey or plot reference and recorded boundaries. Ask the '
            'municipality or planning authority to confirm jurisdiction, '
            'sanctioned land use and layout status for that parcel.',
        _guideLink(
          'Guntur municipal services',
          'https://guntur.cdma.ap.gov.in/services',
        ),
      ),
      _guideStep(
        '2. Confirm deed and registration requirements',
        'If the transaction involves a deed, ask the registrar which office, '
            'documents, valuation basis and fees apply. Keep the relevant '
            'records available for the building application.',
        _guideLink(
          'Guntur Registration and Stamps',
          'https://guntur.ap.gov.in/registrations-and-stamps-department/',
        ),
      ),
      _guideStep(
        '3. Prepare the building application',
        'Confirm the applicable building rules and application route with '
            'the authority. Ask which drawings, ownership records, '
            'professional sign-offs and clearances the application needs.',
      ),
      _guideStep(
        '4. Submit and track review',
        'The state portal directs layout and building permission applicants '
            'to APDPMS 2.0. Use the confirmed service, retain the reference '
            'number and respond to requests for revisions or additional records.',
        _guideLink('APDPMS 2.0', 'https://portal.apdpms.ap.gov.in/'),
      ),
      _guideStep(
        '5. Check permit conditions and completion requirements',
        'Review the written decision and approved plans. Confirm inspection, '
            'completion and occupancy requirements with the issuing authority, '
            'including any requirements for changes to the approved scheme.',
      ),
    ],
  );
}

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
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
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
