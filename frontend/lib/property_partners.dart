part of 'main.dart';

enum _PartnerRole {
  captain('Captain', ['Identity reviewed', 'Service ID reviewed']),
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

  bool get requiresWorkSample => this != captain;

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
  _ProviderRegistry(this.api);
  final CivicApi api;
  final applications = <_Partner>[];

  Iterable<_Partner> get verified => [
    ..._samplePartners,
    ...applications,
  ].where((partner) => partner.status == _ReviewStatus.verified);

  Future<void> load({bool admin = false}) async {
    final data = await api.call(admin ? 'admin/partners' : 'partners') as Json;
    final records = (data['applications'] as List)
        .cast<Json>()
        .map(_Partner.fromJson)
        .toList();
    applications
      ..clear()
      ..addAll(records);
  }

  Future<void> apply(
    String name,
    _PartnerRole role,
    _Region region,
    _DemoIdentity identity,
    _DemoWork? work,
  ) async {
    await api.call(
      'partners',
      method: 'POST',
      body: {
        'name': name,
        'role': role.name,
        'region': region.name,
        'identity': identity.name,
        if (work != null) 'work': work.name,
      },
    );
  }

  Future<void> review(_Partner partner, _ReviewStatus status) async {
    await api.call(
      'admin/partners/${partner.id}/decision',
      method: 'POST',
      body: {'status': status.name},
    );
    await load(admin: true);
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
  bool submitting = false;
  String? submitError;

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
              'Use a fictional name and the sample documents provided here.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: name,
              maxLength: 48,
              decoration: const InputDecoration(
                labelText: 'Fictional display name',
              ),
              validator: (value) =>
                  _labelError(value, minLength: 2, maxLength: 48),
            ),
            DropdownButtonFormField<_PartnerRole>(
              initialValue: role,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Provider role'),
              items: [
                for (final role in _PartnerRole.values)
                  DropdownMenuItem(value: role, child: Text(role.title)),
              ],
              onChanged: (value) {
                if (value == null || value == role) return;
                setState(() {
                  role = value;
                  credentialAdded = false;
                  work = null;
                });
              },
            ),
            if (role == _PartnerRole.captain)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Captains pick up and return documents. The demo asks for a sample identity and service ID.',
                  style: TextStyle(color: muted, height: 1.4),
                ),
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
            _sampleField('Identity document', identity, {
              for (final sample in _DemoIdentity.values) sample: sample.title,
            }, (value) => setState(() => identity = value)),
            const SizedBox(height: 12),
            _sampleField(role.credential, credentialAdded ? true : null, {
              true: 'Sample ${role.credential.toLowerCase()}',
            }, (value) => setState(() => credentialAdded = value)),
            if (role.requiresWorkSample) ...[
              const SizedBox(height: 12),
              _sampleField('Previous work or portfolio', work, {
                for (final sample in _DemoWork.values) sample: sample.title,
              }, (value) => setState(() => work = value)),
            ],
            if (submitError case final String message)
              _Notice(icon: Icons.error_outline, text: message, tone: rust),
            TextButton.icon(
              onPressed: () => setState(() {
                identity = _DemoIdentity.aadhaar;
                work = role.requiresWorkSample ? _DemoWork.portfolio : null;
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
        onPressed: submitting ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: submitting ? null : submit,
        child: const Text('Submit demo application'),
      ),
    ],
  );

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      submitting = true;
      submitError = null;
    });
    try {
      await widget.registry.apply(
        name.text.trim(),
        role,
        region,
        identity!,
        work,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          submitting = false;
          submitError = 'Could not save the application. Try again.';
        });
      }
    }
  }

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
              leading: const Icon(Icons.verified_outlined, color: accentGreen),
              title: Text(partner.name),
              subtitle: Text(partner.role.title),
            ),
        ]),
        panel('Application status', [
          const Text(
            'Track applications submitted to this demo workspace. An admin reviews them before approved partners appear in the directory.',
          ),
          TextButton(
            onPressed: () async {
              final saved = await _applyAsPartner(context, widget.registry);
              if (!mounted || saved != true) return;
              try {
                await widget.registry.load();
                if (mounted) setState(() {});
              } catch (_) {
                if (mounted) {
                  _showToast(
                    this.context,
                    'Could not refresh application status.',
                    error: true,
                  );
                }
              }
            },
            child: const Text('Apply as a partner'),
          ),
          if (widget.registry.applications.isEmpty)
            const Text('No demo applications yet.'),
          for (final partner in widget.registry.applications.reversed)
            _PartnerApplicationTile(partner: partner),
        ]),
      ],
    );
  }
}

class _PartnerApplicationTile extends StatelessWidget {
  const _PartnerApplicationTile({required this.partner, this.onReview});
  final _Partner partner;
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(partner.name),
    subtitle: Text(
      '${partner.role.title} · ${partner.region.title} · ${partner.status.title}',
    ),
    trailing: onReview == null
        ? null
        : TextButton(onPressed: onReview, child: const Text('Review')),
  );
}

class _PartnerAdminConsole extends StatefulWidget {
  const _PartnerAdminConsole({
    required this.registry,
    required this.onSignOut,
    required this.onRuleReview,
  });
  final _ProviderRegistry registry;
  final VoidCallback onSignOut;
  final VoidCallback onRuleReview;

  @override
  State<_PartnerAdminConsole> createState() => _PartnerAdminConsoleState();
}

class _PartnerAdminConsoleState extends State<_PartnerAdminConsole> {
  Future<void> review(_Partner partner) async {
    final status = await _reviewPartner(context, partner);
    if (!mounted || status == null) return;
    try {
      await widget.registry.review(partner, status);
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) {
        _showToast(context, 'Could not record the decision.', error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('CivicOS · Demo admin'),
      actions: [
        TextButton(
          onPressed: widget.onSignOut,
          child: const Text('Sign out of admin'),
        ),
        const SizedBox(width: 12),
      ],
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: panel('Partner review queue', [
            const Text(
              'Review fictional applications made in this demo workspace. Approved partners appear in the directory.',
              style: TextStyle(color: muted, height: 1.45),
            ),
            TextButton.icon(
              onPressed: widget.onRuleReview,
              icon: const Icon(Icons.rate_review_outlined),
              label: const Text('Rule review'),
            ),
            const SizedBox(height: 12),
            if (widget.registry.applications.isEmpty)
              const Text('No demo applications yet.'),
            for (final partner in widget.registry.applications.reversed)
              _PartnerApplicationTile(
                partner: partner,
                onReview: partner.status == _ReviewStatus.pending
                    ? () => review(partner)
                    : null,
              ),
          ], icon: Icons.fact_check_outlined),
        ),
      ),
    ),
  );
}

Future<_ReviewStatus?> _reviewPartner(BuildContext context, _Partner partner) {
  final checked = <String>{};
  final work = partner.role.requiresWorkSample ? partner.work : null;
  final checks = [
    ...partner.role.checks,
    if (work != null) 'Previous work reviewed',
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
              if (work != null)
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
