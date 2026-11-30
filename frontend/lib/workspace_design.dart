part of 'main.dart';

class _IconTile extends StatelessWidget {
  const _IconTile(
    this.icon, {
    this.foreground = teal,
    this.background = const Color(0xffe4f1eb),
  });
  final IconData icon;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    width: 42,
    height: 42,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(11),
    ),
    child: Icon(icon, color: foreground, size: 21),
  );
}

class _DialogHeading extends StatelessWidget {
  const _DialogHeading(this.title, this.icon);
  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _IconTile(icon),
      const SizedBox(width: 12),
      Expanded(child: Text(title)),
    ],
  );
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({
    required this.title,
    required this.icon,
    required this.scope,
  });
  final String title;
  final IconData icon;
  final String scope;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xffdef0e7), Color(0xfff8fbf8)],
      ),
      border: Border.all(color: const Color(0xffc9e2d7)),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 10,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _IconTile(icon, foreground: Colors.white, background: teal),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 25,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
            ),
          ],
        ),
        _StatusTag(
          scope,
          tone: const Color(0xff714717),
          icon: Icons.place_outlined,
        ),
      ],
    ),
  );
}

class _StatusTag extends StatelessWidget {
  const _StatusTag(this.text, {this.tone = teal, this.icon});
  final String text;
  final Color tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: tone.withValues(alpha: .09),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, color: tone, size: 15),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              color: tone,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class _DetailDisclosure extends StatelessWidget {
  const _DetailDisclosure({
    required this.storageId,
    required this.title,
    required this.children,
    this.subtitle,
    this.icon,
    this.highlighted = false,
  });

  final String storageId;
  final String title;
  final List<Widget> children;
  final Widget? subtitle;
  final IconData? icon;
  final bool highlighted;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: BoxDecoration(
      color: highlighted ? const Color(0xffedf7f1) : const Color(0xfff8faf9),
      border: Border.all(color: highlighted ? const Color(0xffa9ccba) : line),
      borderRadius: BorderRadius.circular(12),
    ),
    child: ExpansionTile(
      key: PageStorageKey(storageId),
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
      childrenPadding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      expandedAlignment: Alignment.centerLeft,
      leading: icon == null ? null : Icon(icon, color: teal, size: 20),
      title: Text(
        title,
        style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
      ),
      subtitle: subtitle,
      children: children,
    ),
  );
}

class _WorkspaceSplit extends StatelessWidget {
  const _WorkspaceSplit({
    required this.primary,
    required this.aside,
    this.support,
    this.primaryFirst = false,
  });
  final Widget primary;
  final Widget aside;
  final Widget? support;
  final bool primaryFirst;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => constraints.maxWidth >= 900
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [aside, ?support],
                ),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              primaryFirst ? primary : aside,
              primaryFirst ? aside : primary,
              ?support,
            ],
          ),
  );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text, this.tone = teal});
  final IconData icon;
  final String text;
  final Color tone;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
    decoration: BoxDecoration(
      color: tone.withValues(alpha: .08),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        Icon(icon, color: tone, size: 20),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: tone, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({
    required this.properties,
    required this.go,
    required this.openProperty,
    required this.addOwnedProperty,
  });
  final List<dynamic> properties;
  final ValueChanged<int> go;
  final void Function(String, int) openProperty;
  final VoidCallback addOwnedProperty;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _DashboardHero(
        onCreate: addOwnedProperty,
        onMyProperties: () => go(1),
        onBrowse: () => go(browseProperties),
      ),
      const SizedBox(height: 25),
      const Text(
        'Workspace tools',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: ink),
      ),
      const SizedBox(height: 12),
      _ResponsiveGrid(
        minColumnWidth: 210,
        gap: 12,
        children: [
          for (final (title, detail, icon, index) in const [
            (
              'Preflight report',
              'Check the proposal and see what needs attention.',
              Icons.summarize_outlined,
              8,
            ),
            (
              'Document review',
              'Compare measurements across synthetic records.',
              Icons.folder_open_outlined,
              5,
            ),
            (
              'RegulationDiff',
              'Preview which outcomes change under an amendment.',
              Icons.difference_outlined,
              9,
            ),
            (
              'Government process',
              'Choose a district and follow a property checklist.',
              Icons.account_balance_outlined,
              governmentProcess,
            ),
            (
              'Property Concierge',
              'Choose a captain and follow paperwork from pickup to return.',
              Icons.support_agent_outlined,
              concierge,
            ),
            (
              'Property partners',
              'Browse demo captains and specialists or review applications.',
              Icons.badge_outlined,
              partners,
            ),
          ])
            _ToolCard(
              title: title,
              detail: detail,
              icon: icon,
              onTap: () => go(index),
            ),
        ],
      ),
      const SizedBox(height: 25),
      panel('Saved properties', [
        if (properties.isEmpty)
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: _IconTile(Icons.domain_outlined),
            title: Text(
              'No properties yet',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              'Upload fictional records or enter details for a property you already own.',
            ),
          ),
        for (final item in properties.take(3))
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const _IconTile(Icons.domain_outlined),
            title: Text(
              item['profile']['name'] as String,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              item['profile']['jurisdiction'] == 'guntur_demo'
                  ? 'Guntur demo jurisdiction'
                  : 'Jurisdiction unconfirmed',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openProperty(item['id'] as String, 3),
          ),
        if (properties.isNotEmpty)
          TextButton(
            onPressed: () => go(1),
            child: const Text('View all properties'),
          ),
      ]),
    ],
  );
}

class _DashboardHero extends StatelessWidget {
  const _DashboardHero({
    required this.onCreate,
    required this.onMyProperties,
    required this.onBrowse,
  });
  final VoidCallback onCreate;
  final VoidCallback onBrowse;
  final VoidCallback onMyProperties;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(19),
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 690;
        final copy = Padding(
          padding: EdgeInsets.all(wide ? 36 : 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Get your property paperwork moving.',
                style: TextStyle(
                  fontSize: wide ? 48 : 36,
                  fontWeight: FontWeight.w800,
                  color: ink,
                  height: 1.08,
                  letterSpacing: -1.2,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Upload records for a property you already own, choose a captain and track document pickup, approval steps and return.',
                style: TextStyle(fontSize: 16, color: muted, height: 1.48),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilledButton(
                    onPressed: onCreate,
                    child: const Text('Add an existing property'),
                  ),
                  TextButton(
                    onPressed: onMyProperties,
                    child: const Text('My properties'),
                  ),
                  TextButton(
                    onPressed: onBrowse,
                    child: const Text('Browse sample properties'),
                  ),
                ],
              ),
            ],
          ),
        );
        const diagram = _PaperworkSteps();
        return wide
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 6, child: copy),
                    Expanded(flex: 5, child: diagram),
                  ],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [copy, diagram],
              );
      },
    ),
  );
}

class _PaperworkSteps extends StatelessWidget {
  const _PaperworkSteps();

  @override
  Widget build(BuildContext context) => Container(
    color: ink,
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (icon, title) in const [
          (Icons.upload_file_outlined, 'Add property records'),
          (Icons.support_agent_outlined, 'Choose a captain'),
          (Icons.assignment_outlined, 'Track paperwork and approvals'),
        ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                _IconTile(
                  icon,
                  foreground: const Color(0xffd9efbe),
                  background: const Color(0xff31534e),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.title,
    required this.detail,
    required this.icon,
    required this.onTap,
  });
  final String title;
  final String detail;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: line),
    ),
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 144),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _IconTile(icon),
                  const Icon(Icons.chevron_right, color: teal, size: 18),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(detail, style: const TextStyle(color: muted, height: 1.35)),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ResponsiveGrid extends StatelessWidget {
  const _ResponsiveGrid({
    required this.minColumnWidth,
    required this.children,
    this.gap = 16,
    this.columnSlots,
  });

  final double minColumnWidth;
  final List<Widget> children;
  final double gap;
  final int? columnSlots;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = ((constraints.maxWidth + gap) / (minColumnWidth + gap))
          .floor()
          .clamp(1, (columnSlots ?? children.length).clamp(1, 3));
      final width = (constraints.maxWidth - (columns - 1) * gap) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}
