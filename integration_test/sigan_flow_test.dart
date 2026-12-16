import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/constants.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/state/exercise_nav_notifier.dart';
import 'package:handrills/state/susja/sigan/sigan_exercise_state.dart';
import 'package:handrills/widgets/menus/cards/square_menu_card.dart';
import 'package:handrills/widgets/menus/cards/wide_menu_card.dart';
import 'package:handrills/widgets/menus/numbers_menu.dart';
import 'package:handrills/widgets/susja_exercise/sigan_exercise/sigan_exercise.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/cute/c_exercise_reward_sheet.dart';
import 'package:nrs_flutter_lib/cute/c_universal_text_input.dart';
import 'package:provider/provider.dart';

import 'support/answer_input.dart';
import 'support/app.dart';

/// No hour, minute or second answer starts with this syllable.
const _wrong = '뷁';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a correct time shows the reward and moves on', (tester) async {
    await _openSigan(tester);
    final question = _activeQuestion(tester);

    for (final (unit, answer) in _answers(question)) {
      expectAnswerFeedback(tester, _input(unit), AnswerFeedback.empty);
      await typeSlowly(
        tester,
        _input(unit),
        answer,
        feedbackWhileTyping: AnswerFeedback.onTrack,
      );
      expectAnswerFeedback(tester, _input(unit), AnswerFeedback.correct);
    }

    expectRewardSheet(
      tester,
      hinted: false,
      message: HD.t('sigan_correct_message'),
    );
    await continueFromRewardSheet(tester, HD.t('next'));
    await _waitForPosition(tester, 1);
  });

  testWidgets('answers without spaces are accepted too', (tester) async {
    await _openSigan(tester);
    final question = _activeQuestion(tester);

    for (final (unit, answer) in _answers(question)) {
      await typeSlowly(tester, _input(unit), answer.replaceAll(' ', ''));
      expectAnswerFeedback(tester, _input(unit), AnswerFeedback.correct);
    }
    expectRewardSheet(
      tester,
      hinted: false,
      message: HD.t('sigan_correct_message'),
    );
  });

  testWidgets('Finish on the last question returns to the Numbers menu',
      (tester) async {
    await _openSigan(tester);

    for (var index = 1; index < SIGAN_EXERCISE_COUNT; index++) {
      await tapAndSettle(tester, find.text(HD.t('next')));
      await _waitForPosition(tester, index);
    }
    await tapAndSettle(tester, find.text(HD.t('finish_session')));
    await pumpUntil(
      tester,
      () => find.byType(SiganExercise).evaluate().isEmpty,
      description: 'Time exercise to close',
    );
    expect(find.byType(NumbersMenu), findsOneWidget);
  });

  testWidgets('a wrong answer gets no reward and is kept when coming back',
      (tester) async {
    await _openSigan(tester);
    final question = _activeQuestion(tester);

    await typeSlowly(tester, _input('시'), '$_wrong$_wrong');
    expectAnswerFeedback(tester, _input('시'), AnswerFeedback.incorrect);
    expect(find.byType(CExerciseRewardSheet), findsNothing);

    await tapAndSettle(tester, find.text(HD.t('next')));
    await _waitForPosition(tester, 1);
    expectAnswerFeedback(tester, _input('시'), AnswerFeedback.empty);

    await tapAndSettle(tester, find.byTooltip(HD.t('previous')));
    await _waitForPosition(tester, 0);
    expect(_activeQuestion(tester), same(question));
    expect(question.userHour, '$_wrong$_wrong');
    expectAnswerFeedback(tester, _input('시'), AnswerFeedback.incorrect);
  });

  testWidgets('leaving a wrong answer behind still counts after fixing it',
      (tester) async {
    await _openSigan(tester);
    final question = _activeQuestion(tester);

    await typeSlowly(tester, _input('시'), _wrong);
    await leaveAnswerInput(tester);
    expect(question.attempt.hadIncorrectAnswer, isTrue);

    for (final (unit, answer) in _answers(question)) {
      await typeSlowly(tester, _input(unit), answer);
    }
    expectRewardSheet(
      tester,
      hinted: false,
      message: HD.t('sigan_corrected_message'),
    );
  });

  testWidgets('a hint stays counted after deleting the text', (tester) async {
    await _openSigan(tester);
    final question = _activeQuestion(tester);

    await tapHint(tester);
    expectAnswerFeedback(tester, _input('시'), AnswerFeedback.hintedOnTrack);

    await deleteText(tester, _input('시'));
    await pumpUntilFound(tester, _inputWithValue('시', ''));
    expect(question.attempt.isHinted('hour'), isTrue);
    expectAnswerFeedback(tester, _input('시'), AnswerFeedback.empty);

    // The hinted hour keeps the hint palette, minutes and seconds stay green.
    for (final (unit, answer) in _answers(question)) {
      final hinted = unit == '시';
      await typeSlowly(
        tester,
        _input(unit),
        answer,
        feedbackWhileTyping:
            hinted ? AnswerFeedback.hintedOnTrack : AnswerFeedback.onTrack,
      );
      expectAnswerFeedback(
        tester,
        _input(unit),
        hinted ? AnswerFeedback.hintedCorrect : AnswerFeedback.correct,
      );
    }

    expectRewardSheet(
      tester,
      hinted: true,
      message: HD.t('sigan_hint_used_message'),
    );
  });

  testWidgets('hints alone can complete the time', (tester) async {
    await _openSigan(tester);
    final question = _activeQuestion(tester);

    for (final (unit, answer) in _answers(question)) {
      for (var i = 0; i < answer.runes.length; i++) {
        if (i > 0) {
          expectAnswerFeedback(
            tester,
            _input(unit),
            AnswerFeedback.hintedOnTrack,
          );
        }
        await tapHint(tester);
      }
      expectAnswerFeedback(tester, _input(unit), AnswerFeedback.hintedCorrect);
    }

    expectRewardSheet(
      tester,
      hinted: true,
      message: HD.t('sigan_hint_used_message'),
    );
  });
}

Future<void> _openSigan(WidgetTester tester) async {
  await startApp(tester);
  await tapAndSettle(
    tester,
    find.widgetWithText(WideMenuCard, HD.t('numbersExercise')),
  );
  await tapAndSettle(
    tester,
    find.widgetWithText(SquareMenuCard, HD.t('time')),
  );
  await pumpUntilFound(tester, find.text('1 / $SIGAN_EXERCISE_COUNT'));
}

SiganExerciseState _activeQuestion(WidgetTester tester) {
  final nav = Provider.of<ExerciseNavNotifier>(
    tester.element(find.byType(CUniversalTextInput).first),
    listen: false,
  );
  return nav.getActive() as SiganExerciseState;
}

/// The spaced answer each field accepts, top to bottom.
List<(String, String)> _answers(SiganExerciseState question) => [
      ('시', question.correctHours.first),
      ('분', question.correctMins.first),
      ('초', question.correctSecs.first),
    ];

Finder _input(String unit) => find.descendant(
      of: find.byKey(ValueKey('sigan-field-$unit')),
      matching: find.byType(CUniversalTextInput),
    );

Finder _inputWithValue(String unit, String value) => find.descendant(
      of: find.byKey(ValueKey('sigan-field-$unit')),
      matching: find.byWidgetPredicate(
        (widget) => widget is CUniversalTextInput && widget.value == value,
      ),
    );

/// Next and Previous rebuild the screen after a debounce, so wait for the
/// position label instead of settling.
Future<void> _waitForPosition(WidgetTester tester, int index) => pumpUntilFound(
      tester,
      find.text('${index + 1} / $SIGAN_EXERCISE_COUNT'),
    );
