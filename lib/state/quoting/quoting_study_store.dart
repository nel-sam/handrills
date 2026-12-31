import 'package:flutter/foundation.dart';
import 'package:handrills/lang_data/quoting/quoting_forms.dart';
import 'package:nrs_flutter_lib/study/study_progress.dart';
import 'package:nrs_flutter_lib/study/sync/study_result_log.dart';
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

  /// The results, by [quoteComboKey].
  static const log = StudyResultLog(
    id: 'quoting',
    resultsKey: 'quotingComboResults',
    limit: recentAnswerCount,
  );

  static const _showTranslationsKey = 'quotingShowTranslations';

  final SharedPreferences _preferences;

  /// Keyed by [quoteComboKey].
  final Map<String, List<bool>> _results;
  bool _showTranslations;

  static Future<QuotingStudyStore> load() async {
    final preferences = await SharedPreferences.getInstance();
    return QuotingStudyStore._(
      preferences: preferences,
      results: log.read(preferences),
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
  Future<void> recordResult(QuoteCombo combo, StudyResult result) {
    final key = quoteComboKey(combo);
    final results = [...?_results[key], result.isPerfect];
    if (results.length > recentAnswerCount) {
      results.removeRange(0, results.length - recentAnswerCount);
    }
    _results[key] = results;
    notifyListeners();
    return log.add(
      {key: result},
      abilities: {key: quoteAbility(combo).id},
    );
  }
}
