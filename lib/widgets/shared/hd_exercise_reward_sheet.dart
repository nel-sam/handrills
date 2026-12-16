import 'package:handrills/hd_helpers.dart';
import 'package:handrills/hd_themes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/cute/c_exercise_reward_sheet.dart';

/// Shows the shared reward sheet with the handrills title and correct-answer
/// colors. [usedHint] switches to the hinted-correct palette.
Future<bool?> showHdExerciseRewardSheet({
  required BuildContext context,
  required String message,
  required String actionLabel,
  required bool usedHint,
}) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  final handrillsColors = theme.extension<HandrillsThemeColors>();

  return showExerciseRewardSheet(
    context: context,
    title: HD.t('nice'),
    message: message,
    actionLabel: actionLabel,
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
