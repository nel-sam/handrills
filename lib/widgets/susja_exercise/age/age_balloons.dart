import 'package:material_ui/material_ui.dart';

/// Three balloons drifting on the hero card, the middle one showing [age].
class AgeBalloons extends StatefulWidget {
  const AgeBalloons({super.key, required this.age});

  final int age;

  @override
  State<AgeBalloons> createState() => _AgeBalloonsState();
}

class _AgeBalloonsState extends State<AgeBalloons>
    with TickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final drift = (_controller.value - 0.5) * 8;
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              left: 42 - drift,
              bottom: 46,
              child: _Balloon(
                color: colors.onInverseSurface,
                size: 68,
              ),
            ),
            Positioned(
              top: 18 + drift,
              child: _Balloon(
                color: colors.primary,
                size: 118,
                ageColor: colors.onPrimary,
                age: widget.age,
              ),
            ),
            Positioned(
              right: 42 + drift,
              bottom: 46,
              child: _Balloon(
                color: colors.inversePrimary,
                size: 68,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Balloon extends StatelessWidget {
  const _Balloon({
    required this.color,
    required this.size,
    this.ageColor,
    this.age,
  });

  final Color color;
  final double size;

  /// Shows [age] on the balloon in [ageColor] when both are given.
  final Color? ageColor;
  final int? age;

  /// The body is a little taller than wide, plus the knot underneath.
  static const _heightRatio = 1.22;
  static const _knotSize = 5.0;

  @override
  Widget build(BuildContext context) {
    final bodyHeight = size * _heightRatio;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size(size, bodyHeight + _knotSize),
          painter: _BalloonPainter(
            color: color,
            highlight: Theme.of(context).colorScheme.onPrimary,
            knotSize: _knotSize,
          ),
          child: SizedBox(
            width: size,
            // The age sits in the round upper part, above the taper.
            height: bodyHeight * 0.92,
            child: age != null && ageColor != null
                ? Center(
                    child: Text(
                      '$age',
                      style:
                          Theme.of(context).textTheme.displayMedium?.copyWith(
                                color: ageColor,
                                fontWeight: FontWeight.w900,
                              ),
                    ),
                  )
                : null,
          ),
        ),
        CustomPaint(
          size: const Size(2, 54),
          // The string matches the balloon so it shows on the dark card.
          painter: _BalloonStringPainter(color),
        ),
      ],
    );
  }
}

/// A balloon: a body wider at the top that tapers to a knot, a soft glow,
/// and a spot of [highlight] near the top left like light on the rubber.
class _BalloonPainter extends CustomPainter {
  const _BalloonPainter({
    required this.color,
    required this.highlight,
    required this.knotSize,
  });

  final Color color;
  final Color highlight;
  final double knotSize;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height - knotSize;

    final body = Path()
      ..moveTo(w / 2, 0)
      ..cubicTo(w * 0.78, 0, w, h * 0.18, w, h * 0.42)
      ..cubicTo(w, h * 0.68, w * 0.7, h * 0.9, w / 2, h)
      ..cubicTo(w * 0.3, h * 0.9, 0, h * 0.68, 0, h * 0.42)
      ..cubicTo(0, h * 0.18, w * 0.22, 0, w / 2, 0)
      ..close();

    final knot = Path()
      ..moveTo(w / 2, h - 1)
      ..lineTo(w / 2 + knotSize, h + knotSize)
      ..lineTo(w / 2 - knotSize, h + knotSize)
      ..close();

    canvas.drawPath(
      body,
      Paint()
        ..color = color.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    final fill = Paint()..color = color;
    canvas.drawPath(body, fill);
    canvas.drawPath(knot, fill);

    // Tilted oval reflection on the upper left of the body.
    canvas.save();
    canvas.translate(w * 0.3, h * 0.24);
    canvas.rotate(-0.5);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: w * 0.13, height: h * 0.22),
      Paint()..color = highlight.withValues(alpha: 0.35),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BalloonPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.highlight != highlight ||
      oldDelegate.knotSize != knotSize;
}

class _BalloonStringPainter extends CustomPainter {
  const _BalloonStringPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..cubicTo(0, size.height * 0.35, size.width, size.height * 0.65,
          size.width / 2, size.height);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BalloonStringPainter oldDelegate) =>
      oldDelegate.color != color;
}
