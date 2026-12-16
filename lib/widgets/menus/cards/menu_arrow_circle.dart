import 'package:material_ui/material_ui.dart';

/// The round "go" arrow on the right of the hero and wide menu cards.
class MenuArrowCircle extends StatelessWidget {
  const MenuArrowCircle({
    super.key,
    required this.size,
    required this.backgroundColor,
    required this.iconColor,
    this.borderColor,
  });

  final double size;
  final Color backgroundColor;
  final Color iconColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final border = borderColor;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        border: border == null ? null : Border.all(color: border),
      ),
      child: Icon(Icons.arrow_forward, color: iconColor, size: size * 0.45),
    );
  }
}
