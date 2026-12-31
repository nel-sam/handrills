import 'dart:async';

import 'package:nrs_flutter_lib/study/study_progress.dart';
import 'package:handrills/lang_data/tested_ability.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/numbers.dart';
import 'package:handrills/state/enums.dart';
import 'package:handrills/state/exercise_nav_notifier.dart';
import 'package:handrills/state/susja/number_results.dart';
import 'package:handrills/state/susja/sigan/sigan_exercise_state.dart';
import 'package:handrills/widgets/shared/hd_chart_button.dart';
import 'package:handrills/widgets/shared/hd_coach_bubble.dart';
import 'package:handrills/widgets/shared/hd_coach_tip_sheet.dart';
import 'package:handrills/widgets/shared/hd_exercise_header.dart';
import 'package:handrills/widgets/shared/hd_exercise_reward_sheet.dart';
import 'package:handrills/widgets/shared/hd_session_progress.dart';
import 'package:handrills/widgets/susja_exercise/number_chart/number_chart.dart';
import 'package:handrills/widgets/susja_exercise/sigan_exercise/clock.dart';
import 'package:handrills/widgets/susja_exercise/sigan_exercise/sigan_exercise_state_area.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_tap_to_answer.dart';
import 'package:nrs_flutter_lib/widgets/n_answer_attempt.dart';
import 'package:nrs_flutter_lib/widgets/n_reward_answer.dart';
import 'package:nrs_flutter_lib/widgets/n_coach_tip_sheet.dart';
import 'package:provider/provider.dart';

class SiganExercise extends StatelessWidget {
  const SiganExercise({super.key});

  @override
  Widget build(BuildContext context) {
    // The chart gives Hint and Next room while the keyboard is open. This
    // context is above the Scaffold, so its MediaQuery includes the keyboard.
    final chart = MediaQuery.viewInsetsOf(context).bottom > 0
        ? null
        : HdChartButton(
            tooltip: HD.t('numberChart'),
            chart: (_) => const NumberChart(),
          );
    return // A tap closes the keyboard, or opens the answer while it's closed.
        NTapToAnswer(
      child: ChangeNotifierProvider<ExerciseNavNotifier>(
        create: (_) => ExerciseNavNotifier(exerciseType: ExerciseType.Sigan),
        child: Scaffold(
          body: SafeArea(
            child: Consumer<ExerciseNavNotifier>(
              builder: (context, nav, child) {
                final SiganExerciseState state = nav.getActive();
                return SiganExerciseStateArea(
                  header: Column(children: [
                    HdExerciseHeader(
                      title: HD.t('time'),
                      current: nav.currentIndex + 1,
                      total: nav.itemCount,
                    ),
                    const SizedBox(height: 12),
                    HdSessionProgress(
                      currentIndex: nav.currentIndex,
                      total: nav.itemCount,
                      segmentKeyPrefix: 'sigan-progress',
                    ),
                    const SizedBox(height: 18),
                    HdCoachBubble(
                      text: HD.t('typeTheTime'),
                      onInfo: () => _showCoachTip(context),
                    ),
                    const SizedBox(height: 14),
                    Clock(time: '${state.hour}:${state.min}:${state.sec}'),
                    const SizedBox(height: 16),
                  ]),
                  key: ValueKey('sigan-state-${nav.currentIndex}'),
                  chart: chart,
                  state: state,
                  canGoPrevious: nav.currentIndex > 0,
                  isLast: nav.isLast,
                  onPrevious: () {
                    FocusManager.instance.primaryFocus?.unfocus();
                    nav.setPrevious();
                  },
                  onNext: () => _goNext(context, nav, state),
                  onStateChanged: () =>
                      unawaited(_checkCompletion(context, nav, state)),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _showCoachTip(BuildContext context) {
    showHdCoachTipSheet(
      context: context,
      title: HD.t('typeTheTime'),
      description: HD.t('timeDesc'),
      examplesTitle: HD.t('nativeNumbers'),
      examples: [
        for (final number in nativeNumberBank)
          if (number.digit >= 1 && number.digit <= 3)
            NCoachTipExample(
              number: '${number.digit}',
              reading: '${number.alternate} 시',
            ),
      ],
    );
  }

  /// Once per question: when it's completed, or left with Next.
  void _saveResult(SiganExerciseState state) {
    final attempt = state.attempt;
    if (attempt.resultRecorded) return;
    attempt.resultRecorded = true;
    final results = <String, StudyResult>{};
    final abilities = <String, String>{};
    for (final (field, number, ability) in [
      (state.hourField, state.hour, TestedAbility.timeHour),
      (state.minuteField, state.min, TestedAbility.timeMinute),
      (state.secondField, state.sec, TestedAbility.timeSecond),
    ]) {
      final item = '${field.key}:${int.parse(number)}';
      results[item] = attempt.resultOf(field.key);
      abilities[item] = ability.id;
    }
    unawaited(timeResults.add(results, abilities: abilities));
  }

  /// Only Next counts as leaving a question; Previous is free.
  void _goNext(
    BuildContext context,
    ExerciseNavNotifier nav,
    SiganExerciseState state,
  ) {
    state.attempt.leaveQuestion(state.answerFields);
    _saveResult(state);
    FocusManager.instance.primaryFocus?.unfocus();
    if (nav.isLast) {
      Navigator.of(context).maybePop();
    } else {
      nav.setNext();
    }
  }

  Future<void> _checkCompletion(
    BuildContext context,
    ExerciseNavNotifier nav,
    SiganExerciseState state,
  ) async {
    final attempt = state.attempt;
    if (!state.isAnswerComplete || attempt.completionHandled) return;
    attempt.completionHandled = true;
    _saveResult(state);

    await Future<void>.value();
    if (!context.mounted || !identical(nav.getActive(), state)) return;
    FocusManager.instance.primaryFocus?.unfocus();

    final shouldContinue = await showHdExerciseRewardSheet(
      context: context,
      message: HD.t(switch (attempt.outcome) {
        NAttemptOutcome.hinted => 'sigan_hint_used_message',
        NAttemptOutcome.corrected => 'sigan_corrected_message',
        NAttemptOutcome.perfect => 'sigan_correct_message',
      }),
      actionLabel: HD.t(nav.isLast ? 'finish_session' : 'next'),
      usedHint: attempt.usedHint,
      answers: [
        NRewardAnswer(label: HD.t('hour'), answer: state.correctHours.first),
        NRewardAnswer(label: HD.t('minute'), answer: state.correctMins.first),
        NRewardAnswer(label: HD.t('second'), answer: state.correctSecs.first),
      ],
    );
    if (shouldContinue == true && context.mounted) {
      _goNext(context, nav, state);
    }
  }
}
