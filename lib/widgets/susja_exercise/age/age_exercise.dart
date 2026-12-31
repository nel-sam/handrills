import 'dart:async';

import 'package:handrills/lang_data/tested_ability.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/numbers.dart';
import 'package:handrills/state/enums.dart';
import 'package:handrills/state/exercise_nav_notifier.dart';
import 'package:handrills/state/susja/age/age_exercise_state.dart';
import 'package:handrills/state/susja/number_results.dart';
import 'package:handrills/widgets/shared/hd_chart_button.dart';
import 'package:handrills/widgets/shared/hd_coach_bubble.dart';
import 'package:handrills/widgets/shared/hd_coach_tip_sheet.dart';
import 'package:handrills/widgets/shared/hd_exercise_header.dart';
import 'package:handrills/widgets/shared/hd_exercise_reward_sheet.dart';
import 'package:handrills/widgets/shared/hd_hero_card.dart';
import 'package:handrills/widgets/shared/hd_session_progress.dart';
import 'package:handrills/widgets/susja_exercise/age/age_balloons.dart';
import 'package:handrills/widgets/susja_exercise/age/age_exercise_state_area.dart';
import 'package:handrills/widgets/susja_exercise/number_chart/number_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_tap_to_answer.dart';
import 'package:nrs_flutter_lib/widgets/n_answer_attempt.dart';
import 'package:nrs_flutter_lib/widgets/n_reward_answer.dart';
import 'package:nrs_flutter_lib/widgets/n_coach_tip_sheet.dart';
import 'package:provider/provider.dart';

class AgeExercise extends StatelessWidget {
  const AgeExercise({super.key});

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
        create: (_) => ExerciseNavNotifier(exerciseType: ExerciseType.Age),
        child: Scaffold(
          body: SafeArea(
            child: Consumer<ExerciseNavNotifier>(
              builder: (context, nav, child) {
                final AgeExerciseState state = nav.getActive();
                return AgeExerciseStateArea(
                  header: Column(children: [
                    HdExerciseHeader(
                      title: HD.t('age'),
                      current: nav.currentIndex + 1,
                      total: nav.itemCount,
                    ),
                    const SizedBox(height: 12),
                    HdSessionProgress(
                      currentIndex: nav.currentIndex,
                      total: nav.itemCount,
                      segmentKeyPrefix: 'age-progress',
                    ),
                    const SizedBox(height: 18),
                    HdCoachBubble(
                      text: '몇 살이에요?',
                      onInfo: () => _showCoachTip(context),
                    ),
                    const SizedBox(height: 14),
                    _buildHero(context, state.age),
                    const SizedBox(height: 16),
                  ]),
                  key: ValueKey('age-state-${nav.currentIndex}'),
                  chart: chart,
                  state: state,
                  canGoPrevious: nav.currentIndex > 0,
                  isLast: nav.isLast,
                  onPrevious: () {
                    FocusManager.instance.primaryFocus?.unfocus();
                    nav.setPrevious();
                  },
                  onNext: () => _goNext(context, nav, state),
                  onAnswerChanged: (_) =>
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
      title: HD.t('age'),
      description: HD.t('ageDesc'),
      examplesTitle: HD.t('nativeNumbers'),
      examples: [
        for (final number in nativeNumberBank)
          if (number.digit >= 1 && number.digit <= 3)
            NCoachTipExample(
              number: '${number.digit}',
              reading: '${number.alternate} 살',
            ),
      ],
    );
  }

  Widget _buildHero(BuildContext context, int age) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return HdHeroCard(
      key: const ValueKey('age-balloons-hero'),
      child: SizedBox(
        height: 302,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 190,
              child: AgeBalloons(age: age),
            ),
            Text(
              '$age살',
              style: theme.textTheme.displaySmall?.copyWith(
                color: colors.onInverseSurface,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              HD.t('write_age_in_hangul'),
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onInverseSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Once per question: when it's completed, or left with Next.
  void _saveResult(AgeExerciseState state) {
    if (state.attempt.resultRecorded) return;
    state.attempt.resultRecorded = true;
    unawaited(ageResults.add(
      {'${state.age}': state.attempt.result},
      abilities: {'${state.age}': TestedAbility.ageReading.id},
    ));
  }

  void _goNext(
    BuildContext context,
    ExerciseNavNotifier nav,
    AgeExerciseState state,
  ) {
    state.attempt.leaveQuestion([state.answerField]);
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
    AgeExerciseState state,
  ) async {
    if (!state.isCorrect || state.attempt.completionHandled) return;
    state.attempt.completionHandled = true;
    _saveResult(state);
    await Future<void>.value();
    if (!context.mounted || !identical(nav.getActive(), state)) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final shouldContinue = await showHdExerciseRewardSheet(
      context: context,
      message: HD.t(switch (state.attempt.outcome) {
        NAttemptOutcome.hinted => 'age_hint_used_message',
        NAttemptOutcome.corrected => 'age_corrected_message',
        NAttemptOutcome.perfect => 'age_correct_message',
      }),
      actionLabel: HD.t(nav.isLast ? 'finish_session' : 'next'),
      usedHint: state.attempt.usedHint,
      answers: [
        NRewardAnswer(
          label: '${state.age}',
          answer: state.correctAnswers.first,
        ),
      ],
    );
    if (shouldContinue == true && context.mounted) {
      _goNext(context, nav, state);
    }
  }
}
