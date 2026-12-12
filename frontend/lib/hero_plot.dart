part of 'main.dart';

class _HeroPlot extends StatefulWidget {
  const _HeroPlot();

  @override
  State<_HeroPlot> createState() => _HeroPlotState();
}

class _HeroPlotState extends State<_HeroPlot> {
  bool updated = true;

  @override
  Widget build(BuildContext context) {
    final transition = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 240);
    Widget figure(String caption, Widget visual) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(height: 176, child: visual),
        ),
        const SizedBox(height: 4),
        Text(caption, style: const TextStyle(color: muted, fontSize: 13)),
      ],
    );

    final photo = figure(
      'Illustrative site photo',
      Image.asset(
        _plotPhoto,
        fit: BoxFit.cover,
        alignment: Alignment.bottomRight,
        semanticLabel: 'Illustrative view of a vacant plot beside a road',
        errorBuilder: (context, error, stackTrace) =>
            const Center(child: Text('Site photo unavailable')),
      ),
    );
    final diagram = figure(
      'Setback diagram',
      ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: updated ? 3 : 2),
          duration: transition,
          curve: Curves.easeOutCubic,
          builder: (context, minimum, _) => CustomPaint(
            key: const ValueKey('riverstone-setback-drawing'),
            painter: _PlotDrawing(minimum),
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cream,
        border: Border.all(color: _homeRule),
        borderRadius: BorderRadius.circular(14),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final sideBySide = constraints.maxWidth >= 490;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Riverstone Plot',
                style: TextStyle(
                  color: ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Text(
                'Front setback from the road',
                style: TextStyle(color: muted, fontSize: 15),
              ),
              const Divider(height: 26, color: _homeRule),
              if (sideBySide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: photo),
                    const SizedBox(width: 12),
                    Expanded(child: diagram),
                  ],
                )
              else
                photo,
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final (label, change) in const [
                      ('Earlier rule', false),
                      ('Updated rule', true),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        selected: updated == change,
                        backgroundColor: cream,
                        selectedColor: _homeSage,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        labelStyle: const TextStyle(fontSize: 14, color: ink),
                        onSelected: (_) => setState(() => updated = change),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Semantics(
                liveRegion: true,
                child: AnimatedContainer(
                  duration: transition,
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                    color: updated ? _homeClayTint : _homeSage,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        updated
                            ? Icons.info_outline
                            : Icons.check_circle_outline,
                        size: 21,
                        color: updated ? _homeClay : _homeGreen,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              updated
                                  ? 'Falls short by 0.5 m'
                                  : 'Clears by 0.5 m',
                              style: TextStyle(
                                color: updated ? _homeClay : _homeGreen,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              updated
                                  ? '2.5 m proposed · 3 m minimum'
                                  : '2.5 m proposed · 2 m minimum',
                              style: const TextStyle(color: ink, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!sideBySide) ...[const SizedBox(height: 12), diagram],
            ],
          );
        },
      ),
    );
  }
}

class _PlotDrawing extends CustomPainter {
  const _PlotDrawing(this.minimum);
  final double minimum;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const sheet = Color(0xffeeeee4);
    const grid = Color(0xffdddfd0);
    const roadColor = Color(0xffdddacc);
    canvas.clipRect(Offset.zero & size);
    canvas.drawColor(sheet, BlendMode.src);
    for (double x = 0; x < size.width; x += 12) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        Paint()..color = grid,
      );
    }
    for (double y = 0; y < size.height; y += 12) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()..color = grid,
      );
    }

    final scale = math.min(size.width / 19, size.height / 13);
    final origin = size.center(Offset(-8 * scale, -5.8 * scale));
    Offset point(double x, double y) => origin + Offset(x * scale, y * scale);
    Rect rectangle(double left, double top, double right, double bottom) =>
        Rect.fromPoints(point(left, top), point(right, bottom));

    final lot = rectangle(0, 0, 16, 9);
    canvas.drawRect(lot, Paint()..color = cream);
    canvas.drawRect(rectangle(0, 9, 16, 11.4), Paint()..color = roadColor);
    final ruleProgress = minimum - 2;
    canvas.drawRect(
      rectangle(0, 9 - minimum, 16, 9),
      Paint()..color = Color.lerp(_homeSage, _homeClayTint, ruleProgress)!,
    );
    canvas.drawRect(
      lot,
      Paint()
        ..color = muted
        ..style = PaintingStyle.stroke,
    );
    final house = rectangle(3, 1.2, 13, 6.5);
    canvas.drawRect(house, Paint()..color = _homeGreen);

    void drawLabel(String label, Offset center, Color color) {
      final text = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
      text.dispose();
    }

    drawLabel('Building footprint', house.center, Colors.white);
    drawLabel('Road', point(8, 10.2), ink);

    final limit = 9 - minimum;
    final limitPaint = Paint()
      ..color = Color.lerp(_homeGreen, _homeClay, ruleProgress)!
      ..strokeWidth = 2;
    for (double x = 0; x < 16; x += .7) {
      canvas.drawLine(
        point(x, limit),
        point(math.min(x + .44, 16), limit),
        limitPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_PlotDrawing oldDelegate) =>
      oldDelegate.minimum != minimum;
}
