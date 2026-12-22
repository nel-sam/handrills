import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/lang_data/dongsa_group.dart';
import 'package:handrills/state/dongsa/dongsa_sessions.dart';
import 'package:handrills/state/dongsa/dongsa_study_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test("today's session starts with the first new verbs, in bank order",
      () async {
    final store = await DongsaStudyStore.load();

    final session = dongsaTodaysSession(store, random: Random(1));

    expect(
      session.map((verb) => verb.infinitive),
      dongsaBank.take(10).map((verb) => verb.infinitive),
    );
  });

  test("today's session mixes 6 learning, 2 new and 2 mastered verbs",
      () async {
    final store = await DongsaStudyStore.load();
    for (final verb in dongsaBank.take(10)) {
      await store.recordResult(verb.infinitive, StudyResult.hinted);
    }
    for (final verb in dongsaBank.skip(10).take(5)) {
      for (var i = 0; i < DongsaStudyStore.masteryThreshold; i++) {
        await store.recordResult(verb.infinitive, StudyResult.perfect);
      }
    }

    final session = dongsaTodaysSession(store, random: Random(1));
    int count(DongsaProgressStatus status) => session
        .where((verb) => store.statusFor(verb.infinitive) == status)
        .length;

    expect(session, hasLength(10));
    expect(count(DongsaProgressStatus.learning), 6);
    expect(count(DongsaProgressStatus.newVerb), 2);
    expect(count(DongsaProgressStatus.mastered), 2);
    expect(
      store.statusFor(session.first.infinitive),
      DongsaProgressStatus.mastered,
    );
    expect(
      store.statusFor(session.last.infinitive),
      DongsaProgressStatus.mastered,
    );
  });

  test('a chosen session includes every chosen verb', () async {
    final store = await DongsaStudyStore.load();
    final chosen = dongsaBank.take(14).toList();

    final session = dongsaChosenSession(store, chosen, random: Random(1));

    expect(session, hasLength(14));
    expect(session.toSet(), chosen.toSet());
  });

  test('matches verbs by group and status', () async {
    final store = await DongsaStudyStore.load();
    await store.recordResult('돕다', StudyResult.hinted);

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
