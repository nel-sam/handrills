import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/constants.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/state/exercise_nav_notifier.dart';
import 'package:handrills/state/susja/age/age_exercise_state.dart';
import 'package:handrills/widgets/menus/cards/square_menu_card.dart';
import 'package:handrills/widgets/menus/cards/wide_menu_card.dart';
import 'package:handrills/widgets/menus/numbers_menu.dart';
import 'package:handrills/widgets/susja_exercise/age/age_exercise.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/cute/c_exercise_reward_sheet.dart';
import 'package:nrs_flutter_lib/cute/c_universal_text_input.dart';
import 'package:provider/provider.dart';

import 'support/answer_input.dart';
import 'support/app.dart';

const _itemCount = AGE_EXERCISE_COUNT;

/// No age answer starts with this syllable.
const _wrong = '뷁';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the hero shows the age to write', (tester) async {
    await _openAge(tester);
    final question = _activeQuestion(tester);

    expect(find.text('1 / $_itemCount'), findsOneWidget);
    final hero = find.byKey(const ValueKey('age-balloons-hero'));
    expect(
      find.descendant(of: hero, matching: find.text('${question.age}살')),
      findsOneWidget,
    );
    expect(question.age, inInclusiveRange(1, 99));
  });

  testWidgets('a correct answer shows the reward and moves on', (tester) async {
    await _openAge(tester);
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
      message: HD.t('age_correct_message'),
    );
    await continueFromRewardSheet(tester, HD.t('next'));
    await _waitForPosition(tester, 1);
    expect(_activeQuestion(tester), isNot(same(question)));
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.empty);
  });

  testWidgets('the answer without a space is accepted too', (tester) async {
    await _openAge(tester);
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
      message: HD.t('age_correct_message'),
    );
  });

  testWidgets('a wrong answer gets no reward and is kept when coming back',
      (tester) async {
    await _openAge(tester);
    final question = _activeQuestion(tester);

    await typeSlowly(tester, answerInput(), '$_wrong$_wrong');
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.incorrect);
    expect(find.byType(CExerciseRewardSheet), findsNothing);

    await tapAndSettle(tester, find.text(HD.t('next')));
    await _waitForPosition(tester, 1);
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.empty);

    await tapAndSettle(tester, find.byTooltip(HD.t('previous')));
    await _waitForPosition(tester, 0);
    expect(_activeQuestion(tester), same(question));
    expect(question.userInput, '$_wrong$_wrong');
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.incorrect);
  });

  testWidgets('leaving a wrong answer behind still counts after fixing it',
      (tester) async {
    await _openAge(tester);
    final question = _activeQuestion(tester);

    await typeSlowly(tester, answerInput(), _wrong);
    await leaveAnswerInput(tester);
    expect(question.attempt.hadIncorrectAnswer, isTrue);

    await typeSlowly(tester, answerInput(), _answer(question));

    expectRewardSheet(
      tester,
      hinted: false,
      message: HD.t('age_corrected_message'),
    );
  });

  testWidgets('a hint stays counted after deleting the text', (tester) async {
    await _openAge(tester);
    final question = _activeQuestion(tester);

    await tapHint(tester);
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.hintedOnTrack);

    await deleteText(tester, answerInput());
    await pumpUntilFound(tester, _inputWithValue(''));
    expect(question.attempt.isHinted(AgeExerciseState.answerKey), isTrue);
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
      message: HD.t('age_hint_used_message'),
    );
  });

  testWidgets('hints alone can complete the age, space included',
      (tester) async {
    await _openAge(tester);
    final question = _activeQuestion(tester);

    final length = _answer(question).runes.length;
    for (var i = 0; i < length; i++) {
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
      message: HD.t('age_hint_used_message'),
    );
  });

  testWidgets('Finish on the last question returns to the Numbers menu',
      (tester) async {
    await _openAge(tester);

    for (var index = 1; index < _itemCount; index++) {
      await tapAndSettle(tester, find.text(HD.t('next')));
      await _waitForPosition(tester, index);
    }
    expect(find.text(HD.t('next')), findsNothing);

    await tapAndSettle(tester, find.text(HD.t('finish_session')));
    await pumpUntil(
      tester,
      () => find.byType(AgeExercise).evaluate().isEmpty,
      description: 'Age exercise to close',
    );
    expect(find.byType(NumbersMenu), findsOneWidget);
  });
}

Future<void> _openAge(WidgetTester tester) async {
  await startApp(tester);
  await tapAndSettle(
    tester,
    find.widgetWithText(WideMenuCard, HD.t('numbersExercise')),
  );
  await tapAndSettle(tester, find.widgetWithText(SquareMenuCard, HD.t('age')));
  await pumpUntilFound(tester, find.text('1 / $_itemCount'));
}

AgeExerciseState _activeQuestion(WidgetTester tester) {
  final nav = Provider.of<ExerciseNavNotifier>(
    tester.element(find.byType(CUniversalTextInput)),
    listen: false,
  );
  return nav.getActive() as AgeExerciseState;
}

/// The spaced answer; hints spell this one out.
String _answer(AgeExerciseState question) => question.correctAnswers.first;

Finder _inputWithValue(String value) => find.byWidgetPredicate(
      (widget) => widget is CUniversalTextInput && widget.value == value,
    );

/// Next and Previous rebuild the screen after a debounce, so wait for the
/// position label instead of settling.
Future<void> _waitForPosition(WidgetTester tester, int index) => pumpUntilFound(
      tester,
      find.text('${index + 1} / $_itemCount'),
    );
