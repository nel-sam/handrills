import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/lang_data/dongsa_group.dart';
import 'package:handrills/state/dongsa/dongsa_sessions.dart';
import 'package:handrills/state/dongsa/dongsa_study_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test("today's session starts with the first new verbs", () async {
    final store = await DongsaStudyStore.load();

    final session = dongsaTodaysSession(store, random: Random(1));

    expect(session, hasLength(10));
    expect(
      session.map((verb) => verb.infinitive).toSet(),
      dongsaBank.take(10).map((verb) => verb.infinitive).toSet(),
    );
  });

  test("today's session puts verbs being learned ahead of new ones",
      () async {
    final store = await DongsaStudyStore.load();
    final learning = dongsaBank.last.infinitive;
    await store.markSeen(learning);

    final session = dongsaTodaysSession(store, size: 1);

    expect(session.single.infinitive, learning);
  });

  test("today's session leaves mastered verbs for last", () async {
    final store = await DongsaStudyStore.load();
    final first = dongsaBank.first.infinitive;
    for (var i = 0; i < DongsaStudyStore.masteryThreshold; i++) {
      await store.recordCompletedPractice(first);
    }

    final session = dongsaTodaysSession(store, size: dongsaBank.length - 1);

    expect(session.map((verb) => verb.infinitive), isNot(contains(first)));
  });

  test('matches verbs by group and status', () async {
    final store = await DongsaStudyStore.load();
    await store.markSeen('돕다');

    final bVerbs = dongsaMatching(
      store,
      groups: {DongsaGroup.bIrregular},
      status: DongsaStatusFilter.all,
    );
    expect(bVerbs.map((verb) => verb.infinitive), ['돕다', '눕다']);

    final review = dongsaMatching(
      store,
      groups: DongsaGroup.values.toSet(),
      status: DongsaStatusFilter.review,
    );
    expect(review.map((verb) => verb.infinitive), ['돕다']);

    expect(
      dongsaMatching(store, groups: {}, status: DongsaStatusFilter.all),
      isEmpty,
    );
  });
}
