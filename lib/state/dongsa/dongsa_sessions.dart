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

/// Verbs for the menu's ready-made session: verbs being learned first, then
/// new ones in bank order (simplest first), then mastered ones to keep them
/// fresh. Shuffled, so the order differs from one session to the next.
List<Dongsa> dongsaTodaysSession(
  DongsaStudyStore store, {
  int size = 10,
  List<Dongsa> bank = dongsaBank,
  Random? random,
}) {
  final rng = random ?? Random();
  List<Dongsa> withStatus(DongsaProgressStatus status) =>
      bank.where((verb) => store.statusFor(verb.infinitive) == status).toList();

  return [
    ...withStatus(DongsaProgressStatus.learning)..shuffle(rng),
    ...withStatus(DongsaProgressStatus.newVerb),
    ...withStatus(DongsaProgressStatus.mastered)..shuffle(rng),
  ].take(size).toList()
    ..shuffle(rng);
}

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
