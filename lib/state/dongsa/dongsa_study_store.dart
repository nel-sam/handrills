import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:handrills/state/study/study_tuning.dart';
import 'package:nrs_flutter_lib/study/study_mix.dart';
import 'package:nrs_flutter_lib/study/study_progress.dart';
import 'package:nrs_flutter_lib/study/study_selector.dart';
import 'package:nrs_flutter_lib/study/sync/n_study_sync.dart';
import 'package:nrs_flutter_lib/study/sync/study_book.dart';
import 'package:shared_preferences/shared_preferences.dart';

export 'package:nrs_flutter_lib/study/study_progress.dart'
    show ItemProgress, StudyResult;

enum DongsaProgressStatus { newVerb, learning, mastered }

class DongsaStudyStore extends ChangeNotifier {
  DongsaStudyStore._(this._preferences, this._book);

  /// Perfect completions that master a verb.
  static const masteryThreshold = 3;

  /// Where the progress is saved, and its name on the API. Verbs shown by
  /// older versions counted as being learned, and when they were last shown
  /// counts as their last practice.
  ///
  /// Careful: progress is saved by infinitive, so changing a verb's spelling
  /// resets it.
  static final book = StudyBook(
    id: 'dongsa',
    countsKey: 'dongsaCompletionCounts',
    historyKey: 'dongsaHistory',
    legacyLearningKey: 'dongsaSeenVerbs',
    legacyDatesKey: 'dongsaLastSeenAt',
    rustiness: () => studyMixFor(StudyExercise.dongsa).rustiness,
  );

  final SharedPreferences _preferences;
  final StudyProgressBook _book;

  static Future<DongsaStudyStore> load() async {
    final preferences = await SharedPreferences.getInstance();
    return DongsaStudyStore._(preferences, book.read(preferences));
  }

  ItemProgress progressOf(String infinitive) => _book.progressOf(infinitive);

  int completedPracticeCount(String infinitive) =>
      _book.perfectCount(infinitive);

  DongsaProgressStatus statusFor(String infinitive) =>
      switch (_book.statusFor(infinitive)) {
        StudyStatus.newItem => DongsaProgressStatus.newVerb,
        StudyStatus.learning => DongsaProgressStatus.learning,
        StudyStatus.mastered => DongsaProgressStatus.mastered,
      };

  /// Saves one practice of [infinitive], with the result of each tested
  /// ability in it, and returns its progress after it.
  Future<ItemProgress> recordResult(
    String infinitive,
    StudyResult result, {
    Map<String, StudyResult> abilities = const {},
    StudyMix? mix,
    DateTime? at,
  }) async {
    final when = at ?? DateTime.now();
    final next = progressOf(infinitive).record(
      result,
      when,
      rustiness: (mix ?? studyMixFor(StudyExercise.dongsa)).rustiness,
    );
    final saved = _book.encodeWith(infinitive, next);
    if (!await _preferences.setString(book.countsKey, saved.counts) ||
        !await _preferences.setString(book.historyKey, saved.history)) {
      throw Exception('Could not save Dongsa progress.');
    }
    _book.put(infinitive, next);
    await NStudySync.instance?.record(
      book.id,
      infinitive,
      result,
      when,
      abilities: abilities,
    );
    notifyListeners();
    return next;
  }

  /// One session from [items], given in bank order. Mixed by progress and
  /// capped at the mix's size, unless [explicit]: then every item comes, in
  /// rounds shaped like sessions.
  List<T> session<T>(
    List<T> items,
    String Function(T item) infinitiveOf, {
    StudyMix? mix,
    bool explicit = false,
    Random? random,
    DateTime? now,
  }) {
    final selector = StudySelector(
      mix: mix ?? studyMixFor(StudyExercise.dongsa),
      random: random,
      now: now,
    );
    ItemProgress progress(T item) => progressOf(infinitiveOf(item));
    return explicit
        ? selector.explicit(items, progress)
        : selector.session(items, progress);
  }
}
