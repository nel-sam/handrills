import 'package:handrills/lang_data/quoting/quoting_scene.dart';
import 'package:handrills/widgets/quoting_exercise/quoting_scene_view.dart';
import 'package:handrills/widgets/quoting_exercise/quoting_speech_bubble.dart';
import 'package:handrills/widgets/quoting_guide/quoting_reported_sentence.dart';
import 'package:material_ui/material_ui.dart';

/// The picture of a slide in the quoting presentation: the scene as in the
/// exercise, and the same sentence reported when [showReport] is on.
class QuotingPresentationVisual extends StatelessWidget {
  const QuotingPresentationVisual({
    super.key,
    required this.scene,
    required this.showReport,
  });

  final QuotingScene scene;
  final bool showReport;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuotingSpeechBubble(
          speakerName: scene.speaker.name,
          quote: scene.quote,
          translation: scene.quoteTranslation,
        ),
        const SizedBox(height: 4),
        QuotingSceneView(scene: scene),
        if (showReport) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                QuotingReportedSentence(
                  scene: scene,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  scene.frameTranslation,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
