import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/state/susja/count/count_exercise_state.dart';
import 'package:handrills/widgets/menus/cards/square_menu_card.dart';
import 'package:handrills/widgets/menus/cards/wide_menu_card.dart';
import 'package:handrills/widgets/menus/counting_categories/counting_categories_menu.dart';
import 'package:handrills/widgets/susja_exercise/counting.dart/counting_exercise.dart';
import 'package:handrills/widgets/susja_exercise/counting.dart/counting_exercise_state_area.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nrs_flutter_lib/widgets/n_exercise_reward_sheet.dart';

import 'support/answer_input.dart';
import 'support/app.dart';

/// No counting answer starts with this syllable.
const _wrong = '뷁';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a correct answer shows the reward and moves on', (tester) async {
    await _openCounting(tester);
    final question = _activeQuestion(tester);

    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.empty);
    await typeSlowly(
      tester,
      answerInput(),
      _answer(question),
      feedbackWhileTyping: AnswerFeedback.onTrack,
    );
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.correct);

    expectRewardSheet(
      tester,
      hinted: false,
      message: HD.t('counting_correct_message'),
    );
    await continueFromRewardSheet(tester, HD.t('next'));
    _expectPosition(1);
  });

  testWidgets('the answer without a space is accepted too', (tester) async {
    await _openCounting(tester);
    final question = _activeQuestion(tester);

    await typeSlowly(
      tester,
      answerInput(),
      _answer(question).replaceAll(' ', ''),
    );
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.correct);
    expectRewardSheet(
      tester,
      hinted: false,
      message: HD.t('counting_correct_message'),
    );
  });

  testWidgets('a wrong answer gets no reward and is kept when coming back',
      (tester) async {
    await _openCounting(tester);
    final question = _activeQuestion(tester);

    await typeSlowly(tester, answerInput(), '$_wrong$_wrong');
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.incorrect);
    expect(find.byType(NExerciseRewardSheet), findsNothing);

    await tapAndSettle(tester, find.text(HD.t('next')));
    _expectPosition(1);
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.empty);

    await tapAndSettle(tester, find.byTooltip(HD.t('previous')));
    _expectPosition(0);
    expect(_activeQuestion(tester), same(question));
    expect(question.userInput, '$_wrong$_wrong');
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.incorrect);
  });

  testWidgets('leaving a wrong answer behind still counts after fixing it',
      (tester) async {
    await _openCounting(tester);
    final question = _activeQuestion(tester);

    await typeSlowly(tester, answerInput(), _wrong);
    await leaveAnswerInput(tester);
    expect(question.attempt.hadIncorrectAnswer, isTrue);

    await typeSlowly(tester, answerInput(), _answer(question));
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.correct);
    expectRewardSheet(
      tester,
      hinted: false,
      message: HD.t('counting_corrected_message'),
    );
  });

  testWidgets('a hint stays counted after deleting the text', (tester) async {
    await _openCounting(tester);
    final question = _activeQuestion(tester);

    await tapHint(tester);
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.hintedOnTrack);

    await deleteText(tester, answerInput());
    expect(question.userInput, isEmpty);
    expect(question.attempt.usedHint, isTrue);
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.empty);

    await typeSlowly(
      tester,
      answerInput(),
      _answer(question),
      feedbackWhileTyping: AnswerFeedback.hintedOnTrack,
    );
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.hintedCorrect);
    expectRewardSheet(
      tester,
      hinted: true,
      message: HD.t('counting_hint_used_message'),
    );
  });

  testWidgets('hints alone can complete the answer', (tester) async {
    await _openCounting(tester);
    final question = _activeQuestion(tester);

    for (var i = 0; i < _answer(question).runes.length; i++) {
      if (i > 0) {
        expectAnswerFeedback(
          tester,
          answerInput(),
          AnswerFeedback.hintedOnTrack,
        );
      }
      await tapHint(tester);
    }
    expect(question.userInput, _answer(question));
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.hintedCorrect);
    expectRewardSheet(
      tester,
      hinted: true,
      message: HD.t('counting_hint_used_message'),
    );
  });

  testWidgets('Finish on the last question returns to the categories',
      (tester) async {
    await _openCounting(tester);

    for (var index = 1; index < CountingExercise.itemCount; index++) {
      await tapAndSettle(tester, find.text(HD.t('next')));
      _expectPosition(index);
    }
    await tapAndSettle(tester, find.text(HD.t('finish_session')));
    await pumpUntil(
      tester,
      () => find.byType(CountingExercise).evaluate().isEmpty,
      description: 'Counting exercise to close',
    );
    expect(find.byType(CountingCategoriesMenu), findsOneWidget);
  });
}

Future<void> _openCounting(WidgetTester tester) async {
  await startApp(tester);
  await tapAndSettle(
    tester,
    find.widgetWithText(SquareMenuCard, HD.t('numbersExercise')),
  );
  await tapAndSettle(
    tester,
    find.widgetWithText(WideMenuCard, HD.t('counting')),
  );
  // The categories screen comes first; all categories are selected.
  await tapAndSettle(tester, find.text(HD.t('start')));
}

CountExerciseState _activeQuestion(WidgetTester tester) => tester
    .widget<CountingExerciseStateArea>(find.byType(CountingExerciseStateArea))
    .state;

/// The spaced answer; hints spell this one out.
String _answer(CountExerciseState question) => question.correctAnswers.first;

void _expectPosition(int index) {
  expect(
    find.text('${index + 1} / ${CountingExercise.itemCount}'),
    findsOneWidget,
  );
}
