import 'package:handrills/hd_helpers.dart';
import 'package:handrills/state/susja/age/age_exercise_state.dart';
import 'package:handrills/widgets/shared/exercise_actions.dart';
import 'package:handrills/widgets/shared/pinned_actions_layout.dart';
import 'package:handrills/widgets/shared/hd_universal_text_input_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_universal_text_input.dart';

class AgeExerciseStateArea extends StatefulWidget {
  final AgeExerciseState state;
  final bool canGoPrevious;
  final bool isLast;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<String> onAnswerChanged;

  const AgeExerciseStateArea({
    super.key,
    required this.header,
    required this.state,
    required this.canGoPrevious,
    required this.isLast,
    required this.onPrevious,
    required this.onNext,
    required this.onAnswerChanged,
    this.chart,
  });

  /// The chart button, for the button row; null while typing.
  final Widget? chart;

  /// What comes above the question and scrolls with it.
  final Widget header;

  @override
  State<AgeExerciseStateArea> createState() => _AgeExerciseStateAreaState();
}

class _AgeExerciseStateAreaState extends State<AgeExerciseStateArea> {
  final _inputKey = GlobalKey<NUniversalTextInputState>();

  @override
  Widget build(BuildContext context) {
    return PinnedActionsLayout(
      header: widget.header,
      question: Column(
        children: [
          HdUniversalTextInputWrapper(
            key: const ValueKey('age-answer-entry'),
            attempt: widget.state.attempt,
            inputKey: _inputKey,
            fieldKey: AgeExerciseState.answerKey,
            value: widget.state.userInput,
            correctValues: widget.state.correctAnswers,
            onChanged: (value) {
              widget.state.updateAge(value);
              widget.onAnswerChanged(value);
              setState(() {});
            },
            onHintUsed: () => setState(() {}),
            onCorrect: () => setState(() {}),
            beckon: true,
          ),
        ],
      ),
      actions: ExerciseActions(
        chart: widget.chart,
        onPrevious: widget.canGoPrevious ? widget.onPrevious : null,
        onHint: widget.state.attempt.completionHandled
            ? null
            : () => _inputKey.currentState?.giveHint(),
        onNext: widget.onNext,
        nextLabel: HD.t(widget.isLast ? 'finish_session' : 'next'),
      ),
    );
  }
}
