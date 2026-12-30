import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/quoting/quoting_scene.dart';
import 'package:handrills/lang_data/quoting/quoting_scenes.dart';
import 'package:handrills/widgets/quoting_exercise/quoting_scene_view.dart';
import 'package:handrills/widgets/quoting_guide/quoting_guide_card.dart';
import 'package:handrills/widgets/quoting_guide/quoting_presentation_visual.dart';
import 'package:nrs_flutter_lib/presentation/n_presentation.dart';
import 'package:nrs_flutter_lib/presentation/n_presentation_slide.dart';

/// The essentials of the quoting guide as a presentation, in the exercise's
/// scenes. Read when it's shown, for the texts in the app's language.
NPresentation quotingPresentation() => NPresentation(
      title: HD.t('quoting_guide_basics_title'),
      poster: (_) => QuotingSceneView(scene: _scene('quote_scene_05')),
      slides: [
        _slide('intro', 'quote_scene_05', showReport: false),
        _slide('report', 'quote_scene_05'),
        _slide('present', 'quote_scene_06'),
        _slide('past', 'quote_scene_01'),
        _slide('future', 'quote_scene_10'),
        _slide('question', 'quote_scene_13'),
        _slide('command', 'quote_scene_25'),
        _slide('proposal', 'quote_scene_30'),
        _slide('politeness', 'quote_scene_03'),
        _slide('changes', 'quote_scene_07'),
      ],
    );

/// The slide with the "quoting_slide_[key]" texts.
NPresentationSlide _slide(
  String key,
  String sceneId, {
  bool showReport = true,
}) {
  final scene = _scene(sceneId);
  return NPresentationSlide(
    visual: (_) =>
        QuotingPresentationVisual(scene: scene, showReport: showReport),
    visualText: [
      scene.quote,
      scene.quoteTranslation,
      if (showReport) ...[
        '${scene.before} ${scene.answer} ${scene.after}',
        scene.frameTranslation,
      ],
    ].join(' '),
    title: QuotingGuideCard.withWholeEndings(
      HD.t('quoting_slide_${key}_title'),
    ),
    text: QuotingGuideCard.withWholeEndings(HD.t('quoting_slide_$key')),
  );
}

QuotingScene _scene(String id) =>
    quotingScenes.firstWhere((scene) => scene.id == id);
