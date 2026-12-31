import 'dart:async';

import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/quoting/quoting_forms.dart';
import 'package:handrills/lang_data/quoting/quoting_scenes.dart';
import 'package:handrills/state/guidance_flags.dart';
import 'package:handrills/state/quoting/quoting_exercise_state.dart';
import 'package:handrills/state/quoting/quoting_scene_picker.dart';
import 'package:handrills/state/quoting/quoting_session.dart';
import 'package:handrills/state/quoting/quoting_study_store.dart';
import 'package:handrills/widgets/quoting_exercise/quoting_exercise_state_area.dart';
import 'package:handrills/widgets/quoting_guide/quoting_guide.dart';
import 'package:handrills/widgets/shared/exercise_header_toggle.dart';
import 'package:handrills/widgets/shared/hd_chart_button.dart';
import 'package:handrills/widgets/shared/hd_exercise_header.dart';
import 'package:handrills/widgets/shared/hd_exercise_reward_sheet.dart';
import 'package:handrills/widgets/shared/hd_session_progress.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/study/study_progress.dart';
import 'package:nrs_flutter_lib/widgets/n_tap_to_answer.dart';
import 'package:nrs_flutter_lib/widgets/n_answer_attempt.dart';
import 'package:nrs_flutter_lib/widgets/n_reward_answer.dart';

/// A quoting session: each question is a scene where someone says something,
/// and the learner reports it with -다고, -냐고, -라고 or -자고.
class QuotingExercise extends StatefulWidget {
  const QuotingExercise({super.key, required this.store, this.picker});

  /// Receives each question's result for its combination's % correct.
  final QuotingStudyStore store;

  /// Picks from every scene, weighted by [store], when not given.
  final QuotingScenePicker? picker;

  static const itemCount = 10;

  @override
  State<QuotingExercise> createState() => _QuotingExerciseState();
}

class _QuotingExerciseState extends State<QuotingExercise> {
  late final QuotingSession _session = QuotingSession(
    itemCount: QuotingExercise.itemCount,
    picker: widget.picker ??
        QuotingScenePicker(
          scenes: quotingScenes,
          percentCorrect: widget.store.percentCorrect,
        ),
  );

  /// Until the guide has been opened once, each session starts with the tip
  /// about it. It goes away when the learner starts answering or moves on.
  bool _showGuideTip = !GuidanceFlags.quotingGuideOpened;

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The guide gives Hint and Next room while the keyboard is open. This
    // context is above the Scaffold, so its MediaQuery includes the keyboard.
    final chart = MediaQuery.viewInsetsOf(context).bottom > 0
        ? null
        : HdChartButton(
            tooltip: HD.t('quoting_guide'),
            chart: (_) => const QuotingGuide(),
            onOpened: _onGuideOpened,
          );
    return // A tap closes the keyboard, or opens the answer while it's closed.
        NTapToAnswer(
      child: Scaffold(
        body: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([_session, widget.store]),
            builder: (context, child) => QuotingExerciseStateArea(
              header: Column(children: [
                HdExerciseHeader(
                  title: HD.t('quotingExercise'),
                  current: _session.currentIndex + 1,
                  total: _session.itemCount,
                  trailing: [
                    ExerciseHeaderToggle(
                      key: const ValueKey('quoting-translation-toggle'),
                      label: 'EN',
                      tooltip: HD.t('translation'),
                      isSelected: widget.store.showTranslations,
                      onPressed: _toggleTranslations,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                HdSessionProgress(
                  currentIndex: _session.currentIndex,
                  total: _session.itemCount,
                  segmentKeyPrefix: 'quoting-progress',
                ),
                const SizedBox(height: 18),
              ]),
              key: ValueKey('quoting-state-${_session.currentIndex}'),
              chart: chart,
              state: _session.activeState,
              showTranslations: widget.store.showTranslations,
              showGuideTip: _showGuideTip,
              onGuideTipTap: _openGuide,
              onAnswerFocused: _hideGuideTip,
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

  Future<void> _toggleTranslations() async {
    try {
      await widget.store.setShowTranslations(!widget.store.showTranslations);
    } on Exception {
      _showSaveError();
    }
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
        NAttemptOutcome.hinted => 'quoting_hint_used_message',
        NAttemptOutcome.corrected => 'quoting_corrected_message',
        NAttemptOutcome.perfect => 'quoting_correct_message',
      }),
      actionLabel: HD.t(_session.isLast ? 'finish_session' : 'next'),
      usedHint: state.attempt.usedHint,
      answers: [
        NRewardAnswer(
          answer: '${state.scene.before} ${state.scene.answer} '
              '${state.scene.after}.',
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

  void _onGuideOpened() {
    unawaited(GuidanceFlags.markQuotingGuideOpened());
    _hideGuideTip();
  }

  void _openGuide() {
    _onGuideOpened();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const QuotingGuide()),
    );
  }

  void _hideGuideTip() {
    if (_showGuideTip) setState(() => _showGuideTip = false);
  }

  void _changeQuestion(VoidCallback changeQuestion) {
    _hideGuideTip();
    FocusManager.instance.primaryFocus?.unfocus();
    changeQuestion();
  }

  /// Moving on with Next without finishing a question counts as incorrect.
  void _recordIfUnfinished(QuotingExerciseState state) {
    if (state.attempt.completionHandled) return;
    _recordResult(
      state,
      state.attempt.usedHint ? StudyResult.hinted : StudyResult.corrected,
    );
  }

  /// Each question counts once toward its combination's % correct.
  void _recordResult(QuotingExerciseState state, StudyResult result) {
    if (state.resultRecorded) return;
    state.resultRecorded = true;
    unawaited(_saveResult(state.scene.combo, result));
  }

  Future<void> _saveResult(QuoteCombo combo, StudyResult result) async {
    try {
      await widget.store.recordResult(combo, result);
    } on Exception {
      _showSaveError();
    }
  }

  void _showSaveError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(HD.t('quoting_progress_error'))),
    );
  }
}
