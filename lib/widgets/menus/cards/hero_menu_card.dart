import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:handrills/constants.dart';
import 'package:handrills/widgets/menus/cards/menu_arrow_circle.dart';
import 'package:material_ui/material_ui.dart';

/// The big picture card at the top of the main menu; [imageAssetPath] is an
/// SVG asset.
class HeroMenuCard extends StatelessWidget {
  const HeroMenuCard({
    super.key,
    required this.transLabel,
    required this.label,
    required this.imageAssetPath,
    required this.onTap,
  });

  /// English name, shown large.
  final String transLabel;

  /// Korean name, under [transLabel].
  final String label;
  final String imageAssetPath;
  final VoidCallback onTap;

  /// Keeps the card from taking over the menu on tablets.
  static const _maxHeight = 340.0;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    // A flat scrim keeps the text readable on any part of the picture. Inverse
    // colors flip with the theme, so the pair contrasts in light and dark.
    final textColor = colorScheme.onInverseSurface;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final scale = (w / 390.0).clamp(0.85, 1.25);
        final pad = (20.0 * scale).clamp(16.0, 24.0);
        final radius = (28.0 * scale).clamp(22.0, 32.0);
        final arrowSize = (48.0 * scale).clamp(40.0, 56.0);
        final titleSize =
            ((MENU_CARD_LABEL_FONT_SIZE + 4) * scale).clamp(18.0, 30.0);
        final labelSize = (24.0 * scale).clamp(18.0, 28.0);
        final borderRadius = BorderRadius.circular(radius);

        return Material(
          color: colorScheme.primary,
          borderRadius: borderRadius,
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: math.min(w * 0.7, _maxHeight),
            child: Stack(
              fit: StackFit.expand,
              children: [
                SvgPicture.asset(
                  imageAssetPath,
                  fit: BoxFit.cover,
                  // Cuts off the clouds, which would end up behind the title.
                  alignment: w * 0.7 > _maxHeight
                      ? Alignment.bottomCenter
                      : Alignment.center,
                ),
                ColoredBox(
                  color: colorScheme.inverseSurface.withValues(alpha: 0.35),
                ),
                // Over the picture, so the tap ripple shows on it.
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: onTap,
                    child: Padding(
                      padding: EdgeInsets.all(pad),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  transLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: titleSize,
                                    color: textColor,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: MENU_CARD_LETTER_SPACING,
                                  ),
                                ),
                                Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: labelSize,
                                    color: textColor,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 12 * scale),
                          MenuArrowCircle(
                            size: arrowSize,
                            backgroundColor: colorScheme.primary,
                            iconColor: colorScheme.onPrimary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
