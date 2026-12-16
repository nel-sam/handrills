import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/widgets/shared/hd_hero_card.dart';
import 'package:material_ui/material_ui.dart';

/// The verb menu's ready-made session: how many verbs, a preview of them and
/// a Start button.
class DongsaSessionCard extends StatelessWidget {
  const DongsaSessionCard({
    super.key,
    required this.verbs,
    required this.reviewCount,
    required this.onStart,
  });

  final List<Dongsa> verbs;

  /// How many of [verbs] were seen before; the rest are new.
  final int reviewCount;
  final VoidCallback? onStart;

  static const _previewCount = 6;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final overflow = verbs.length - _previewCount;

    return HdHeroCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            HD.t('dongsa_todays_session').toUpperCase(),
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.inversePrimary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${verbs.length} ${HD.t('dongsa_verb_count')}',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: colorScheme.onInverseSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 12,
            children: [
              _count(context, reviewCount, 'dongsa_to_review',
                  colorScheme.inversePrimary),
              _count(context, verbs.length - reviewCount, 'dongsa_new',
                  colorScheme.onInverseSurface),
            ],
          ),
          if (verbs.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final verb in verbs.take(_previewCount))
                  _chip(
                    context,
                    verb.infinitive,
                    background:
                        colorScheme.onInverseSurface.withValues(alpha: 0.12),
                    foreground: colorScheme.onInverseSurface,
                  ),
                if (overflow > 0)
                  _chip(
                    context,
                    '+$overflow',
                    background: colorScheme.secondary,
                    foreground: colorScheme.onSecondary,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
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

  Widget _count(BuildContext context, int count, String labelKey, Color dot) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 9, color: dot),
        const SizedBox(width: 5),
        Text(
          '$count ${HD.t(labelKey)}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onInverseSurface,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }

  Widget _chip(
    BuildContext context,
    String text, {
    required Color background,
    required Color foreground,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: foreground,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
