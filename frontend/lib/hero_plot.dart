part of 'main.dart';

class _HeroPlot extends StatefulWidget {
  const _HeroPlot();

  @override
  State<_HeroPlot> createState() => _HeroPlotState();
}

class _HeroPlotState extends State<_HeroPlot> {
  bool updated = true;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: const Color(0xff142b24),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Riverstone Plot',
          style: TextStyle(
            color: cream,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Text(
          'Front setback · fictional Guntur example',
          style: TextStyle(color: Color(0xffc3dacf)),
        ),
        const SizedBox(height: 10),
        ExcludeSemantics(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: updated ? 3 : 2),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 440),
            curve: Curves.easeInOutCubic,
            builder: (context, minimum, _) => SizedBox(
              height: 225,
              child: CustomPaint(painter: _PlotDrawing(minimum)),
            ),
          ),
        ),
        const SizedBox(height: 12),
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
                  selectedColor: const Color(0xffb9e9cb),
                  onSelected: (_) => setState(() => updated = change),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Semantics(
          liveRegion: true,
          child: Text(
            updated
                ? '2.5 m proposed · 3 m minimum · Falls short by 0.5 m'
                : '2.5 m proposed · 2 m minimum · Clears by 0.5 m',
            style: TextStyle(
              color: updated
                  ? const Color(0xffffc58d)
                  : const Color(0xffb9e9cb),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class _PlotDrawing extends CustomPainter {
  const _PlotDrawing(this.minimum);
  final double minimum;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final scale = math.min(size.width / 27, size.height / 19);
    canvas.clipRect(Offset.zero & size);
    final origin = size.center(Offset(0, 2.6 * scale));
    Offset point(double x, double y, [double z = 0]) =>
        origin + Offset((x - y) * scale, (x + y) * scale * .40 - z * scale);
    Path quad(Offset a, Offset b, Offset c, Offset d) =>
        Path()..addPolygon([a, b, c, d], true);
    final grid = Paint()
      ..color = const Color(0xff28483b)
      ..strokeWidth = 1;
    for (var index = -11; index <= 11; index++) {
      final x = index.toDouble();
      canvas.drawLine(point(x, -11), point(x, 11), grid);
      canvas.drawLine(point(-11, x), point(11, x), grid);
    }

    final plot = quad(point(-6, -6), point(6, -6), point(6, 7), point(-6, 7));
    canvas.drawPath(plot, Paint()..color = const Color(0xff244839));
    canvas.drawPath(
      plot,
      Paint()
        ..color = const Color(0xff9cd8b1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    const front = 7 - 2.5;
    final left = quad(
      point(-3.5, front),
      point(-3.5, -3),
      point(-3.5, -3, 5),
      point(-3.5, front, 5),
    );
    final face = quad(
      point(-3.5, front),
      point(3.5, front),
      point(3.5, front, 5),
      point(-3.5, front, 5),
    );
    final right = quad(
      point(3.5, -3),
      point(3.5, front),
      point(3.5, front, 5),
      point(3.5, -3, 5),
    );
    final roof = quad(
      point(-3.5, -3, 5),
      point(3.5, -3, 5),
      point(3.5, front, 5),
      point(-3.5, front, 5),
    );
    canvas.drawPath(left, Paint()..color = const Color(0xff396855));
    canvas.drawPath(face, Paint()..color = const Color(0xff44866a));
    canvas.drawPath(right, Paint()..color = const Color(0xff2f6955));
    canvas.drawPath(roof, Paint()..color = const Color(0xff83bc9b));
    final edges = Paint()
      ..color = const Color(0xffa8d7ba)
      ..style = PaintingStyle.stroke;
    for (final path in [face, right, roof]) {
      canvas.drawPath(path, edges);
    }
    for (final z in [1.7, 3.4]) {
      canvas.drawLine(point(-3.5, front, z), point(3.5, front, z), edges);
      canvas.drawLine(point(3.5, front, z), point(3.5, -3, z), edges);
    }

    final limit = 7 - minimum;
    final line = Paint()
      ..color = minimum > 2.5
          ? const Color(0xffffb675)
          : const Color(0xffb9e9cb)
      ..strokeWidth = 2.5;
    for (var x = -6.0; x < 6; x += .84) {
      canvas.drawLine(
        point(x, limit),
        point(math.min(x + .48, 6), limit),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_PlotDrawing oldDelegate) =>
      oldDelegate.minimum != minimum;
}
