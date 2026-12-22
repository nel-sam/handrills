import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:handrills/state/study/study_tuning.dart';
import 'package:nrs_flutter_lib/study/study_mix.dart';
import 'package:nrs_flutter_lib/study/study_progress.dart';
import 'package:nrs_flutter_lib/study/study_selector.dart';
import 'package:shared_preferences/shared_preferences.dart';

export 'package:nrs_flutter_lib/study/study_progress.dart'
    show ItemProgress, StudyResult;

enum DongsaProgressStatus { newVerb, learning, mastered }

class DongsaStudyStore extends ChangeNotifier {
  DongsaStudyStore._(this._preferences, this._book);

  /// Perfect completions that master a verb.
  static const masteryThreshold = 3;

  static const _completionCountsKey = 'dongsaCompletionCounts';
  static const _historyKey = 'dongsaHistory';

  /// Verbs shown by older versions, which counted as being learned, and
  /// when they were last shown, which counts as their last practice.
  static const _seenVerbsKey = 'dongsaSeenVerbs';
  static const _lastSeenAtKey = 'dongsaLastSeenAt';

  final SharedPreferences _preferences;
  final StudyProgressBook _book;

  static Future<DongsaStudyStore> load() async {
    final preferences = await SharedPreferences.getInstance();
    return DongsaStudyStore._(
      preferences,
      StudyProgressBook(
        perfectCounts: StudyProgressBook.decodeCounts(
          preferences.getString(_completionCountsKey),
        ),
        legacyLearning:
            (preferences.getStringList(_seenVerbsKey) ?? const []).toSet(),
        legacyDates: StudyProgressBook.decodeDates(
          preferences.getString(_lastSeenAtKey),
        ),
        history: StudyProgressBook.decodeHistory(
          preferences.getString(_historyKey),
        ),
      ),
    );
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

  /// Saves one practice of [infinitive] and returns its progress after it.
  Future<ItemProgress> recordResult(
    String infinitive,
    StudyResult result, {
    StudyMix? mix,
    DateTime? at,
  }) async {
    final next = progressOf(infinitive).record(
      result,
      at ?? DateTime.now(),
      rustiness: (mix ?? studyMixFor(StudyExercise.dongsa)).rustiness,
    );
    final saved = _book.encodeWith(infinitive, next);
    if (!await _preferences.setString(_completionCountsKey, saved.counts) ||
        !await _preferences.setString(_historyKey, saved.history)) {
      throw Exception('Could not save Dongsa progress.');
    }
    _book.put(infinitive, next);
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
