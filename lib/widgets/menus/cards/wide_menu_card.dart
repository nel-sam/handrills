import 'package:handrills/constants.dart';
import 'package:handrills/widgets/menus/cards/menu_arrow_circle.dart';
import 'package:material_ui/material_ui.dart';

/// A full-width outlined menu row.
class WideMenuCard extends StatelessWidget {
  const WideMenuCard({
    super.key,
    required this.transLabel,
    required this.label,
    required this.onTap,
  });

  /// English name, shown large.
  final String transLabel;

  /// Korean name, under [transLabel].
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = (constraints.maxWidth / 390.0).clamp(0.85, 1.25);
        final radius = (26.0 * scale).clamp(20.0, 30.0);
        final hPad = (18.0 * scale).clamp(14.0, 22.0);
        final vPad = (10.0 * scale).clamp(8.0, 14.0);
        final arrowSize = (42.0 * scale).clamp(36.0, 48.0);
        final titleSize = (MENU_CARD_LABEL_FONT_SIZE * scale).clamp(15.0, 24.0);
        final labelSize = (22.0 * scale).clamp(17.0, 26.0);
        final borderRadius = BorderRadius.circular(radius);

        return Material(
          color: colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius,
            side: BorderSide(color: colorScheme.outlineVariant, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          // A long label shrinks, but the card doesn't.
                          height: MediaQuery.textScalerOf(context)
                              .scale(titleSize * 1.2),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              transLabel,
                              maxLines: 1,
                              style: TextStyle(
                                color: colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.bold,
                                fontSize: titleSize,
                                letterSpacing: MENU_CARD_LETTER_SPACING,
                              ),
                            ),
                          ),
                        ),
                        Text(
                          label,
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w800,
                            fontSize: labelSize,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12 * scale),
                  MenuArrowCircle(
                    size: arrowSize,
                    backgroundColor: colorScheme.primaryContainer,
                    iconColor: colorScheme.onPrimaryContainer,
                    borderColor: colorScheme.outlineVariant,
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
