import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:handrills/lang_data/quoting/quoting_forms.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How the learner does in each quote combination (type and tense).
class QuotingStudyStore extends ChangeNotifier {
  QuotingStudyStore._({
    required SharedPreferences preferences,
    required Map<String, List<bool>> results,
    required bool showTranslations,
  })  : _preferences = preferences,
        _results = results,
        _showTranslations = showTranslations;

  /// How many of a combination's latest answers count toward its percentage.
  static const recentAnswerCount = 30;

  /// Answers needed before a percentage is shown.
  static const minAnswersForPercent = 5;

  static const _resultsKey = 'quotingComboResults';
  static const _showTranslationsKey = 'quotingShowTranslations';

  final SharedPreferences _preferences;

  /// Keyed by [quoteComboKey].
  final Map<String, List<bool>> _results;
  bool _showTranslations;

  static Future<QuotingStudyStore> load() async {
    final preferences = await SharedPreferences.getInstance();
    return QuotingStudyStore._(
      preferences: preferences,
      results: _decodeResults(preferences.getString(_resultsKey)),
      showTranslations: preferences.getBool(_showTranslationsKey) ?? false,
    );
  }

  /// Whether the exercise shows the English (or Spanish) translations. Off
  /// by default, so the scene is read in Korean first.
  bool get showTranslations => _showTranslations;

  Future<void> setShowTranslations(bool value) {
    _showTranslations = value;
    notifyListeners();
    return _preferences.setBool(_showTranslationsKey, value);
  }

  int answerCount(QuoteCombo combo) =>
      _results[quoteComboKey(combo)]?.length ?? 0;

  /// Percent correct (0–100) over [combo]'s recent answers, or null while it
  /// has fewer than [minAnswersForPercent].
  int? percentCorrect(QuoteCombo combo) {
    final results = _results[quoteComboKey(combo)] ?? const <bool>[];
    if (results.length < minAnswersForPercent) return null;
    final correct = results.where((result) => result).length;
    return (correct * 100 / results.length).round();
  }

  /// Adds one answer to [combo], keeping only the latest [recentAnswerCount].
  Future<void> recordResult(QuoteCombo combo, {required bool correct}) {
    final key = quoteComboKey(combo);
    final results = [...?_results[key], correct];
    if (results.length > recentAnswerCount) {
      results.removeRange(0, results.length - recentAnswerCount);
    }
    _results[key] = results;
    notifyListeners();
    return _preferences.setString(_resultsKey, jsonEncode(_encoded()));
  }

  Map<String, List<int>> _encoded() => {
        for (final entry in _results.entries)
          entry.key: [for (final correct in entry.value) correct ? 1 : 0],
      };

  static Map<String, List<bool>> _decodeResults(String? json) {
    if (json == null) return {};
    final decoded = jsonDecode(json);
    if (decoded is! Map<String, dynamic>) return {};
    final keys = quoteCombos.map(quoteComboKey).toSet();
    return {
      for (final entry in decoded.entries)
        if (keys.contains(entry.key))
          if (entry.value case final List<dynamic> values)
            entry.key: [for (final value in values) value == 1],
    };
  }
}
