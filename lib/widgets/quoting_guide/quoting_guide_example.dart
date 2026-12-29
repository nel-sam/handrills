import 'package:handrills/lang_data/quoting/quoting_scene.dart';
import 'package:material_ui/material_ui.dart';

/// What the speaker of [scene] said, and the same sentence reported, both
/// with their translations.
class QuotingGuideExample extends StatelessWidget {
  const QuotingGuideExample({super.key, required this.scene});

  final QuotingScene scene;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final koreanStyle = theme.textTheme.titleMedium?.copyWith(
      color: colorScheme.onSurface,
      fontSize: 17,
      fontWeight: FontWeight.w700,
    );
    final translationStyle = theme.textTheme.bodyMedium?.copyWith(
      color: colorScheme.onSurfaceVariant,
      fontSize: 14,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${scene.speaker.name}: “${scene.quote}”', style: koreanStyle),
          Text(scene.quoteTranslation, style: translationStyle),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              text: '${scene.before} ',
              children: [
                TextSpan(
                  text: scene.answer,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                TextSpan(text: ' ${scene.after}.'),
              ],
            ),
            style: koreanStyle,
          ),
          Text(scene.frameTranslation, style: translationStyle),
        ],
      ),
    );
  }
}
