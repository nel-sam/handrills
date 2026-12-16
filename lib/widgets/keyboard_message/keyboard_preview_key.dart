import 'package:material_ui/material_ui.dart';

/// One key of [KoreanKeyboardPreview]: a letter or an icon on a key with a
/// darker ledge underneath. A [highlighted] key gets a primary-colored border.
class KeyboardPreviewKey extends StatelessWidget {
  const KeyboardPreviewKey({
    super.key,
    this.label,
    this.icon,
    this.isFunctionKey = false,
    this.highlighted = false,
  }) : assert(label != null || icon != null);

  final String? label;
  final IconData? icon;

  /// Shift, delete, 123, the globe and return: drawn in a darker shade.
  final bool isFunctionKey;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final keyColor = isFunctionKey
        ? colorScheme.surfaceContainerHigh
        : colorScheme.surfaceContainerLowest;
    final ledgeColor = Color.alphaBlend(
      colorScheme.shadow.withValues(alpha: 0.18),
      keyColor,
    );
    final label = this.label;

    return Padding(
      padding: const EdgeInsets.all(2.5),
      child: Container(
        decoration: BoxDecoration(
          color: keyColor,
          borderRadius: BorderRadius.circular(7),
          border: highlighted
              ? Border.all(color: colorScheme.primary, width: 2)
              : Border(bottom: BorderSide(color: ledgeColor, width: 2)),
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(2),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: label != null
              ? Text(
                  label,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    height: 1,
                  ),
                )
              : Icon(
                  icon,
                  size: 17,
                  color: highlighted
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
        ),
      ),
    );
  }
}
