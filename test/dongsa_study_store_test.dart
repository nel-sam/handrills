import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/state/dongsa/dongsa_study_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('persists completed practice counts by infinitive', () async {
    var store = await DongsaStudyStore.load();

    expect(store.completedPracticeCount('먹다'), 0);
    expect(await store.recordCompletedPractice('먹다'), 1);
    expect(await store.recordCompletedPractice('먹다'), 2);

    store = await DongsaStudyStore.load();
    expect(store.completedPracticeCount('먹다'), 2);
    expect(store.completedPracticeCount('가다'), 0);
  });

  test('tracks seen verbs and caps perfect runs at three', () async {
    var store = await DongsaStudyStore.load();

    expect(store.statusFor('먹다'), DongsaProgressStatus.newVerb);
    await store.markSeen('먹다');
    expect(store.statusFor('먹다'), DongsaProgressStatus.learning);

    expect(await store.recordCompletedPractice('먹다'), 1);
    expect(await store.recordCompletedPractice('먹다'), 2);
    expect(await store.recordCompletedPractice('먹다'), 3);
    expect(await store.recordCompletedPractice('먹다'), 3);
    expect(store.statusFor('먹다'), DongsaProgressStatus.mastered);

    store = await DongsaStudyStore.load();
    expect(store.completedPracticeCount('먹다'), 3);
    expect(store.statusFor('먹다'), DongsaProgressStatus.mastered);
    expect(store.statusFor('가다'), DongsaProgressStatus.newVerb);
  });

  test('notifies listeners when progress changes', () async {
    final store = await DongsaStudyStore.load();
    var notifications = 0;
    void onChanged() => notifications++;
    store.addListener(onChanged);

    await store.markSeen('먹다');
    expect(notifications, 1);

    await store.recordCompletedPractice('먹다');
    expect(notifications, 2);

    store.removeListener(onChanged);
  });

  test('updates and persists last-seen dates while review dates stay unset',
      () async {
    final firstSeen = DateTime.utc(2024, 1, 1);
    final lastSeen = DateTime.utc(2024, 1, 2);
    var store = await DongsaStudyStore.load();

    await store.markSeen('먹다', seenAt: firstSeen);
    await store.markSeen('먹다', seenAt: lastSeen);
    expect(store.lastSeenAtFor('먹다'), lastSeen);
    expect(store.nextReviewAtFor('먹다'), isNull);

    store = await DongsaStudyStore.load();
    expect(store.lastSeenAtFor('먹다'), lastSeen);
    expect(store.nextReviewAtFor('먹다'), isNull);
  });

  test('caps previously stored mastery and treats it as seen', () async {
    SharedPreferences.setMockInitialValues({
      'dongsaCompletionCounts': '{"먹다":5}',
    });

    final store = await DongsaStudyStore.load();

    expect(store.completedPracticeCount('먹다'), 3);
    expect(store.statusFor('먹다'), DongsaProgressStatus.mastered);
    expect(await store.recordCompletedPractice('먹다'), 3);
  });

  test('rejects invalid saved completion counts', () async {
    SharedPreferences.setMockInitialValues({
      'dongsaCompletionCounts': '{"먹다":-1}',
    });

    await expectLater(DongsaStudyStore.load(), throwsFormatException);
  });
}
