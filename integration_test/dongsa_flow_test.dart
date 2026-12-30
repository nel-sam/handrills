import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/state/dongsa/dongsa_study_store.dart';
import 'package:handrills/widgets/dongsa_exercise/verb_chart.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nrs_flutter_lib/widgets/n_exercise_reward_sheet.dart';

import 'support/answer_input.dart';
import 'support/app.dart';
import 'support/verbs.dart';

/// No verb form starts with this syllable.
const _wrong = '뷁';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a perfect run records progress and moves to the next verb',
      (tester) async {
    await _openTodaysSession(tester);
    final verb = activeVerb(tester);
    final forms = verb.forms;
    expect(find.text('0 / ${forms.length}'), findsOneWidget);

    for (final (index, form) in forms.indexed) {
      await typeSlowly(
        tester,
        answerInput(),
        form.answer,
        feedbackWhileTyping: AnswerFeedback.onTrack,
      );
      expectVerbCell(tester, form, solved: true, hinted: false);
      final isLastForm = index == forms.length - 1;
      // Solving a form moves to the next one, which starts empty; the last
      // one stays on screen as solved.
      expectAnswerFeedback(
        tester,
        answerInput(),
        isLastForm ? AnswerFeedback.correct : AnswerFeedback.empty,
      );
    }

    expect(find.text('${forms.length} / ${forms.length}'), findsOneWidget);
    expect(verb.attempt.usedHint, isFalse);
    expect(verb.attempt.hadIncorrectAnswer, isFalse);
    expectRewardSheet(
      tester,
      hinted: false,
      message: HD.t(
        'dongsa_complete_message',
        inserts: [forms.length.toString(), verb.dongsa.infinitive],
      ),
    );
    final store = await DongsaStudyStore.load();
    expect(store.completedPracticeCount(verb.dongsa.infinitive), 1);

    await continueFromRewardSheet(tester, HD.t('next_verb'));
    await pumpUntil(
      tester,
      () => activeVerb(tester).dongsa.infinitive != verb.dongsa.infinitive,
      description: 'the next verb',
    );
    expect(find.text('2 / 10'), findsOneWidget);
  });

  testWidgets('answers without spaces count as perfect', (tester) async {
    await _openTodaysSession(tester);
    final verb = activeVerb(tester);

    await solveActiveVerb(tester, spaced: false);

    for (final form in verb.forms) {
      expectVerbCell(tester, form, solved: true, hinted: false);
    }
    expectRewardSheet(
      tester,
      hinted: false,
      message: HD.t(
        'dongsa_complete_message',
        inserts: [verb.forms.length.toString(), verb.dongsa.infinitive],
      ),
    );
  });

  testWidgets(
      'a wrong answer shows as incorrect while typing and blocks mastery',
      (tester) async {
    await _openTodaysSession(tester);
    final verb = activeVerb(tester);
    final first = verb.forms[0];
    final second = verb.forms[1];

    await typeSlowly(tester, answerInput(), _wrong);
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.incorrect);
    expect(find.byType(NExerciseRewardSheet), findsNothing);

    // Leaving the form with a wrong answer is what costs the mastery.
    await selectForm(tester, second);
    expect(verb.attempt.hadIncorrectAnswer, isTrue);
    expectVerbCell(tester, first, solved: false, hinted: false);
    await selectForm(tester, first);
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.incorrect);

    await solveActiveVerb(tester);

    expectRewardSheet(
      tester,
      hinted: false,
      message: HD.t('dongsa_imperfect_message'),
    );
    final store = await DongsaStudyStore.load();
    expect(store.completedPracticeCount(verb.dongsa.infinitive), 0);
  });

  testWidgets('a hint stays counted after deleting the text', (tester) async {
    await _openTodaysSession(tester);
    final verb = activeVerb(tester);
    final first = verb.forms.first;

    await tapHint(tester);
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.hintedOnTrack);

    await deleteText(tester, answerInput());
    expect(verb.getUserInput(first.key), isEmpty);
    expect(verb.attempt.usedHint, isTrue);
    expectAnswerFeedback(tester, answerInput(), AnswerFeedback.empty);

    // Typing the hinted form again still shows the hint palette.
    await typeSlowly(
      tester,
      answerInput(),
      first.answer,
      feedbackWhileTyping: AnswerFeedback.hintedOnTrack,
    );
    expectVerbCell(tester, first, solved: true, hinted: true);

    for (final form in verb.forms.skip(1)) {
      await typeSlowly(
        tester,
        answerInput(),
        form.answer,
        feedbackWhileTyping: AnswerFeedback.onTrack,
      );
      expectVerbCell(tester, form, solved: true, hinted: false);
    }

    expectRewardSheet(
      tester,
      hinted: true,
      message: HD.t('hint_used_mastery_unchanged'),
    );
    final store = await DongsaStudyStore.load();
    expect(store.completedPracticeCount(verb.dongsa.infinitive), 0);
  });

  testWidgets('hints alone can complete a form, space included',
      (tester) async {
    await _openTodaysSession(tester);
    final verb = activeVerb(tester);
    // The negative future has two spaces: 안 + verb + 거야.
    final form = verb.forms.firstWhere((form) => form.key == 'future_negative');
    await selectForm(tester, form);

    for (var i = 0; i < form.answer.runes.length; i++) {
      await tapHint(tester);
    }

    expect(verb.getUserInput(form.key), form.answer);
    expectVerbCell(tester, form, solved: true, hinted: true);
  });

  testWidgets('tapping a cell picks the form to answer', (tester) async {
    await _openTodaysSession(tester);
    final verb = activeVerb(tester);
    final propositiveNegative =
        verb.forms.firstWhere((form) => form.key == 'propositive_negative');

    await selectForm(tester, propositiveNegative);

    expect(verb.activeFormKey, propositiveNegative.key);
    expect(
      find.text('${HD.t('negative')} ${HD.t('propositive')}'),
      findsOneWidget,
    );
    await typeSlowly(tester, answerInput(), propositiveNegative.answer);
    expectVerbCell(tester, propositiveNegative, solved: true, hinted: false);
    // The next unsolved form wraps around to the first one.
    expect(verb.activeFormKey, verb.forms.first.key);
  });

  testWidgets('Previous keeps the answers of the verb left behind',
      (tester) async {
    await _openTodaysSession(tester);
    final verb = activeVerb(tester);
    final first = verb.forms.first;
    await typeSlowly(tester, answerInput(), first.answer);

    await tapAndSettle(tester, find.text(HD.t('next_verb')));
    await pumpUntilFound(tester, find.text('2 / 10'));
    await tapAndSettle(tester, find.byTooltip(HD.t('previous')));
    await pumpUntilFound(tester, find.text('1 / 10'));

    expect(activeVerb(tester), same(verb));
    expectVerbCell(tester, first, solved: true, hinted: false);
  });

  testWidgets('EN hides the translation on every verb', (tester) async {
    await _openTodaysSession(tester);
    final verb = activeVerb(tester);
    expect(find.text(verb.dongsa.translation), findsOneWidget);

    await tapAndSettle(tester, find.text('EN'));
    expect(find.text(verb.dongsa.translation), findsNothing);

    await tapAndSettle(tester, find.text(HD.t('next_verb')));
    await pumpUntilFound(tester, find.text('2 / 10'));
    expect(find.text(activeVerb(tester).dongsa.translation), findsNothing);
  });

  testWidgets('the verb chart shows every form of the verb on screen',
      (tester) async {
    await _openTodaysSession(tester);
    final verb = activeVerb(tester);

    await tapAndSettle(tester, find.byTooltip(HD.t('verbChart')));
    await pumpUntilFound(tester, find.byType(VerbChart));

    expect(find.text(verb.dongsa.infinitive), findsOneWidget);
    for (final form in verb.forms) {
      final text = find.text(form.answer);
      await tester.scrollUntilVisible(text, 100);
      expect(text, findsOneWidget, reason: form.key);
    }
  });
}

Future<void> _openTodaysSession(WidgetTester tester) async {
  await openVerbMenu(tester);
  await tapAndSettle(tester, find.text(HD.t('start')));
  await pumpUntilFound(tester, find.text('1 / 10'));
}
