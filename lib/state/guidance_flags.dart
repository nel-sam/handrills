import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Guidance each learner stops seeing for good: the explanation on their
/// first tap of Hint, and the tip to open the quoting guide.
///
/// [load] runs at startup without delaying it. Until it finishes, and in
/// tests that never call it, everything counts as seen, so nothing pops up
/// early.
class GuidanceFlags {
  GuidanceFlags._();

  static const _hintIntroKey = 'hintIntroSeen';
  static const _quotingGuideKey = 'quotingGuideOpened';
  static SharedPreferences? _preferences;

  static Future<void> load() async {
    _preferences = await SharedPreferences.getInstance();
  }

  static bool get hintIntroSeen => _isSeen(_hintIntroKey);

  static Future<void> markHintIntroSeen() => _markSeen(_hintIntroKey);

  static bool get quotingGuideOpened => _isSeen(_quotingGuideKey);

  static Future<void> markQuotingGuideOpened() => _markSeen(_quotingGuideKey);

  static bool _isSeen(String key) =>
      _preferences?.getBool(key) ?? _preferences == null;

  static Future<void> _markSeen(String key) async {
    await _preferences?.setBool(key, true);
  }

  /// Forgets [load], so everything counts as seen again.
  @visibleForTesting
  static void reset() => _preferences = null;
}
