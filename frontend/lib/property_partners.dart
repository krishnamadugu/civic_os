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

  String get credential => switch (this) {
    captain => 'Employment or service ID',
    intermediary => 'Agent registration',
    engineer => 'Professional registration',
    banker => 'Bank employee ID',
    facilitator => 'Lender authorization',
  };
}

enum _ReviewStatus {
  pending('Awaiting review'),
  verified('Verified in demo'),
  rejected('Declined in demo');

  const _ReviewStatus(this.title);
  final String title;
}

enum _DemoIdentity {
  aadhaar('Sample Aadhaar'),
  governmentId('Sample government ID');

  const _DemoIdentity(this.title);
  final String title;
}

enum _DemoWork {
  portfolio('Sample portfolio'),
  reference('Sample previous-work reference');

  const _DemoWork(this.title);
  final String title;
}

class _Partner {
  const _Partner(
    this.id,
    this.name,
    this.role,
    this.region,
    this.status, {
    this.identity,
    this.work,
  });
  final String id;
  final String name;
  final _PartnerRole role;
  final _Region region;
  final _ReviewStatus status;
  final _DemoIdentity? identity;
  final _DemoWork? work;

  Json toJson() => {
    'id': id,
    'name': name,
    'role': role.name,
    'region': region.name,
    'status': status.name,
    if (identity != null) 'identity': identity!.name,
    if (work != null) 'work': work!.name,
  };

  factory _Partner.fromJson(Json data) => _Partner(
    data['id'] as String,
    data['name'] as String,
    _PartnerRole.values.byName(data['role'] as String),
    _Region.values.byName(data['region'] as String),
    _ReviewStatus.values.byName(data['status'] as String),
    identity: _DemoIdentity.values
        .where((item) => item.name == data['identity'])
        .firstOrNull,
    work: _DemoWork.values
        .where((item) => item.name == data['work'])
        .firstOrNull,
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

  void apply(
    String name,
    _PartnerRole role,
    _Region region,
    _DemoIdentity identity,
    _DemoWork work,
  ) {
    applications.add(
      _Partner(
        'application-${DateTime.now().microsecondsSinceEpoch}-${applications.length}',
        name,
        role,
        region,
        _ReviewStatus.pending,
        identity: identity,
        work: work,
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
      identity: partner.identity,
      work: partner.work,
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
  _DemoIdentity? identity;
  _DemoWork? work;
  bool credentialAdded = false;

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
              'Use a fictional name and select sample evidence. Real IDs, uploads and portfolio URLs are outside this demo.',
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
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 10),
            const Text(
              'Verification evidence',
              style: TextStyle(
                color: ink,
                fontWeight: FontWeight.w800,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 12),
            _sampleField(
              'Identity document',
              identity,
              {for (final sample in _DemoIdentity.values) sample: sample.title},
              (value) => setState(() => identity = value),
            ),
            const SizedBox(height: 12),
            _sampleField(
              role.credential,
              credentialAdded ? true : null,
              {true: 'Sample ${role.credential.toLowerCase()}'},
              (value) => setState(() => credentialAdded = value),
            ),
            const SizedBox(height: 12),
            _sampleField(
              'Previous work or portfolio',
              work,
              {for (final sample in _DemoWork.values) sample: sample.title},
              (value) => setState(() => work = value),
            ),
            TextButton.icon(
              onPressed: () => setState(() {
                identity = _DemoIdentity.aadhaar;
                work = _DemoWork.portfolio;
                credentialAdded = true;
              }),
              icon: const Icon(Icons.playlist_add_check_outlined),
              label: const Text('Use sample evidence'),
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
          widget.registry.apply(
            name.text.trim(),
            role,
            region,
            identity!,
            work!,
          );
          Navigator.pop(context, true);
        },
        child: const Text('Submit demo application'),
      ),
    ],
  );

  Widget _sampleField<T>(
    String label,
    T? selected,
    Map<T, String> samples,
    ValueChanged<T> onChanged,
  ) => DropdownButtonFormField<T>(
    key: ValueKey((label, selected)),
    initialValue: selected,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final sample in samples.entries)
        DropdownMenuItem(
          value: sample.key,
          child: Text(sample.value, overflow: TextOverflow.ellipsis),
        ),
    ],
    validator: (value) => value == null ? 'Choose sample evidence' : null,
    onChanged: (value) {
      if (value != null) onChanged(value);
    },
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
  final checks = [
    ...partner.role.checks,
    if (partner.work != null) 'Previous work reviewed',
  ];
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
              if (partner.identity case final identity?) ...[
                const SizedBox(height: 12),
                _StatusTag(identity.title, icon: Icons.badge_outlined),
                _StatusTag(
                  'Sample ${partner.role.credential.toLowerCase()}',
                  icon: Icons.work_outline,
                ),
              ],
              if (partner.work case final work?)
                _StatusTag(work.title, icon: Icons.folder_outlined),
              for (final check in checks)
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
            onPressed: checked.length == checks.length
                ? () => Navigator.pop(context, _ReviewStatus.verified)
                : null,
            child: const Text('Approve demo provider'),
          ),
        ],
      ),
    ),
  );
}
