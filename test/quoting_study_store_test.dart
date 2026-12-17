import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/lang_data/quoting/quote_tense.dart';
import 'package:handrills/lang_data/quoting/quote_type.dart';
import 'package:handrills/state/quoting/quoting_study_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const questionPast = (type: QuoteType.question, tense: QuoteTense.past);
  const command = (type: QuoteType.command, tense: QuoteTense.present);

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('no percentage until enough answers, then percent correct', () async {
    final store = await QuotingStudyStore.load();
    for (var i = 0; i < QuotingStudyStore.minAnswersForPercent - 1; i++) {
      await store.recordResult(questionPast, correct: true);
    }
    expect(store.percentCorrect(questionPast), isNull);
    expect(store.answerCount(questionPast), 4);

    await store.recordResult(questionPast, correct: false);
    expect(store.percentCorrect(questionPast), 80);
    expect(store.answerCount(command), 0);
  });

  test('keeps only the latest answers', () async {
    final store = await QuotingStudyStore.load();
    for (var i = 0; i < QuotingStudyStore.recentAnswerCount; i++) {
      await store.recordResult(command, correct: false);
    }
    for (var i = 0; i < QuotingStudyStore.recentAnswerCount; i++) {
      await store.recordResult(command, correct: true);
    }
    expect(store.answerCount(command), QuotingStudyStore.recentAnswerCount);
    expect(store.percentCorrect(command), 100);
  });

  test('results and the translation toggle survive a reload', () async {
    final store = await QuotingStudyStore.load();
    expect(store.showTranslations, isFalse);
    for (var i = 0; i < 5; i++) {
      await store.recordResult(questionPast, correct: i.isEven);
    }
    await store.setShowTranslations(true);

    final reloaded = await QuotingStudyStore.load();
    expect(reloaded.percentCorrect(questionPast), 60);
    expect(reloaded.showTranslations, isTrue);
  });

  test('ignores saved results it does not know', () async {
    SharedPreferences.setMockInitialValues({
      'quotingComboResults':
          '{"command_past":[1,1,1,1,1],"command_present":[0]}',
    });
    final store = await QuotingStudyStore.load();
    expect(store.answerCount(command), 1);
  });
}
