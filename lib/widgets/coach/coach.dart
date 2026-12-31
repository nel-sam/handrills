import 'package:flutter/services.dart' show rootBundle;
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/widgets/shared/exercise_actions.dart';
import 'package:handrills/widgets/shared/hd_page_header.dart';
import 'package:handrills/widgets/shared/hd_session_progress.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/choice/n_choice_question.dart';
import 'package:nrs_flutter_lib/coach/n_coach.dart';
import 'package:nrs_flutter_lib/coach/n_coach_service.dart';

/// A short Korean level check, then the coach's written feedback.
class Coach extends StatelessWidget {
  const Coach({super.key, this.questionJsonStr, this.service});

  /// The question bank; the bundled one when not given.
  final String? questionJsonStr;

  /// The real API when not given.
  final NCoachService? service;

  static const questionAsset = 'lib/lang_data/coach/question-data.json';

  @override
  Widget build(BuildContext context) {
    return NCoach(
      app: 'handrills',
      targetLanguage: 'KR',
      service: service,
      loadQuestions: () async => NChoiceQuestion.parseList(
        questionJsonStr ?? await rootBundle.loadString(questionAsset),
      ),
      t: HD.t,
      header: HdPageHeader(title: HD.t('coach')),
      progressBuilder: (index, total) => HdSessionProgress(
        currentIndex: index,
        total: total,
        segmentKeyPrefix: 'coach-progress',
      ),
      actionsBuilder: ({required onPrevious, required onNext}) =>
          ExerciseActions(
        showHint: false,
        onPrevious: onPrevious,
        onNext: onNext,
        nextLabel: HD.t('next'),
      ),
    );
  }
}
