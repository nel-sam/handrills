import 'dart:math';

import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/lang_data/dongsa_group.dart';
import 'package:handrills/state/dongsa/dongsa_study_store.dart';

enum DongsaStatusFilter {
  all('dongsa_status_all'),
  review('dongsa_status_review'),
  newVerbs('dongsa_status_new'),
  mastered('dongsa_status_mastered');

  const DongsaStatusFilter(this.labelKey);

  final String labelKey;

  bool matches(DongsaProgressStatus status) => switch (this) {
        all => true,
        review => status == DongsaProgressStatus.learning,
        newVerbs => status == DongsaProgressStatus.newVerb,
        mastered => status == DongsaProgressStatus.mastered,
      };
}

/// Verbs for the menu's ready-made session, mixed by progress: see
/// `handrillsStudyMix` for the shares and order.
List<Dongsa> dongsaTodaysSession(
  DongsaStudyStore store, {
  List<Dongsa> bank = dongsaBank,
  Random? random,
}) =>
    store.session(bank, (verb) => verb.infinitive, random: random);

/// Every one of [verbs], which the learner chose, in rounds shaped like the
/// ready-made session.
List<Dongsa> dongsaChosenSession(
  DongsaStudyStore store,
  List<Dongsa> verbs, {
  Random? random,
}) =>
    store.session(
      verbs,
      (verb) => verb.infinitive,
      explicit: true,
      random: random,
    );

/// Bank verbs in one of [groups] whose progress matches [status].
List<Dongsa> dongsaMatching(
  DongsaStudyStore store, {
  required Set<DongsaGroup> groups,
  required DongsaStatusFilter status,
  List<Dongsa> bank = dongsaBank,
}) =>
    bank
        .where((verb) =>
            groups.contains(verb.group) &&
            status.matches(store.statusFor(verb.infinitive)))
        .toList();
