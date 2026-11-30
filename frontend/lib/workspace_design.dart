part of 'main.dart';

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 8),
    child: Row(
      children: [
        _IconTile(
          Icons.layers_outlined,
          foreground: Color(0xffb7ebcb),
          background: Color(0xff31534e),
        ),
        SizedBox(width: 11),
        Expanded(
          child: Text(
            'CivicOS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}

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
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 12,
    runSpacing: 10,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: teal, size: 22),
          const SizedBox(width: 9),
          Flexible(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
          ),
        ],
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xfff5ebdb),
          borderRadius: BorderRadius.circular(40),
        ),
        child: Text(
          scope,
          style: const TextStyle(
            color: Color(0xff714717),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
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
  });
  final List<dynamic> properties;
  final ValueChanged<int> go;
  final void Function(String, int) openProperty;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _DashboardHero(onCreate: () => go(2), onBrowse: () => go(1)),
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
              'Try a home pickup request and follow its progress.',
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
              'Start with the 120 sq yd example in the property form.',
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
  const _DashboardHero({required this.onCreate, required this.onBrowse});
  final VoidCallback onCreate;
  final VoidCallback onBrowse;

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
                'Review before you build.',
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
                'Check a proposed layout, compare property records, and see how a rule change affects your project.',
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
                    child: const Text('Create a property'),
                  ),
                  TextButton(
                    onPressed: onBrowse,
                    child: const Text('Open properties'),
                  ),
                ],
              ),
            ],
          ),
        );
        final diagram = Semantics(
          image: true,
          label:
              'Illustrative site plan showing an envelope within the plot boundary',
          child: SizedBox(
            width: double.infinity,
            height: wide ? 258 : 186,
            child: const ColoredBox(
              color: Color(0xff163a3b),
              child: CustomPaint(painter: _BlueprintPainter()),
            ),
          ),
        );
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

class _BlueprintPainter extends CustomPainter {
  const _BlueprintPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()..color = const Color(0xff255051);
    for (var x = 0.0; x < size.width; x += 18) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 18) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final scale = math.min(size.width / 310, size.height / 240);
    canvas.translate(
      (size.width - 310 * scale) / 2,
      (size.height - 240 * scale) / 2,
    );
    canvas.scale(scale);

    const site = Rect.fromLTWH(64, 43, 182, 150);
    const envelope = Rect.fromLTWH(86, 79, 138, 94);
    final boundary = Paint()
      ..color = const Color(0xffa6d9ca)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final setback = Paint()
      ..color = const Color(0xff66c5a7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawRect(site, Paint()..color = const Color(0xff1f4948));
    canvas.drawRect(site, boundary);
    canvas.drawRect(envelope, Paint()..color = const Color(0xff37695e));
    canvas.drawRect(envelope, setback);
    canvas.drawLine(const Offset(155, 79), const Offset(155, 104), setback);
    canvas.drawLine(const Offset(155, 145), const Offset(155, 173), setback);
    canvas.drawLine(const Offset(86, 125), const Offset(103, 125), setback);
    canvas.drawLine(const Offset(207, 125), const Offset(224, 125), setback);

    canvas.drawLine(const Offset(64, 33), const Offset(246, 33), boundary);
    canvas.drawLine(const Offset(64, 28), const Offset(64, 38), boundary);
    canvas.drawLine(const Offset(246, 28), const Offset(246, 38), boundary);
    canvas.drawLine(const Offset(255, 43), const Offset(255, 193), boundary);
    canvas.drawLine(const Offset(250, 43), const Offset(260, 43), boundary);
    canvas.drawLine(const Offset(250, 193), const Offset(260, 193), boundary);

    void caption(
      String text,
      Offset center, {
      double fontSize = 10,
      double tracking = 1.2,
    }) {
      final label = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: const Color(0xffdaeee6),
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: tracking,
            fontFamily: "Roboto",
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, center - Offset(label.width / 2, label.height / 2));
      label.dispose();
    }

    caption('PLOT BOUNDARY', const Offset(155, 20));
    caption('BUILDABLE', const Offset(155, 117), fontSize: 11);
    caption('ENVELOPE', const Offset(155, 135), fontSize: 11);
    caption('ILLUSTRATIVE SITE PLAN', const Offset(155, 214), fontSize: 9);
  }

  @override
  bool shouldRepaint(_BlueprintPainter oldDelegate) => false;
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
  });

  final double minColumnWidth;
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = ((constraints.maxWidth + gap) / (minColumnWidth + gap))
          .floor()
          .clamp(1, children.length.clamp(1, 3));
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
