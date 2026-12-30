import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/state/quoting/quoting_exercise_state.dart';
import 'package:handrills/widgets/menus/cards/wide_menu_card.dart';
import 'package:handrills/widgets/menus/quoting/quoting_menu.dart';
import 'package:handrills/widgets/quoting_exercise/quoting_exercise.dart';
import 'package:handrills/widgets/quoting_exercise/quoting_exercise_state_area.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_exercise_reward_sheet.dart';

import 'support/answer_input.dart';
import 'support/app.dart';

/// No quoted form starts with this syllable.
const _wrong = '뷁';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a correct answer shows the reward and moves on', (tester) async {
    await _openQuoting(tester);
    final question = _activeQuestion(tester);

    await typeSlowly(
      tester,
      answerInput(),
      question.correctAnswers.first,
      feedbackWhileTyping: AnswerFeedback.onTrack,
    );
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.correct);
    expectRewardSheet(
      tester,
      hinted: false,
      message: HD.t('quoting_correct_message'),
    );
    await continueFromRewardSheet(tester, HD.t('next'));
    _expectPosition(1);
    // The next scene is a different combination.
    expect(_activeQuestion(tester).scene.combo, isNot(question.scene.combo));
  });

  testWidgets('a wrong answer gets no reward', (tester) async {
    await _openQuoting(tester);

    await typeSlowly(tester, answerInput(), '$_wrong$_wrong');
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.incorrect);
    expect(find.byType(NExerciseRewardSheet), findsNothing);
  });

  testWidgets('hints spell out the answer', (tester) async {
    await _openQuoting(tester);
    final question = _activeQuestion(tester);

    for (var i = 0; i < question.correctAnswers.first.length; i++) {
      if (find.byType(NExerciseRewardSheet).evaluate().isNotEmpty) break;
      await tapHint(tester);
    }
    expectRewardSheet(
      tester,
      hinted: true,
      message: HD.t('quoting_hint_used_message'),
    );
  });

  testWidgets('EN shows the translations', (tester) async {
    await _openQuoting(tester);
    final scene = _activeQuestion(tester).scene;
    expect(find.text(scene.quoteTranslation), findsNothing);

    await tapAndSettle(
      tester,
      find.byKey(const ValueKey('quoting-translation-toggle')),
    );
    expect(find.text(scene.quoteTranslation), findsOneWidget);
    expect(find.text(scene.frameTranslation), findsOneWidget);
  });

  testWidgets('finishing the session returns to the menu', (tester) async {
    await _openQuoting(tester);
    for (var i = 0; i < QuotingExercise.itemCount; i++) {
      _expectPosition(i);
      await tapAndSettle(
        tester,
        find.byTooltip(
          HD.t(i == QuotingExercise.itemCount - 1 ? 'finish_session' : 'next'),
        ),
      );
    }
    expect(find.byType(QuotingMenu), findsOneWidget);
    // Skipped questions count as answered.
    expect(find.text(HD.t('counting_just_started')), findsWidgets);
  });
}

Future<void> _openQuoting(WidgetTester tester) async {
  await startApp(tester);
  await tapAndSettle(
    tester,
    find.widgetWithText(WideMenuCard, HD.t('quotingExercise')),
  );
  await tapAndSettle(tester, find.byKey(const ValueKey('quoting-start')));
}

QuotingExerciseState _activeQuestion(WidgetTester tester) => tester
    .widget<QuotingExerciseStateArea>(find.byType(QuotingExerciseStateArea))
    .state;

void _expectPosition(int index) {
  expect(
    find.text('${index + 1} / ${QuotingExercise.itemCount}'),
    findsOneWidget,
  );
}
