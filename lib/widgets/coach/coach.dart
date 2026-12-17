import 'package:flutter/services.dart' show rootBundle;
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/coach/coach_question.dart';
import 'package:handrills/services/coach_result.dart';
import 'package:handrills/services/lang_coach_service.dart';
import 'package:handrills/widgets/coach/coach_error.dart';
import 'package:handrills/widgets/coach/coach_intro.dart';
import 'package:handrills/widgets/coach/coach_question_page.dart';
import 'package:handrills/widgets/coach/coach_results_page.dart';
import 'package:handrills/widgets/shared/hd_page_header.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_spinner.dart';

enum _CoachPage { intro, question, results }

/// A short level check: a few multiple-choice questions, then the coach's
/// written feedback from the API.
class Coach extends StatefulWidget {
  const Coach({super.key, this.questionJsonStr, this.service});

  /// The question bank; the bundled one when not given.
  final String? questionJsonStr;

  /// Created, and disposed, by the Coach when not given.
  final LangCoachService? service;

  static const questionAsset = 'lib/lang_data/coach/question-data.json';

  @override
  State<Coach> createState() => _CoachState();
}

class _CoachState extends State<Coach> {
  late final LangCoachService _service = widget.service ?? LangCoachService();

  List<CoachQuestion>? _questions;
  Object? _loadError;

  _CoachPage _page = _CoachPage.intro;
  int _index = 0;

  /// Index into question.choices for each question; null = not answered yet.
  List<int?> _selected = [];
  List<CoachAnswer> _answers = [];
  Future<CoachFeedback>? _feedbackFuture;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  @override
  void dispose() {
    if (widget.service == null) _service.dispose();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    setState(() {
      _questions = null;
      _loadError = null;
    });
    try {
      final json = widget.questionJsonStr ??
          await rootBundle.loadString(Coach.questionAsset);
      final bank = parseCoachQuestions(json)..shuffle();
      final questionCount = 7 + (DateTime.now().millisecondsSinceEpoch % 5);
      if (!mounted) return;
      setState(() {
        _questions = [
          for (final question in bank.take(questionCount))
            question.withUnknownChoice(),
        ];
        _selected = List<int?>.filled(_questions!.length, null);
      });
    } on Exception catch (error) {
      if (mounted) setState(() => _loadError = error);
    }
  }

  void _start() {
    setState(() {
      _page = _CoachPage.question;
      _index = 0;
    });
  }

  void _select(int choice) {
    setState(() => _selected[_index] = choice);
  }

  void _previous() {
    setState(() {
      if (_index == 0) {
        _page = _CoachPage.intro;
      } else {
        _index--;
      }
    });
  }

  void _next() {
    final questions = _questions;
    if (questions == null) return;
    if (_selected[_index] == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(HD.t('coach_select_answer'))));
      return;
    }

    setState(() {
      if (_index < questions.length - 1) {
        _index++;
      } else {
        _page = _CoachPage.results;
        _submitResults();
      }
    });
  }

  void _submitResults() {
    final questions = _questions;
    if (questions == null) return;
    _answers = [
      for (var i = 0; i < questions.length; i++)
        if (_selected[i] case final choice?)
          CoachAnswer.fromChoice(questions[i], choice),
    ];

    // The locale Flutter resolved against supportedLocales ('en' or 'es'),
    // i.e. the language the user is reading the app in right now.
    final nativeLanguage =
        Localizations.localeOf(context).languageCode.toUpperCase();

    final feedback =
        _service.postResults(_answers, nativeLanguage: nativeLanguage);
    // A fast failure can land before the results page listens; the page
    // still gets the error and shows it.
    feedback.ignore();
    _feedbackFuture = feedback;
  }

  Widget _buildContent() {
    if (_loadError != null) {
      return CoachError(
        message: HD.t('coach_load_error'),
        error: _loadError,
        onRetry: _loadQuestions,
      );
    }
    final questions = _questions;
    if (questions == null) {
      return const Center(child: NSpinner());
    }

    switch (_page) {
      case _CoachPage.intro:
        return CoachIntro(onNext: _start);
      case _CoachPage.question:
        return CoachQuestionPage(
          question: questions[_index],
          selectedChoice: _selected[_index],
          currentIndex: _index,
          total: questions.length,
          onSelect: _select,
          onPrevious: _previous,
          onNext: _next,
          nextEnabled: _selected[_index] != null,
        );
      case _CoachPage.results:
        return CoachResultsPage(
          answers: _answers,
          feedbackFuture: _feedbackFuture!,
          onRetry: () => setState(_submitResults),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
              child: HdPageHeader(title: HD.t('coach')),
            ),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }
}
