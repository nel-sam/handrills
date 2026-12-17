import 'package:material_ui/material_ui.dart';

/// What the speaker said, in a bubble whose tail points down at the speaker
/// standing on the left of the scene below.
class QuotingSpeechBubble extends StatelessWidget {
  const QuotingSpeechBubble({
    super.key,
    required this.speakerName,
    required this.quote,
    this.translation,
  });

  final String speakerName;
  final String quote;

  /// Shown under [quote] when the translation toggle is on.
  final String? translation;

  static const _tailWidth = 18.0;
  static const _tailHeight = 10.0;
  static const _borderWidth = 1.5;

  /// Lines the tail up with the speaker's head in the scene.
  static const _tailLeftFraction = 0.2;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final translation = this.translation;
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        children: [
          Container(
            // Room for the tail, which overlaps the border so they join.
            margin: const EdgeInsets.only(bottom: _tailHeight - _borderWidth),
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: colorScheme.outlineVariant,
                width: _borderWidth,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  speakerName,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '“$quote”',
                  key: const ValueKey('quoting-quote'),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colorScheme.onSurface,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (translation != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    translation,
                    key: const ValueKey('quoting-quote-translation'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            left: constraints.maxWidth * _tailLeftFraction,
            bottom: 0,
            child: CustomPaint(
              size: const Size(_tailWidth, _tailHeight),
              painter: _TailPainter(
                fill: colorScheme.surfaceContainerLowest,
                border: colorScheme.outlineVariant,
                borderWidth: _borderWidth,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A downward triangle in the bubble's fill, with the bubble's border on its
/// two slanted sides only, so it covers the bubble's bottom border where they
/// meet.
class _TailPainter extends CustomPainter {
  _TailPainter({
    required this.fill,
    required this.border,
    required this.borderWidth,
  });

  final Color fill;
  final Color border;
  final double borderWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final tip = Offset(size.width * 0.3, size.height);
    final sides = Path()
      ..moveTo(0, 0)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(size.width, 0);
    canvas.drawPath(Path.from(sides)..close(), Paint()..color = fill);
    canvas.drawPath(
      sides,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = borderWidth,
    );
  }

  @override
  bool shouldRepaint(_TailPainter oldDelegate) =>
      fill != oldDelegate.fill ||
      border != oldDelegate.border ||
      borderWidth != oldDelegate.borderWidth;
}
