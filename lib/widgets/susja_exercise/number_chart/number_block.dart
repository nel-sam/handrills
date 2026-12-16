import 'package:material_ui/material_ui.dart';

/// A square number-chart tile: the digit, the number written in Hangul and,
/// if it has one, its shorter [counterForm] (하나 → 한).
class NumberBlock extends StatelessWidget {
  const NumberBlock({
    super.key,
    required this.digit,
    required this.written,
    this.counterForm = '',
    required this.tileColor,
    required this.digitColor,
    required this.textColor,
  });

  final int digit;
  final String written;
  final String counterForm;
  final Color tileColor;
  final Color digitColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final showCounterForm = counterForm.isNotEmpty && counterForm != written;

    return Padding(
      padding: const EdgeInsets.all(4),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: tileColor,
          boxShadow: [
            BoxShadow(
              // A darker shade of the tile.
              color: Color.alphaBlend(
                colorScheme.shadow.withValues(alpha: 0.35),
                tileColor,
              ),
              offset: const Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        padding: const EdgeInsets.all(6),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  digit.toString(),
                  style: TextStyle(
                    color: digitColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  written,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: textColor, fontSize: 22),
                ),
                if (showCounterForm)
                  Text(
                    counterForm,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
