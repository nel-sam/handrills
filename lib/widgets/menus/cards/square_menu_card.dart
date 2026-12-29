import 'dart:math' as math;

import 'package:handrills/constants.dart';
import 'package:material_ui/material_ui.dart';

/// A square-ish menu tile with a large faint [watermarkChar] in its corner.
class SquareMenuCard extends StatelessWidget {
  const SquareMenuCard({
    super.key,
    required this.transLabel,
    required this.label,
    required this.onTap,
    this.height,
    this.watermarkChar,
    this.isBoldMode = false,
  });

  /// English name, shown large.
  final String transLabel;

  /// Korean name, under [transLabel].
  final String label;
  final VoidCallback onTap;

  /// Defaults to the card's width, up to 200.
  final double? height;
  final String? watermarkChar;

  /// Primary background instead of the soft secondary one.
  final bool isBoldMode;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final backgroundColor =
        isBoldMode ? colorScheme.primary : colorScheme.secondaryContainer;
    final textColor =
        isBoldMode ? colorScheme.onPrimary : colorScheme.onSecondaryContainer;
    // A faint tint of the text color, so it works on either background.
    final watermarkColor = textColor.withAlpha(isBoldMode ? 45 : 30);

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final scale = (w / 180.0).clamp(0.85, 1.25);
        final pad = (18.0 * scale).clamp(12.0, 22.0);
        final radius = (26.0 * scale).clamp(20.0, 30.0);
        final watermarkSize = (w * 0.55).clamp(52.0, 104.0);
        final titleSize = (MENU_CARD_LABEL_FONT_SIZE * scale).clamp(14.0, 26.0);
        final labelSize = (22.0 * scale).clamp(17.0, 26.0);

        return Material(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: double.infinity,
              height: height ?? math.min(w, 200),
              child: Stack(
                children: [
                  if (watermarkChar != null)
                    Positioned(
                      top: 6 * scale,
                      right: 10 * scale,
                      child: IgnorePointer(
                        child: Text(
                          watermarkChar!,
                          style: TextStyle(
                            fontSize: watermarkSize,
                            fontWeight: FontWeight.w900,
                            height: 1.0,
                            color: watermarkColor,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    left: pad,
                    right: pad,
                    bottom: pad,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            transLabel,
                            maxLines: 1,
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.bold,
                              fontSize: titleSize,
                              letterSpacing: MENU_CARD_LETTER_SPACING,
                            ),
                          ),
                        ),
                        Text(
                          label,
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w800,
                            fontSize: labelSize,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
