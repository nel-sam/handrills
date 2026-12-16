import 'package:material_ui/material_ui.dart';

/// Back button over a large page [title], for the menu screens.
class MenuPageHeader extends StatelessWidget {
  const MenuPageHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton(
          constraints: const BoxConstraints.tightFor(width: 48, height: 48),
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).maybePop(),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back),
          color: colorScheme.onSurface,
        ),
        const SizedBox(height: 18),
        Text(
          title,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 34,
            fontWeight: FontWeight.w900,
            height: 1,
            letterSpacing: -1,
          ),
        ),
      ],
    );
  }
}
