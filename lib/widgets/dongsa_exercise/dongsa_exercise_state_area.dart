import 'dart:async';

import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/dongsa_forms.dart';
import 'package:handrills/state/dongsa/dongsa_exercise_state.dart';
import 'package:handrills/state/dongsa/dongsa_study_store.dart';
import 'package:handrills/widgets/dongsa_exercise/dongsa_answer_cell.dart';
import 'package:handrills/widgets/dongsa_exercise/verb_chart.dart';
import 'package:handrills/widgets/shared/exercise_actions.dart';
import 'package:handrills/widgets/shared/exercise_header_toggle.dart';
import 'package:handrills/widgets/shared/hd_exercise_header.dart';
import 'package:handrills/widgets/shared/hd_exercise_reward_sheet.dart';
import 'package:handrills/widgets/shared/hd_hero_card.dart';
import 'package:handrills/widgets/shared/hd_universal_text_input_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_answer_attempt.dart';
import 'package:nrs_flutter_lib/widgets/n_reward_answer.dart';
import 'package:nrs_flutter_lib/widgets/n_mastery_dashes.dart';
import 'package:nrs_flutter_lib/widgets/n_universal_text_input.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DongsaExerciseStateArea extends StatefulWidget {
  const DongsaExerciseStateArea({
    super.key,
    required this.state,
    required this.current,
    required this.total,
    required this.masteryCount,
    required this.isLastVerb,
    required this.onResult,
    required this.onPrevious,
    required this.onNextVerb,
  });

  final DongsaExerciseState state;

  /// 1-based position of this verb in the session.
  final int current;
  final int total;
  final int masteryCount;
  final bool isLastVerb;

  /// Saves the verb's result: once, on completion or on Next.
  final Future<ItemProgress> Function(StudyResult result) onResult;
  final VoidCallback onPrevious;
  final VoidCallback onNextVerb;

  @override
  State<DongsaExerciseStateArea> createState() =>
      _DongsaExerciseStateAreaState();
}

class _DongsaExerciseStateAreaState extends State<DongsaExerciseStateArea> {
  static const _mastery = DongsaStudyStore.masteryThreshold;
  static const _showTranslationsKey = 'showVerbTranslations';

  bool _showTranslations = true;
  bool _autofocusActiveForm = false;
  bool _completionWritePending = false;
  late int _masteryCount;

  // One key per form: sharing one would carry the input's focus and state over
  // to the next form instead of replacing it.
  final Map<String, GlobalKey<NUniversalTextInputState>> _inputKeys = {};

  List<DongsaForm> get _forms => widget.state.forms;

  DongsaForm get _activeForm => _forms.firstWhere(
        (form) => form.key == widget.state.activeFormKey,
        orElse: () => _forms.first,
      );

  GlobalKey<NUniversalTextInputState> _inputKey(String fieldKey) =>
      _inputKeys.putIfAbsent(fieldKey, GlobalKey.new);

  int get _completedFormCount => _forms.where(_isCorrect).length;

  bool get _allFormsCorrect =>
      _forms.isNotEmpty && _completedFormCount == _forms.length;

  @override
  void initState() {
    super.initState();
    _masteryCount = widget.masteryCount.clamp(0, _mastery);
    unawaited(_loadSettings());
  }

  @override
  void didUpdateWidget(DongsaExerciseStateArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _masteryCount = widget.masteryCount.clamp(0, _mastery);
      _autofocusActiveForm = false;
      _completionWritePending = false;
      _inputKeys.clear();
    }
  }

  Future<void> _loadSettings() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _showTranslations = preferences.getBool(_showTranslationsKey) ?? true;
      });
    } on Exception {
      if (mounted) _showSettingsError();
    }
  }

  Future<void> _setShowTranslations(bool value) async {
    setState(() => _showTranslations = value);
    await _saveSetting(_showTranslationsKey, value);
  }

  Future<void> _saveSetting(String key, bool value) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      if (!await preferences.setBool(key, value) && mounted) {
        _showSettingsError();
      }
    } on Exception {
      if (mounted) _showSettingsError();
    }
  }

  void _showSettingsError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(HD.t('dongsa_settings_error'))),
    );
  }

  /// Saves the result of a verb left with Next, unless it has one. This
  /// area is replaced by the next verb's, so errors go to the messenger.
  Future<void> _recordSkipped() async {
    final attempt = widget.state.attempt;
    if (attempt.resultRecorded) return;
    final messenger = ScaffoldMessenger.of(context);
    attempt.resultRecorded = true;
    try {
      await widget.onResult(attempt.result);
    } on Exception {
      attempt.resultRecorded = false;
      messenger.showSnackBar(
        SnackBar(content: Text(HD.t('dongsa_progress_save_error'))),
      );
    }
  }

  void _showSaveError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(HD.t('dongsa_progress_save_error'))),
    );
  }

  bool _isCorrect(DongsaForm form) =>
      universalTextInputStatus(
        value: widget.state.getUserInput(form.key),
        correctValues: widget.state.correctValues(form),
      ) ==
      NUniversalTextInputStatus.correct;

  void _selectForm(DongsaForm form) {
    final isCorrect = _isCorrect(form);
    setState(() {
      if (widget.state.activeFormKey != form.key) _leaveActiveForm();
      widget.state.activeFormKey = form.key;
      _autofocusActiveForm = !isCorrect;
    });
    if (isCorrect) FocusManager.instance.primaryFocus?.unfocus();
    _tryRecordCompletion();
  }

  // The active input is replaced rather than unfocused when switching forms,
  // so leaving it is recorded here instead of relying on focus.
  void _leaveActiveForm() {
    for (final form in _forms) {
      if (form.key == widget.state.activeFormKey) {
        widget.state.attempt.leaveField(widget.state.answerField(form));
        return;
      }
    }
  }

  void _onAnswerChanged(DongsaForm form, String value) {
    if (widget.state.attempt.completionHandled) return;
    final status = universalTextInputStatus(
      value: value,
      correctValues: widget.state.correctValues(form),
    );

    setState(() {
      widget.state.updateUserInput(form.key, value);
      if (status == NUniversalTextInputStatus.correct) {
        final nextForm = _nextUnsolvedForm(form.key);
        if (nextForm != null) {
          widget.state.activeFormKey = nextForm.key;
          // A hint can finish a form with the keyboard closed; keep it closed.
          _autofocusActiveForm =
              _inputKey(form.key).currentState?.hasFocus ?? false;
        } else {
          _autofocusActiveForm = false;
        }
      }
    });
    if (status == NUniversalTextInputStatus.correct && _allFormsCorrect) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
    _tryRecordCompletion();
  }

  DongsaForm? _nextUnsolvedForm(String currentFormKey) {
    if (_forms.length < 2) return null;
    final currentIndex =
        _forms.indexWhere((form) => form.key == currentFormKey);
    if (currentIndex < 0) return null;

    for (var offset = 1; offset < _forms.length; offset++) {
      final form = _forms[(currentIndex + offset) % _forms.length];
      if (!_isCorrect(form)) return form;
    }
    return null;
  }

  void _tryRecordCompletion() {
    if (!_allFormsCorrect ||
        widget.state.attempt.completionHandled ||
        _completionWritePending) {
      return;
    }
    _completionWritePending = true;
    unawaited(_recordCompletion());
  }

  Future<void> _recordCompletion() async {
    final attempt = widget.state.attempt;
    final wasMastered = _masteryCount >= _mastery;
    var count = _masteryCount;
    if (!attempt.resultRecorded) {
      attempt.resultRecorded = true;
      try {
        count = (await widget.onResult(attempt.result)).perfectCount;
      } on Exception {
        attempt.resultRecorded = false;
        _completionWritePending = false;
        if (mounted) _showSaveError();
        return;
      }
    }

    if (!mounted) return;
    setState(() {
      attempt.completionHandled = true;
      _completionWritePending = false;
      _masteryCount = count.clamp(0, _mastery);
      _autofocusActiveForm = false;
    });

    final message = wasMastered && count < _mastery
        ? HD.t(
            'dongsa_mastery_dropped',
            inserts: [count.toString(), _mastery.toString()],
          )
        : switch (attempt.outcome) {
            NAttemptOutcome.hinted => HD.t('hint_used_mastery_unchanged'),
            NAttemptOutcome.corrected => HD.t('dongsa_imperfect_message'),
            NAttemptOutcome.perfect => HD.t(
                count >= _mastery
                    ? 'dongsa_mastered_message'
                    : 'dongsa_complete_message',
                inserts: [
                  _forms.length.toString(),
                  widget.state.dongsa.infinitive,
                ],
              ),
          };
    final shouldContinue = await showHdExerciseRewardSheet(
      context: context,
      message: message,
      actionLabel: HD.t(widget.isLastVerb ? 'finish_session' : 'next_verb'),
      usedHint: attempt.usedHint,
      answers: [
        for (final form in _forms)
          NRewardAnswer(
            label: '${HD.t(form.isPositive ? 'positive' : 'negative')} '
                '${HD.t(form.tenseKey)}',
            answer: form.answer,
          ),
      ],
    );
    if (shouldContinue == true && mounted) widget.onNextVerb();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
          child: _buildHeader(context),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: _buildVerbCard(context),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: _buildActiveQuestion(context),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
            child: _buildFormGrid(context),
          ),
        ),
        _buildActions(),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return HdExerciseHeader(
      title: '${HD.t('verbs')} (반말)',
      current: widget.current,
      total: widget.total,
      trailing: [
        ExerciseHeaderToggle(
          label: 'EN',
          tooltip: HD.t('translation'),
          isSelected: _showTranslations,
          onPressed: () => _setShowTranslations(!_showTranslations),
        ),
      ],
    );
  }

  Widget _buildVerbCard(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final card = HdHeroCard(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 91),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              widget.state.dongsa.infinitive,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: colorScheme.inversePrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (_showTranslations)
              Text(
                widget.state.dongsa.translation,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colorScheme.onInverseSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  HD.t('mastery'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onInverseSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 8),
                NMasteryDashes(
                  completedCount: _masteryCount,
                  total: _mastery,
                  segmentWidth: 18,
                  segmentHeight: 7,
                  spacing: 4,
                  filledColor: colorScheme.inversePrimary,
                  emptyColor:
                      colorScheme.onInverseSurface.withValues(alpha: 0.25),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    return Stack(
      children: [
        card,
        Positioned(
          top: 4,
          right: 4,
          child: IconButton(
            onPressed: _openVerbChart,
            tooltip: HD.t('verbChart'),
            icon: const Icon(Icons.info_outline),
            color: colorScheme.inversePrimary,
          ),
        ),
      ],
    );
  }

  /// Every form of the verb on screen.
  void _openVerbChart() {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => VerbChart(dongsa: widget.state.dongsa),
      ),
    );
  }

  Widget _buildActiveQuestion(BuildContext context) {
    final form = _activeForm;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            '${HD.t(form.isPositive ? 'positive' : 'negative')} '
            '${HD.t(form.tenseKey)}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 6),
        HdUniversalTextInputWrapper(
          key: ValueKey('${widget.state.dongsa.infinitive}:${form.key}'),
          attempt: widget.state.attempt,
          inputKey: _inputKey(form.key),
          fieldKey: form.key,
          value: widget.state.getUserInput(form.key),
          correctValues: widget.state.correctValues(form),
          onChanged: (value) => _onAnswerChanged(form, value),
          autofocus: _autofocusActiveForm,
          beckon: true,
        ),
      ],
    );
  }

  Widget _buildFormGrid(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Row(
          children: [
            SizedBox(
              width: 70,
              child: Text(
                '$_completedFormCount / ${_forms.length}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Expanded(child: _columnHeading(context, HD.t('positive'))),
            const SizedBox(width: 8),
            Expanded(child: _columnHeading(context, HD.t('negative'))),
          ],
        ),
        const SizedBox(height: 6),
        for (final tense in dongsaTenseKeys) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 70,
                child: Text(
                  HD.t(tense),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: _buildFormCell(
                  context,
                  _formFor(tense, isPositive: true),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildFormCell(
                  context,
                  _formFor(tense, isPositive: false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _columnHeading(BuildContext context, String label) {
    return Text(
      label.toUpperCase(),
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.6,
          ),
    );
  }

  DongsaForm? _formFor(String tense, {required bool isPositive}) {
    for (final form in _forms) {
      if (form.tenseKey == tense && form.isPositive == isPositive) return form;
    }
    return null;
  }

  Widget _buildFormCell(BuildContext context, DongsaForm? form) {
    if (form == null) return const SizedBox(height: 44);
    return DongsaAnswerCell(
      key: ValueKey('dongsa-cell-${form.key}'),
      answer: form.answer,
      isSolved: _isCorrect(form),
      isHinted: widget.state.attempt.isHinted(form.key),
      isSelected: widget.state.activeFormKey == form.key,
      reduceMotion: MediaQuery.of(context).disableAnimations,
      onTap: () => _selectForm(form),
    );
  }

  Widget _buildActions() {
    final activeForm = _activeForm;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
      child: ExerciseActions(
        // Going back is free; only Next counts as leaving the verb.
        onPrevious: () {
          FocusManager.instance.primaryFocus?.unfocus();
          _autofocusActiveForm = false;
          widget.onPrevious();
        },
        onHint: widget.state.attempt.completionHandled || _isCorrect(activeForm)
            ? null
            : () => _inputKey(activeForm.key).currentState?.giveHint(),
        onNext: () {
          setState(() {
            widget.state.attempt.leaveQuestion(widget.state.answerFields);
            _autofocusActiveForm = false;
          });
          // Moving on counts as a result; one being saved on completion is
          // enough.
          if (!_completionWritePending) unawaited(_recordSkipped());
          FocusManager.instance.primaryFocus?.unfocus();
          widget.onNextVerb();
        },
        nextLabel: HD.t(widget.isLastVerb ? 'finish_session' : 'next_verb'),
      ),
    );
  }
}
