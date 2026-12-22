import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_hero_card.dart';

/// [NHeroCard] in the handrills colors: a dark card on a primary ledge. In dark
/// mode the ledge is a shadow and a faint outline separates the card from the
/// dark page.
class HdHeroCard extends StatelessWidget {
  const HdHeroCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    return NHeroCard(
      color: colorScheme.inverseSurface,
      ledgeColor: isDark ? colorScheme.shadow : colorScheme.primary,
      borderColor:
          isDark ? colorScheme.onInverseSurface.withValues(alpha: 0.06) : null,
      padding: padding,
      child: child,
    );
  }
}
