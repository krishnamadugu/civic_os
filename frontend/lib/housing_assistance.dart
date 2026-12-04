part of 'main.dart';

enum _HousingGoal {
  build(
    'Build on my land',
    Icons.construction_outlined,
    'Beneficiary-Led Construction (BLC)',
    'Support to build a new home on land available to your household.',
    'Ask your municipality about local participation and which records can show your rights to the land.',
  ),
  buy(
    'Find an affordable home',
    Icons.home_work_outlined,
    'Affordable Housing in Partnership (AHP)',
    'A route to buy a home in an approved affordable housing project.',
    'Ask your municipality whether any approved projects are accepting applications and where to see the project list.',
  ),
  rent(
    'Find affordable rental housing',
    Icons.key_outlined,
    'Affordable Rental Housing (ARH)',
    'A route to rent a home through a participating affordable rental project.',
    'Ask where participating rental projects are listed and check who can apply and what the rent covers.',
  ),
  loan(
    'Get help with home-loan interest',
    Icons.account_balance_outlined,
    'Interest Subsidy Scheme (ISS)',
    'Help with interest on a qualifying home loan.',
    'Ask a participating lender which loan, property and household details it will use to check eligibility.',
  );

  const _HousingGoal(
    this.title,
    this.icon,
    this.scheme,
    this.summary,
    this.next,
  );
  final String title;
  final IconData icon;
  final String scheme;
  final String summary;
  final String next;
}

class _HousingAssistance extends StatefulWidget {
  const _HousingAssistance({required this.api, required this.district});
  final CivicApi api;
  final String district;

  @override
  State<_HousingAssistance> createState() => _HousingAssistanceState();
}

class _HousingAssistanceState extends State<_HousingAssistance> {
  _HousingGoal? goal;
  String answer = 'unknown';
  Future<dynamic>? result;

  @override
  Widget build(BuildContext context) {
    final selected = goal;
    return _WorkspaceSplit(
      primaryFirst: true,
      primary: panel('Find a housing support option', [
        const Text(
          'Pradhan Mantri Awas Yojana – Urban 2.0 (PMAY-U 2.0) is a government housing scheme with different routes for building, buying, renting and home loans. Pick a goal to see where to start.',
          style: TextStyle(color: muted, height: 1.45),
        ),
        const SizedBox(height: 16),
        _ResponsiveGrid(
          minColumnWidth: 260,
          columnSlots: 2,
          gap: 12,
          children: [
            for (final option in _HousingGoal.values)
              Semantics(
                selected: option == selected,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    foregroundColor: option == selected ? accentGreen : ink,
                    backgroundColor: option == selected ? sageTint : cream,
                    side: BorderSide(
                      color: option == selected ? accentGreen : line,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => setState(() => goal = option),
                  child: Row(
                    children: [
                      Icon(option.icon, size: 19, color: accentGreen),
                      const SizedBox(width: 10),
                      Expanded(child: Text(option.title)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        if (selected != null) ...[
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: sageTint,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selected.scheme,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(selected.summary, style: const TextStyle(height: 1.45)),
                const SizedBox(height: 12),
                const Text(
                  'Your next step',
                  style: TextStyle(fontWeight: FontWeight.w800, color: ink),
                ),
                Text(
                  selected.next,
                  style: const TextStyle(height: 1.45, color: muted),
                ),
              ],
            ),
          ),
        ],
      ], icon: Icons.volunteer_activism_outlined),
      aside: panel('Check before you apply', [
        Text(
          'For ${widget.district}, confirm availability with your municipality or the official portal. The scheme checks household details and the criteria for the route you choose.',
          style: const TextStyle(color: muted, height: 1.45),
        ),
        const SizedBox(height: 12),
        const _Notice(
          icon: Icons.info_outline,
          text: 'CivicOS is an information guide. Eligibility and applications are handled through the official scheme.',
        ),
        _guideLink(
          'Open official PMAY-U 2.0 portal',
          'https://pmaymis.gov.in/PMAYMIS2_2024/PmayDefault.aspx',
        ),
        _guideLink(
          'Read PMAY-U 2.0 guidelines',
          'https://pmay-urban.gov.in/pmay-u-2.0-guidelines',
        ),
      ], icon: Icons.account_balance_outlined),
      support: _DetailDisclosure(
        storageId: 'housing-demo',
        title: 'Try the fictional demo check',
        icon: Icons.science_outlined,
        children: [
          const Text(
            'Use a made-up answer to see how CivicOS evaluates a single sample rule.',
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: answer,
            decoration: const InputDecoration(
              labelText: 'Does the fictional applicant own a house?',
            ),
            items: const [
              DropdownMenuItem(value: 'unknown', child: Text('Not sure')),
              DropdownMenuItem(value: 'yes', child: Text('Yes')),
              DropdownMenuItem(value: 'no', child: Text('No')),
            ],
            onChanged: (value) => setState(() {
              answer = value!;
              result = null;
            }),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => setState(() {
              result = widget.api.call(
                'benefits',
                method: 'POST',
                body: {
                  'owns_house': answer == 'unknown' ? null : answer == 'yes',
                },
              );
            }),
            child: const Text('Run sample check'),
          ),
          FutureBuilder<dynamic>(
            future: result,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LinearProgressIndicator();
              }
              if (snapshot.hasError) {
                return const _Notice(
                  icon: Icons.error_outline,
                  text: 'The sample check could not run. Try again.',
                  tone: rust,
                );
              }
              if (!snapshot.hasData) return const SizedBox.shrink();
              return _Notice(
                icon: Icons.info_outline,
                text: switch (snapshot.data['results'][0]['status']) {
                  'satisfied' => 'Meets the fictional rule. The sample applicant reported owning no home.',
                  'violated' => 'Does not meet the fictional rule. The sample applicant reported owning a home.',
                  _ =>
                    'The fictional check needs an answer about home ownership.',
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
