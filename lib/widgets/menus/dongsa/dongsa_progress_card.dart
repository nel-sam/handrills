import 'package:handrills/hd_helpers.dart';
import 'package:material_ui/material_ui.dart';

/// Mastered, learning and new verb counts as one split bar.
class DongsaProgressCard extends StatelessWidget {
  const DongsaProgressCard({
    super.key,
    required this.mastered,
    required this.learning,
    required this.newCount,
  });

  final int mastered;
  final int learning;
  final int newCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final total = mastered + learning + newCount;
    final parts = [
      (mastered, 'dongsa_mastered', colorScheme.primary),
      (learning, 'dongsa_learning', colorScheme.secondary),
      (newCount, 'dongsa_new', colorScheme.outlineVariant),
    ];

    return Material(
      color: colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  HD.t('dongsa_your_verbs'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '$total ${HD.t('dongsa_verb_count')}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Row(
                children: [
                  for (final (count, _, color) in parts)
                    if (count > 0)
                      Expanded(
                        flex: count,
                        child: Container(height: 10, color: color),
                      ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                for (final (count, labelKey, color) in parts)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.square_rounded, size: 9, color: color),
                      const SizedBox(width: 5),
                      Text(
                        '$count ${HD.t(labelKey)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
