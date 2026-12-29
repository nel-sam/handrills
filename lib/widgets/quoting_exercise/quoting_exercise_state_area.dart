import 'dart:async';

import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/quoting/quote_tense.dart';
import 'package:handrills/lang_data/quoting/quote_type.dart';
import 'package:handrills/state/guidance_flags.dart';
import 'package:handrills/state/quoting/quoting_exercise_state.dart';
import 'package:handrills/widgets/quoting_exercise/quoting_guide_tip.dart';
import 'package:handrills/widgets/quoting_exercise/quoting_scene_view.dart';
import 'package:handrills/widgets/quoting_exercise/quoting_speech_bubble.dart';
import 'package:handrills/widgets/quoting_exercise/quoting_tag.dart';
import 'package:handrills/widgets/quoting_guide/quoting_guide.dart';
import 'package:handrills/widgets/shared/exercise_actions.dart';
import 'package:handrills/widgets/shared/hd_universal_text_input_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_universal_text_input.dart';

/// One quoting question: what kind of sentence and when, the quote, the
/// scene, and the reported sentence to complete.
class QuotingExerciseStateArea extends StatefulWidget {
  const QuotingExerciseStateArea({
    super.key,
    required this.state,
    required this.showTranslations,
    required this.showGuideTip,
    required this.onGuideTipDone,
    required this.canGoPrevious,
    required this.isLast,
    required this.onPrevious,
    required this.onNext,
    required this.onAnswerChanged,
    required this.onHintUsed,
  });

  final QuotingExerciseState state;
  final bool showTranslations;
  final bool showGuideTip;

  /// Called when the learner opens the guide or starts answering.
  final VoidCallback onGuideTipDone;
  final bool canGoPrevious;
  final bool isLast;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<String> onAnswerChanged;
  final VoidCallback onHintUsed;

  @override
  State<QuotingExerciseStateArea> createState() =>
      _QuotingExerciseStateAreaState();
}

class _QuotingExerciseStateAreaState extends State<QuotingExerciseStateArea> {
  final _inputKey = GlobalKey<NUniversalTextInputState>();

  QuotingExerciseState get state => widget.state;

  @override
  Widget build(BuildContext context) {
    final scene = state.scene;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _buildTags()),
            IconButton(
              key: const ValueKey('quoting-guide-button'),
              onPressed: _openGuide,
              tooltip: HD.t('quoting_guide'),
              icon: const Icon(Icons.info_outline),
              color: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
        if (widget.showGuideTip)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Align(
              alignment: Alignment.centerRight,
              child: QuotingGuideTip(onTap: _openGuide),
            ),
          ),
        const SizedBox(height: 4),
        QuotingSpeechBubble(
          speakerName: scene.speaker.name,
          quote: scene.quote,
          translation: widget.showTranslations ? scene.quoteTranslation : null,
        ),
        const SizedBox(height: 4),
        QuotingSceneView(scene: scene),
        const SizedBox(height: 16),
        _buildFrame(context),
        const SizedBox(height: 12),
        HdUniversalTextInputWrapper(
          key: const ValueKey('quoting-answer-entry'),
          attempt: state.attempt,
          inputKey: _inputKey,
          fieldKey: QuotingExerciseState.answerKey,
          value: state.userInput,
          correctValues: state.correctAnswers,
          onChanged: widget.onAnswerChanged,
          onHintUsed: widget.onHintUsed,
          onFocused: widget.onGuideTipDone,
          // One tip at a time: this one follows the guide's.
          showTip: !widget.showGuideTip,
          scrollPadding: HdUniversalTextInputWrapper.revealActionsBelow,
          beckon: true,
        ),
        const SizedBox(height: 18),
        ExerciseActions(
          onPrevious: widget.canGoPrevious ? widget.onPrevious : null,
          onHint: state.attempt.completionHandled
              ? null
              : () => _inputKey.currentState?.giveHint(),
          onNext: widget.onNext,
          nextLabel: HD.t(widget.isLast ? 'finish_session' : 'next'),
        ),
      ],
    );
  }

  void _openGuide() {
    unawaited(GuidanceFlags.markQuotingGuideOpened());
    widget.onGuideTipDone();
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const QuotingGuide()),
    );
  }

  /// The kind of sentence, and its time when it has one: commands and
  /// proposals are always about now.
  Widget _buildTags() {
    final combo = state.scene.combo;
    final hasTense =
        combo.type == QuoteType.statement || combo.type == QuoteType.question;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        QuotingTag(
          key: const ValueKey('quoting-type-tag'),
          icon: QuotingTag.typeIcon(combo.type),
          label: HD.t(combo.type.labelKey),
          isBold: true,
        ),
        if (hasTense)
          QuotingTag(
            key: const ValueKey('quoting-tense-tag'),
            icon: _tenseIcon(combo.tense),
            label: HD.t(combo.tense.labelKey),
          ),
      ],
    );
  }

  static IconData _tenseIcon(QuoteTense tense) => switch (tense) {
        QuoteTense.past => Icons.history,
        QuoteTense.present => Icons.schedule,
        QuoteTense.future => Icons.update,
      };

  /// "민수가 어제 영화를 ____ 했어요." with the answer in the blank once
  /// it's right.
  Widget _buildFrame(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final scene = state.scene;
    final baseStyle = theme.textTheme.titleMedium?.copyWith(
      color: colorScheme.onSurface,
      fontSize: 19,
      fontWeight: FontWeight.w700,
      height: 1.5,
    );
    final blank = state.attempt.completionHandled ? scene.answer : '______';
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            HD.t('quoting_report_it').toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text.rich(
            key: const ValueKey('quoting-frame'),
            TextSpan(
              style: baseStyle,
              children: [
                TextSpan(text: '${scene.before} '),
                TextSpan(
                  text: blank,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                TextSpan(text: ' ${scene.after}.'),
              ],
            ),
          ),
          if (widget.showTranslations) ...[
            const SizedBox(height: 4),
            Text(
              scene.frameTranslation,
              key: const ValueKey('quoting-frame-translation'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
