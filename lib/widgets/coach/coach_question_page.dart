import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/coach/coach_question.dart';
import 'package:handrills/widgets/shared/exercise_actions.dart';
import 'package:handrills/widgets/shared/hd_session_progress.dart';
import 'package:material_ui/material_ui.dart';

class CoachQuestionPage extends StatelessWidget {
  const CoachQuestionPage({
    super.key,
    required this.question,
    required this.selectedChoice,
    required this.currentIndex,
    required this.total,
    required this.onSelect,
    required this.onPrevious,
    required this.onNext,
    this.nextEnabled = true,
  });

  final CoachQuestion question;
  final int? selectedChoice;

  /// 0-based position of [question] among [total].
  final int currentIndex;
  final int total;
  final ValueChanged<int> onSelect;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final bool nextEnabled;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 20),
            child: HdSessionProgress(
              currentIndex: currentIndex,
              total: total,
              segmentKeyPrefix: 'coach-progress',
            ),
          ),
          _buildSentence(context),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: question.choices.length,
              itemBuilder: (context, i) => _buildChoice(context, i),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 12),
            child: ExerciseActions(
              showHint: false,
              onPrevious: onPrevious,
              onNext: nextEnabled ? onNext : null,
              nextLabel: HD.t('next'),
            ),
          ),
        ],
      ),
    );
  }

  /// The sentence with the selected choice emphasized in the blank.
  Widget _buildSentence(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final (before, after) = question.parts;
    final choice = selectedChoice;
    final filled = choice == null || question.isUnknownChoice(choice)
        ? questionBlank
        : question.choices[choice];
    return Text.rich(
      key: const ValueKey('coach-sentence'),
      TextSpan(
        style: theme.textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          height: 1.4,
        ),
        children: [
          TextSpan(text: before),
          TextSpan(
            text: filled,
            style: TextStyle(
              color: colorScheme.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
          TextSpan(text: after),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildChoice(BuildContext context, int index) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = selectedChoice == index;
    final borderRadius = BorderRadius.circular(18);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: isSelected
            ? colorScheme.surfaceContainerLow
            : colorScheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(
            color:
                isSelected ? colorScheme.primary : colorScheme.outlineVariant,
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
          leading: Icon(
            isSelected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            color: isSelected ? colorScheme.primary : colorScheme.outline,
          ),
          title: Text(
            question.isUnknownChoice(index)
                ? HD.t('i_dont_know')
                : question.choices[index],
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurface,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          onTap: () => onSelect(index),
        ),
      ),
    );
  }
}
