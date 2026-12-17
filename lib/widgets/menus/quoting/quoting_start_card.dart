import 'package:handrills/hd_helpers.dart';
import 'package:handrills/widgets/shared/hd_hero_card.dart';
import 'package:material_ui/material_ui.dart';

/// The dark card that starts a quoting session.
class QuotingStartCard extends StatelessWidget {
  const QuotingStartCard({
    super.key,
    required this.sceneCount,
    required this.onStart,
  });

  final int sceneCount;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return HdHeroCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            HD.t('quoting_mixed_scenes').toUpperCase(),
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.inversePrimary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            HD.t('quoting_scene_count', inserts: [sceneCount.toString()]),
            style: theme.textTheme.headlineMedium?.copyWith(
              color: colorScheme.onInverseSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            HD.t('quoting_mixed_scenes_detail'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onInverseSurface,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const ValueKey('quoting-start'),
              onPressed: onStart,
              icon: const Icon(Icons.arrow_forward),
              label: Text(HD.t('start')),
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.secondary,
                foregroundColor: colorScheme.onSecondary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
