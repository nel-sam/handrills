import 'package:handrills/hd_helpers.dart';
import 'package:handrills/widgets/susja_exercise/number_chart/number_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_coach_tip_sheet.dart';

/// The coach's avatar: 쌤, casual for 선생님 (teacher).
const hdCoachAvatar = '쌤';

/// Shows [NCoachTipSheet] with the handrills coach, labels and a link to the
/// Number chart. Exercises only supply what the tip says, and the examples to
/// show, if any.
Future<void> showHdCoachTipSheet({
  required BuildContext context,
  required String title,
  required String description,
  String examplesTitle = '',
  List<NCoachTipExample> examples = const [],
}) {
  return showCoachTipSheet(
    context: context,
    coachLabel: HD.t('coach_tip'),
    avatar: hdCoachAvatar,
    title: title,
    description: description,
    examplesTitle: examplesTitle,
    examples: examples,
    linkText: HD.t('seeNumberChart'),
    linkDestination: (_) => const NumberChart(),
    dismissText: HD.t('gotIt'),
  );
}
