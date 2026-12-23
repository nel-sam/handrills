import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/state/dongsa/dongsa_study_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('persists perfect completions by infinitive', () async {
    var store = await DongsaStudyStore.load();

    expect(store.completedPracticeCount('먹다'), 0);
    await store.recordResult('먹다', StudyResult.perfect);
    await store.recordResult('먹다', StudyResult.perfect);

    store = await DongsaStudyStore.load();
    expect(store.completedPracticeCount('먹다'), 2);
    expect(store.completedPracticeCount('가다'), 0);
  });

  test(
      'a verb stays new until it has a result, and masters after three '
      'perfect completions', () async {
    var store = await DongsaStudyStore.load();

    expect(store.statusFor('먹다'), DongsaProgressStatus.newVerb);
    await store.recordResult('먹다', StudyResult.hinted);
    expect(store.statusFor('먹다'), DongsaProgressStatus.learning);
    expect(store.completedPracticeCount('먹다'), 0);

    for (var i = 0; i < 4; i++) {
      await store.recordResult('먹다', StudyResult.perfect);
    }
    expect(store.completedPracticeCount('먹다'), 3);
    expect(store.statusFor('먹다'), DongsaProgressStatus.mastered);

    store = await DongsaStudyStore.load();
    expect(store.statusFor('먹다'), DongsaProgressStatus.mastered);
    expect(store.statusFor('가다'), DongsaProgressStatus.newVerb);
  });

  test('two imperfect results in a row drop a mastered verb to 2 of 3',
      () async {
    final store = await DongsaStudyStore.load();
    for (var i = 0; i < 3; i++) {
      await store.recordResult('먹다', StudyResult.perfect);
    }
    await store.recordResult('먹다', StudyResult.corrected);
    expect(store.statusFor('먹다'), DongsaProgressStatus.mastered);
    await store.recordResult('먹다', StudyResult.hinted);
    expect(store.completedPracticeCount('먹다'), 2);
    expect(store.statusFor('먹다'), DongsaProgressStatus.learning);
  });

  test('saves the last results and practice date', () async {
    final at = DateTime.utc(2026, 12, 1);
    await (await DongsaStudyStore.load())
        .recordResult('먹다', StudyResult.corrected, at: at);

    final progress = (await DongsaStudyStore.load()).progressOf('먹다');
    expect(progress.recentResults, [StudyResult.corrected]);
    expect(progress.lastPracticed, at);
  });

  test('notifies listeners when progress changes', () async {
    final store = await DongsaStudyStore.load();
    var notifications = 0;
    void onChanged() => notifications++;
    store.addListener(onChanged);

    await store.recordResult('먹다', StudyResult.perfect);
    expect(notifications, 1);

    store.removeListener(onChanged);
  });

  test('loads progress saved by older versions', () async {
    final lastSeen = DateTime.utc(2024, 1, 2);
    SharedPreferences.setMockInitialValues({
      'dongsaCompletionCounts': '{"먹다":5,"가다":1}',
      'dongsaSeenVerbs': ['보다'],
      'dongsaLastSeenAt': jsonEncode({'보다': lastSeen.toIso8601String()}),
      'dongsaNextReviewAt': '{}',
    });

    final store = await DongsaStudyStore.load();

    expect(store.completedPracticeCount('먹다'), 3);
    expect(store.statusFor('먹다'), DongsaProgressStatus.mastered);
    expect(store.statusFor('가다'), DongsaProgressStatus.learning);
    expect(store.statusFor('보다'), DongsaProgressStatus.learning);
    expect(store.progressOf('보다').lastPracticed, lastSeen);
    expect(store.statusFor('자다'), DongsaProgressStatus.newVerb);
  });

  test('rejects invalid saved completion counts', () async {
    SharedPreferences.setMockInitialValues({
      'dongsaCompletionCounts': '{"먹다":-1}',
    });

    await expectLater(DongsaStudyStore.load(), throwsFormatException);
  });

  test('the sync reads and restores the same saved progress', () async {
    final preferences = await SharedPreferences.getInstance();
    final store = await DongsaStudyStore.load();
    await store.recordResult('가다', StudyResult.hinted);
    expect(DongsaStudyStore.book.read(preferences).items['가다']?.recentResults,
        [StudyResult.hinted]);

    await DongsaStudyStore.book.write(preferences, {
      '오다': ItemProgress.none.record(StudyResult.perfect, DateTime.utc(2026)),
    });
    final restored = await DongsaStudyStore.load();
    expect(restored.completedPracticeCount('오다'), 1);
    expect(restored.completedPracticeCount('가다'), 0);
  });
}
