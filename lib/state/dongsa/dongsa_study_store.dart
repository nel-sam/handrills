import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DongsaProgressStatus { newVerb, learning, mastered }

class DongsaStudyStore extends ChangeNotifier {
  DongsaStudyStore._({
    required SharedPreferences preferences,
    required Map<String, int> completedPractices,
    required Set<String> seenVerbs,
    required Map<String, DateTime> lastSeenAt,
    required Map<String, DateTime> nextReviewAt,
  })  : _preferences = preferences,
        _completedPractices = completedPractices,
        _seenVerbs = seenVerbs,
        _lastSeenAt = lastSeenAt,
        _nextReviewAt = nextReviewAt;

  /// Perfect completions that master a verb.
  static const masteryThreshold = 3;

  static const _completionCountsKey = 'dongsaCompletionCounts';
  static const _seenVerbsKey = 'dongsaSeenVerbs';
  static const _lastSeenAtKey = 'dongsaLastSeenAt';
  static const _nextReviewAtKey = 'dongsaNextReviewAt';

  final SharedPreferences _preferences;
  final Map<String, int> _completedPractices;
  final Set<String> _seenVerbs;
  final Map<String, DateTime> _lastSeenAt;
  final Map<String, DateTime> _nextReviewAt;

  static Future<DongsaStudyStore> load() async {
    final preferences = await SharedPreferences.getInstance();
    final completedPractices = _decodeCompletionCounts(
      preferences.getString(_completionCountsKey),
    );
    final seenVerbs = {
      ...(preferences.getStringList(_seenVerbsKey) ?? const <String>[]),
      ...completedPractices.entries
          .where((entry) => entry.value > 0)
          .map((entry) => entry.key),
    };
    final lastSeenAt = _decodeDates(preferences.getString(_lastSeenAtKey));
    final nextReviewAt = _decodeDates(preferences.getString(_nextReviewAtKey));
    return DongsaStudyStore._(
      preferences: preferences,
      completedPractices: completedPractices,
      seenVerbs: seenVerbs,
      lastSeenAt: lastSeenAt,
      nextReviewAt: nextReviewAt,
    );
  }

  int completedPracticeCount(String infinitive) =>
      _completedPractices[infinitive] ?? 0;

  DateTime? lastSeenAtFor(String infinitive) => _lastSeenAt[infinitive];

  DateTime? nextReviewAtFor(String infinitive) => _nextReviewAt[infinitive];

  DongsaProgressStatus statusFor(String infinitive) {
    final count = completedPracticeCount(infinitive);
    if (count >= masteryThreshold) return DongsaProgressStatus.mastered;
    if (count > 0 || _seenVerbs.contains(infinitive)) {
      return DongsaProgressStatus.learning;
    }
    return DongsaProgressStatus.newVerb;
  }

  Future<void> markSeen(String infinitive, {DateTime? seenAt}) async {
    final timestamp = (seenAt ?? DateTime.now()).toUtc();
    final nextLastSeenAt = Map<String, DateTime>.of(_lastSeenAt)
      ..[infinitive] = timestamp;
    final savedLastSeen = await _preferences.setString(
      _lastSeenAtKey,
      jsonEncode({
        for (final entry in nextLastSeenAt.entries)
          entry.key: entry.value.toIso8601String(),
      }),
    );
    if (!savedLastSeen) {
      throw Exception('Could not save Dongsa last-seen progress.');
    }

    if (!_seenVerbs.contains(infinitive)) {
      final nextSeenVerbs = {..._seenVerbs, infinitive};
      final savedSeenVerbs = await _preferences.setStringList(
        _seenVerbsKey,
        nextSeenVerbs.toList(),
      );
      if (!savedSeenVerbs) {
        throw Exception('Could not save seen Dongsa progress.');
      }
      _seenVerbs.add(infinitive);
    }

    _lastSeenAt[infinitive] = timestamp;
    notifyListeners();
  }

  Future<int> recordCompletedPractice(String infinitive) async {
    final currentCount = completedPracticeCount(infinitive);
    if (currentCount >= masteryThreshold) return masteryThreshold;

    final nextCount = currentCount + 1;
    final nextCounts = Map<String, int>.of(_completedPractices)
      ..[infinitive] = nextCount;
    final saved = await _preferences.setString(
      _completionCountsKey,
      jsonEncode(nextCounts),
    );
    if (!saved) {
      throw Exception('Could not save Dongsa completion progress.');
    }

    _completedPractices[infinitive] = nextCount;
    notifyListeners();
    return nextCount;
  }

  static Map<String, int> _decodeCompletionCounts(String? savedCounts) {
    if (savedCounts == null) return {};
    final decoded = jsonDecode(savedCounts);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
          'Dongsa completion progress must be an object.');
    }

    return decoded.map((key, value) {
      if (value is! int || value < 0) {
        throw FormatException('Invalid completion count for "$key".');
      }
      return MapEntry(key, value > masteryThreshold ? masteryThreshold : value);
    });
  }

  static Map<String, DateTime> _decodeDates(String? savedDates) {
    if (savedDates == null) return {};
    final decoded = jsonDecode(savedDates);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Dongsa progress dates must be an object.');
    }

    return decoded.map((key, value) {
      if (value is! String) {
        throw FormatException('Invalid progress date for "$key".');
      }
      try {
        return MapEntry(key, DateTime.parse(value).toUtc());
      } on FormatException {
        throw FormatException('Invalid progress date for "$key".');
      }
    });
  }
}
