import 'dart:async';

import 'package:handrills/hd_helpers.dart';
import 'package:handrills/state/susja/count/count_category.dart';
import 'package:handrills/state/susja/count/count_exercise_session.dart';
import 'package:handrills/state/susja/count/count_exercise_state.dart';
import 'package:handrills/state/susja/count/count_study_store.dart';
import 'package:handrills/widgets/shared/hd_chart_button.dart';
import 'package:handrills/widgets/shared/hd_exercise_header.dart';
import 'package:handrills/widgets/shared/hd_exercise_reward_sheet.dart';
import 'package:handrills/widgets/shared/hd_session_progress.dart';
import 'package:handrills/widgets/susja_exercise/counting.dart/counting_exercise_state_area.dart';
import 'package:handrills/widgets/susja_exercise/number_chart/number_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/study/study_progress.dart';
import 'package:nrs_flutter_lib/widgets/n_tap_to_answer.dart';
import 'package:nrs_flutter_lib/widgets/n_answer_attempt.dart';
import 'package:nrs_flutter_lib/widgets/n_reward_answer.dart';

class CountingExercise extends StatefulWidget {
  const CountingExercise({
    super.key,
    required this.store,
    required this.categories,
  });

  /// Receives each question's result for its category's % correct.
  final CountStudyStore store;

  /// Questions only come from these categories. Must not be empty.
  final Iterable<CountCategory> categories;

  static const itemCount = 12;

  @override
  State<CountingExercise> createState() => _CountingExerciseState();
}

class _CountingExerciseState extends State<CountingExercise> {
  late final CountExerciseSession _session = CountExerciseSession(
    itemCount: CountingExercise.itemCount,
    categories: widget.categories,
  );

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }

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
      child: Scaffold(
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _session,
            builder: (context, child) => CountingExerciseStateArea(
              header: Column(children: [
                HdExerciseHeader(
                  title: HD.t('counting'),
                  current: _session.currentIndex + 1,
                  total: _session.itemCount,
                ),
                const SizedBox(height: 12),
                HdSessionProgress(
                  currentIndex: _session.currentIndex,
                  total: _session.itemCount,
                  segmentKeyPrefix: 'counting-progress',
                ),
                const SizedBox(height: 18),
              ]),
              key: ValueKey('counting-state-${_session.currentIndex}'),
              chart: chart,
              state: _session.activeState,
              canGoPrevious: _session.canGoPrevious,
              isLast: _session.isLast,
              onPrevious: () => _changeQuestion(_session.setPrevious),
              onNext: _goNext,
              onAnswerChanged: _onAnswerChanged,
              onHintUsed: () => setState(() {}),
            ),
          ),
        ),
      ),
    );
  }

  void _onAnswerChanged(String value) {
    _session.updateAnswer(value);
    final state = _session.activeState;
    if (state.isCorrect && !state.attempt.completionHandled) {
      unawaited(_showCompletionReward());
    }
  }

  Future<void> _showCompletionReward() async {
    final state = _session.activeState;
    // Marked synchronously so repeated onChanged calls can't open a second
    // sheet, and the sheet opens before the user can navigate away.
    _session.markCompleted();
    _recordResult(state, state.attempt.result);

    // Let the input finish handling the change before the sheet takes focus.
    await Future<void>.value();
    if (!mounted || _session.activeState != state) return;
    FocusManager.instance.primaryFocus?.unfocus();

    final shouldContinue = await showHdExerciseRewardSheet(
      context: context,
      message: HD.t(switch (state.attempt.outcome) {
        NAttemptOutcome.hinted => 'counting_hint_used_message',
        NAttemptOutcome.corrected => 'counting_corrected_message',
        NAttemptOutcome.perfect => 'counting_correct_message',
      }),
      actionLabel: HD.t(_session.isLast ? 'finish_session' : 'next'),
      usedHint: state.attempt.usedHint,
      answers: [
        NRewardAnswer(
          label: '${state.count} ${state.category.counter}',
          answer: state.correctAnswers.first,
        ),
      ],
    );
    if (shouldContinue == true && mounted) _goNext();
  }

  void _goNext() {
    _recordIfUnfinished(_session.activeState);
    if (_session.isLast) {
      FocusManager.instance.primaryFocus?.unfocus();
      Navigator.of(context).maybePop();
      return;
    }
    _changeQuestion(_session.setNext);
  }

  void _changeQuestion(VoidCallback changeQuestion) {
    FocusManager.instance.primaryFocus?.unfocus();
    changeQuestion();
  }

  /// Moving on with Next without finishing a question counts as incorrect.
  void _recordIfUnfinished(CountExerciseState state) {
    if (state.attempt.completionHandled) return;
    _recordResult(
      state,
      state.attempt.usedHint ? StudyResult.hinted : StudyResult.corrected,
    );
  }

  /// Each question counts once toward its category's % correct.
  void _recordResult(CountExerciseState state, StudyResult result) {
    if (state.resultRecorded) return;
    state.resultRecorded = true;
    unawaited(_saveResult(state.category, result));
  }

  Future<void> _saveResult(CountCategory category, StudyResult result) async {
    try {
      await widget.store.recordResult(category, result);
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(HD.t('count_progress_error'))),
        );
      }
    }
  }
}
