import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/numbers.dart';
import 'package:handrills/state/susja/count/count_exercise_state.dart';
import 'package:handrills/widgets/shared/exercise_actions.dart';
import 'package:handrills/widgets/shared/pinned_actions_layout.dart';
import 'package:handrills/widgets/shared/hd_coach_tip_sheet.dart';
import 'package:handrills/widgets/shared/hd_hero_card.dart';
import 'package:handrills/widgets/shared/hd_universal_text_input_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_coach_tip_sheet.dart';
import 'package:nrs_flutter_lib/widgets/n_universal_text_input.dart';

class CountingExerciseStateArea extends StatefulWidget {
  const CountingExerciseStateArea({
    super.key,
    required this.header,
    required this.state,
    required this.canGoPrevious,
    required this.isLast,
    required this.onPrevious,
    required this.onNext,
    required this.onAnswerChanged,
    required this.onHintUsed,
    this.chart,
  });

  final CountExerciseState state;
  final bool canGoPrevious;
  final bool isLast;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<String> onAnswerChanged;
  final VoidCallback onHintUsed;

  /// The chart button, for the button row; null while typing.
  final Widget? chart;

  /// What comes above the question and scrolls with it.
  final Widget header;

  @override
  State<CountingExerciseStateArea> createState() =>
      _CountingExerciseStateAreaState();
}

class _CountingExerciseStateAreaState extends State<CountingExerciseStateArea> {
  final _inputKey = GlobalKey<NUniversalTextInputState>();

  CountExerciseState get state => widget.state;

  @override
  Widget build(BuildContext context) {
    return PinnedActionsLayout(
      header: widget.header,
      question: Column(
        children: [
          _buildCategory(context),
          const SizedBox(height: 16),
          _buildQuestion(context),
          const SizedBox(height: 14),
          HdUniversalTextInputWrapper(
            key: const ValueKey('counting-answer-entry'),
            attempt: state.attempt,
            inputKey: _inputKey,
            fieldKey: CountExerciseState.answerKey,
            value: state.userInput,
            correctValues: state.correctAnswers,
            onChanged: widget.onAnswerChanged,
            onHintUsed: widget.onHintUsed,
            beckon: true,
          ),
        ],
      ),
      actions: ExerciseActions(
        chart: widget.chart,
        onPrevious: widget.canGoPrevious ? widget.onPrevious : null,
        onHint: state.attempt.completionHandled
            ? null
            : () => _inputKey.currentState?.giveHint(),
        onNext: widget.onNext,
        nextLabel: HD.t(widget.isLast ? 'finish_session' : 'next'),
      ),
    );
  }

  Widget _buildCategory(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final label = HD.t(state.category.key);
    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: colorScheme.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.center,
          child: Icon(
            state.category.icon,
            color: colorScheme.onPrimary,
            size: 26,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                HD.t('category').toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.1,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: () => _showCoachTip(context, label),
          tooltip: HD.t('information'),
          style: IconButton.styleFrom(
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
            fixedSize: const Size(44, 44),
          ),
          icon: const Icon(Icons.info_outline, size: 20),
        ),
      ],
    );
  }

  /// How to count this category, with 1, 2 and 3 and its counter as examples.
  void _showCoachTip(BuildContext context, String label) {
    final category = state.category;
    showHdCoachTipSheet(
      context: context,
      title: label,
      description: HD.t(
        category.isSino ? 'use_sino' : 'use_native',
        inserts: [label.toLowerCase()],
      ),
      examplesTitle: HD.t(category.isSino ? 'sinoNumbers' : 'nativeNumbers'),
      examples: [
        for (final digit in [1, 2, 3])
          NCoachTipExample(
            number: '$digit',
            reading:
                '${category.isSino ? HD.getSinoNumber(digit).written : nativeNumberBank[digit].alternate} ${category.counter}',
          ),
      ],
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return HdHeroCard(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                state.count.toString(),
                style: theme.textTheme.displayLarge?.copyWith(
                  color: colorScheme.inversePrimary,
                  fontSize: 76,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  shadows: [
                    Shadow(
                      color: colorScheme.inversePrimary.withValues(alpha: 0.35),
                      blurRadius: 18,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(
                state.category.counter,
                style: theme.textTheme.headlineLarge?.copyWith(
                  color: colorScheme.onInverseSurface,
                  fontSize: 44,
                  height: 1,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            HD.t('write_count_in_hangul'),
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.onInverseSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
