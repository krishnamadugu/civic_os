part of 'main.dart';

class _IconTile extends StatelessWidget {
  const _IconTile(
    this.icon, {
    this.foreground = accentGreen,
    this.background = sageTint,
    this.size = 42,
  });
  final IconData icon;
  final Color foreground;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(11),
    ),
    child: Icon(icon, color: foreground, size: size / 2),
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
    this.description,
  });
  final String title;
  final IconData icon;
  final String scope;
  final String? description;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    decoration: BoxDecoration(
      color: cream,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(16),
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
            _IconTile(icon, size: 46),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 26,
                      letterSpacing: -.45,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  if (description case final String detail)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        detail,
                        style: const TextStyle(color: muted, height: 1.35),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        _StatusTag(scope, tone: muted, icon: Icons.place_outlined),
      ],
    ),
  );
}

class _PropertyToolbar extends StatelessWidget {
  const _PropertyToolbar({
    required this.section,
    required this.propertyId,
    required this.properties,
    required this.busy,
    required this.selectProperty,
    required this.selectSection,
  });

  final int section;
  final String? propertyId;
  final Map<String, String> properties;
  final bool busy;
  final ValueChanged<String?> selectProperty;
  final ValueChanged<int> selectSection;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: cream,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(14),
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final picker = DropdownButtonFormField<String>(
          key: ValueKey(propertyId),
          initialValue: propertyId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Selected property'),
          items: [
            for (final property in properties.entries)
              DropdownMenuItem(
                value: property.key,
                child: Text(property.value, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: busy ? null : selectProperty,
        );
        final tools = Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final (index, title) in const [
              (3, 'Profile'),
              (4, 'Buildable area'),
              (5, 'Records'),
              (6, 'Checklist'),
              (7, 'Task sequence'),
              (8, 'Preflight checks'),
            ])
              ChoiceChip(
                label: Text(title),
                showCheckmark: false,
                selectedColor: sageTint,
                selected: index == section,
                onSelected: busy
                    ? null
                    : (selected) {
                        if (selected) selectSection(index);
                      },
              ),
          ],
        );
        return constraints.maxWidth >= 920
            ? Row(
                children: [
                  SizedBox(width: 265, child: picker),
                  const SizedBox(width: 16),
                  Expanded(child: tools),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [picker, const SizedBox(height: 8), tools],
              );
      },
    ),
  );
}

class _StatusTag extends StatelessWidget {
  const _StatusTag(this.text, {this.tone = accentGreen, this.icon});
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
              fontSize: 13,
              fontWeight: FontWeight.w500,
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
    this.initiallyExpanded = false,
  });

  final String storageId;
  final String title;
  final List<Widget> children;
  final Widget? subtitle;
  final IconData? icon;
  final bool highlighted;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: BoxDecoration(
      color: highlighted ? sageTint : cream,
      border: Border.all(color: highlighted ? const Color(0xffacc9b0) : line),
      borderRadius: BorderRadius.circular(12),
    ),
    child: ExpansionTile(
      key: PageStorageKey(storageId),
      initiallyExpanded: initiallyExpanded,
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
      childrenPadding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      expandedAlignment: Alignment.centerLeft,
      leading: icon == null ? null : Icon(icon, color: accentGreen, size: 20),
      title: Text(
        title,
        style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
      ),
      subtitle: subtitle,
      children: [
        for (final (index, child) in children.indexed)
          KeyedSubtree(key: PageStorageKey(index), child: child),
      ],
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
              const SizedBox(width: 20),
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
  const _Notice({
    required this.icon,
    required this.text,
    this.tone = accentGreen,
  });
  final IconData icon;
  final String text;
  final Color tone;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
    decoration: BoxDecoration(
      color: tone.withValues(alpha: .07),
      border: Border.all(color: tone.withValues(alpha: .24)),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: tone, size: 20),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: tone, fontWeight: FontWeight.w500),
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
                'Plan your property paperwork',
                style: TextStyle(
                  fontSize: wide ? 39 : 29,
                  fontWeight: FontWeight.w700,
                  color: ink,
                  height: 1.08,
                  letterSpacing: -1.2,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Add a property to see which records to gather, compare the details, and follow a checklist for your next step.',
                style: TextStyle(fontSize: 16, color: muted, height: 1.5),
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
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xff203a2d), Color(0xff2f5d44)],
      ),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (icon, title, detail) in const [
          (
            Icons.upload_file_outlined,
            'Add property details',
            'Enter measurements or try a fictional record.',
          ),
          (
            Icons.assignment_outlined,
            'Review your checklist',
            'See what to gather and which details to compare.',
          ),
          (
            Icons.support_agent_outlined,
            'Try the concierge demo',
            'Choose a sample captain and track pickup and return.',
          ),
        ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                _IconTile(
                  icon,
                  foreground: cream,
                  background: const Color(0xff38634d),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        detail,
                        style: const TextStyle(
                          color: Color(0xffd9e9dc),
                          fontSize: 13,
                        ),
                      ),
                    ],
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
                  const Icon(Icons.chevron_right, color: accentGreen, size: 18),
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
