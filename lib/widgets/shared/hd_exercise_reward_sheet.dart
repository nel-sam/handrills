import 'package:handrills/hd_helpers.dart';
import 'package:handrills/hd_themes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_exercise_reward_sheet.dart';
import 'package:nrs_flutter_lib/widgets/n_reward_answer.dart';

/// Shows the shared reward sheet with the handrills title and correct-answer
/// colors. [usedHint] switches to the hinted-correct palette. [answers] stay
/// visible on the sheet, which covers the exercise's inputs.
Future<bool?> showHdExerciseRewardSheet({
  required BuildContext context,
  required String message,
  required String actionLabel,
  required bool usedHint,
  List<NRewardAnswer> answers = const [],
}) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  final handrillsColors = theme.extension<HandrillsThemeColors>();

  return showExerciseRewardSheet(
    context: context,
    title: HD.t('nice'),
    message: message,
    actionLabel: actionLabel,
    answers: answers,
    backgroundColor: usedHint
        ? colorScheme.secondaryContainer
        : colorScheme.tertiaryContainer,
    foregroundColor: usedHint
        ? colorScheme.onSecondaryContainer
        : colorScheme.onTertiaryContainer,
    badgeColor: usedHint
        ? handrillsColors?.hintedCorrect ?? colorScheme.secondary
        : colorScheme.tertiary,
    checkColor: usedHint
        ? handrillsColors?.onHintedCorrect ?? colorScheme.onSecondary
        : colorScheme.onTertiary,
  );
}
