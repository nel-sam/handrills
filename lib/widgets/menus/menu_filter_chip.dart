import 'package:material_ui/material_ui.dart';

/// A pill that filters a menu's list: filled primary when [selected].
class MenuFilterChip extends StatelessWidget {
  const MenuFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      showCheckmark: false,
      backgroundColor: colorScheme.surfaceContainerLow,
      selectedColor: colorScheme.primary,
      shape: const StadiumBorder(),
      labelStyle: TextStyle(
        color: selected ? colorScheme.onPrimary : colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide(
        color: selected ? colorScheme.primary : colorScheme.outline,
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}
