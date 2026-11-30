part of 'main.dart';

enum _PartnerRole {
  captain('Captain', ['Identity reviewed', 'Service references reviewed']),
  intermediary('Property intermediary', [
    'Identity reviewed',
    'Applicable agent registration reviewed',
  ]),
  engineer('Engineer', [
    'Identity reviewed',
    'Professional credentials reviewed',
  ]),
  banker('Bank representative', [
    'Identity reviewed',
    'Bank affiliation reviewed',
  ]),
  facilitator('Loan facilitator', [
    'Identity reviewed',
    'Lender authorization reviewed',
  ]);

  const _PartnerRole(this.title, this.checks);
  final String title;
  final List<String> checks;
}

enum _ReviewStatus {
  pending('Awaiting review'),
  verified('Verified in demo'),
  rejected('Declined in demo');

  const _ReviewStatus(this.title);
  final String title;
}

class _Partner {
  const _Partner(this.id, this.name, this.role, this.region, this.status);
  final String id;
  final String name;
  final _PartnerRole role;
  final _Region region;
  final _ReviewStatus status;

  Json toJson() => {
    'id': id,
    'name': name,
    'role': role.name,
    'region': region.name,
    'status': status.name,
  };

  factory _Partner.fromJson(Json data) => _Partner(
    data['id'] as String,
    data['name'] as String,
    _PartnerRole.values.byName(data['role'] as String),
    _Region.values.byName(data['region'] as String),
    _ReviewStatus.values.byName(data['status'] as String),
  );
}

const _samplePartners = [
  _Partner(
    'sample-asha',
    'Asha · Riverbank Desk',
    _PartnerRole.captain,
    _Region.andhra,
    _ReviewStatus.verified,
  ),
  _Partner(
    'sample-ravi',
    'Ravi · Courtyard Desk',
    _PartnerRole.captain,
    _Region.andhra,
    _ReviewStatus.verified,
  ),
  _Partner(
    'sample-nila',
    'Nila · Deccan Desk',
    _PartnerRole.captain,
    _Region.telangana,
    _ReviewStatus.verified,
  ),
  _Partner(
    'sample-kiran',
    'Kiran · Lakeview Desk',
    _PartnerRole.captain,
    _Region.telangana,
    _ReviewStatus.verified,
  ),
  _Partner(
    'sample-engineer',
    'Studio Meridian',
    _PartnerRole.engineer,
    _Region.andhra,
    _ReviewStatus.verified,
  ),
  _Partner(
    'sample-loan',
    'Deccan Loan Desk',
    _PartnerRole.facilitator,
    _Region.telangana,
    _ReviewStatus.verified,
  ),
];

class _ProviderRegistry {
  _ProviderRegistry() {
    try {
      for (final row
          in jsonDecode(readJourneyState(key: _storageKey) ?? '[]') as List) {
        applications.add(_Partner.fromJson(row as Json));
      }
    } on FormatException {
      applications.clear();
    } on TypeError {
      applications.clear();
    } on ArgumentError {
      applications.clear();
    }
  }

  static const _storageKey = 'civicos.demo-partners.v1';
  final applications = <_Partner>[];
  bool savedLocally = true;

  Iterable<_Partner> get verified => [
    ..._samplePartners,
    ...applications,
  ].where((partner) => partner.status == _ReviewStatus.verified);

  void apply(String name, _PartnerRole role, _Region region) {
    applications.add(
      _Partner(
        'application-${DateTime.now().microsecondsSinceEpoch}-${applications.length}',
        name,
        role,
        region,
        _ReviewStatus.pending,
      ),
    );
    _save();
  }

  void review(_Partner partner, _ReviewStatus status) {
    final index = applications.indexWhere((item) => item.id == partner.id);
    if (index == -1 || applications[index].status != _ReviewStatus.pending) {
      return;
    }
    applications[index] = _Partner(
      partner.id,
      partner.name,
      partner.role,
      partner.region,
      status,
    );
    _save();
  }

  void _save() {
    savedLocally = writeJourneyState(
      jsonEncode(applications.map((partner) => partner.toJson()).toList()),
      key: _storageKey,
    );
  }
}

Future<bool?> _applyAsPartner(
  BuildContext context,
  _ProviderRegistry registry,
) => showDialog<bool>(
  context: context,
  builder: (_) => _PartnerApplication(registry: registry),
);

class _PartnerApplication extends StatefulWidget {
  const _PartnerApplication({required this.registry});
  final _ProviderRegistry registry;

  @override
  State<_PartnerApplication> createState() => _PartnerApplicationState();
}

class _PartnerApplicationState extends State<_PartnerApplication> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  var role = _PartnerRole.captain;
  var region = _Region.andhra;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const _DialogHeading(
      'Apply as a property partner',
      Icons.badge_outlined,
    ),
    scrollable: true,
    content: SizedBox(
      width: 400,
      child: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Use a fictional display name. Applications start in review. This demo does not collect IDs, contact details or credentials.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: name,
              maxLength: 48,
              decoration: const InputDecoration(
                labelText: 'Fictional display name',
              ),
              validator: (value) => (value?.trim().length ?? 0) < 2
                  ? 'Enter at least two characters'
                  : null,
            ),
            DropdownButtonFormField<_PartnerRole>(
              initialValue: role,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Provider role'),
              items: [
                for (final role in _PartnerRole.values)
                  DropdownMenuItem(value: role, child: Text(role.title)),
              ],
              onChanged: (value) => setState(() => role = value!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<_Region>(
              initialValue: region,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Service state'),
              items: [
                for (final region in _Region.values)
                  DropdownMenuItem(value: region, child: Text(region.title)),
              ],
              onChanged: (value) => setState(() => region = value!),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (!form.currentState!.validate()) return;
          widget.registry.apply(name.text.trim(), role, region);
          Navigator.pop(context, true);
        },
        child: const Text('Submit demo application'),
      ),
    ],
  );
}

class _PartnerDirectory extends StatefulWidget {
  const _PartnerDirectory({required this.registry, required this.region});
  final _ProviderRegistry registry;
  final _Region region;

  @override
  State<_PartnerDirectory> createState() => _PartnerDirectoryState();
}

class _PartnerDirectoryState extends State<_PartnerDirectory> {
  _PartnerRole? filter;

  @override
  Widget build(BuildContext context) {
    final verified = widget.registry.verified
        .where(
          (partner) =>
              partner.region == widget.region &&
              (filter == null || partner.role == filter),
        )
        .toList();
    return _ResponsiveGrid(
      minColumnWidth: 400,
      children: [
        panel('Verified demo directory', [
          Text(
            'Browse partners in ${widget.region.title}. Verification labels refer to this simulation.',
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<_PartnerRole?>(
            initialValue: filter,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Filter by role'),
            items: [
              const DropdownMenuItem(value: null, child: Text('All roles')),
              for (final role in _PartnerRole.values)
                DropdownMenuItem(value: role, child: Text(role.title)),
            ],
            onChanged: (role) => setState(() => filter = role),
          ),
          if (verified.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text('No verified demo providers match this role.'),
            ),
          for (final partner in verified)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.verified_outlined, color: teal),
              title: Text(partner.name),
              subtitle: Text(partner.role.title),
            ),
        ]),
        panel('Demo verification desk', [
          const Text(
            'Review role-specific checks to simulate the intake decision. Verified captains become available for pickup requests in their service state.',
          ),
          TextButton(
            onPressed: () async {
              await _applyAsPartner(context, widget.registry);
              if (mounted) setState(() {});
            },
            child: const Text('Apply as a partner'),
          ),
          if (!widget.registry.savedLocally)
            const Text(
              'Browser storage is unavailable. Applications are kept for this session.',
            ),
          if (widget.registry.applications.isEmpty)
            const Text('No demo applications yet.'),
          for (final partner in widget.registry.applications.reversed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(partner.name),
              subtitle: Text(
                '${partner.role.title} · ${partner.region.title} · ${partner.status.title}',
              ),
              trailing: partner.status == _ReviewStatus.pending
                  ? TextButton(
                      onPressed: () async {
                        final status = await _reviewPartner(context, partner);
                        if (!mounted || status == null) return;
                        setState(() => widget.registry.review(partner, status));
                      },
                      child: const Text('Review'),
                    )
                  : null,
            ),
        ]),
      ],
    );
  }
}

Future<_ReviewStatus?> _reviewPartner(BuildContext context, _Partner partner) {
  final checked = <String>{};
  return showDialog<_ReviewStatus>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        scrollable: true,
        title: _DialogHeading(
          'Review ${partner.name}',
          Icons.fact_check_outlined,
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Simulate each check before approving this fictional provider.',
              ),
              for (final check in partner.role.checks)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: checked.contains(check),
                  title: Text(check),
                  onChanged: (value) => setState(() {
                    if (value == true) {
                      checked.add(check);
                    } else {
                      checked.remove(check);
                    }
                  }),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _ReviewStatus.rejected),
            child: const Text('Decline'),
          ),
          FilledButton(
            onPressed: checked.length == partner.role.checks.length
                ? () => Navigator.pop(context, _ReviewStatus.verified)
                : null,
            child: const Text('Approve demo provider'),
          ),
        ],
      ),
    ),
  );
}
