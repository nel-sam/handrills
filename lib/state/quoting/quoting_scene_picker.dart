import 'dart:math';

import 'package:handrills/lang_data/quoting/quoting_forms.dart';
import 'package:handrills/lang_data/quoting/quoting_scene.dart';

/// Picks the next scene: any combination can come next, but weaker and
/// newer combinations come up more often, and the same combination never
/// comes twice in a row.
class QuotingScenePicker {
  QuotingScenePicker({
    required this.scenes,
    required this.percentCorrect,
    Random? random,
  }) : _random = random ?? Random();

  final List<QuotingScene> scenes;

  /// A combination's recent % correct, or null when it's new.
  final int? Function(QuoteCombo combo) percentCorrect;
  final Random _random;

  /// Weight of a combination with no percentage yet.
  static const newWeight = 3.0;

  /// 1 at 100% correct, up to 5 at 0%.
  static double weight(int? percent) =>
      percent == null ? newWeight : 1 + (100 - percent) / 25;

  QuotingScene next({
    QuoteCombo? previousCombo,
    Set<String> usedSceneIds = const {},
  }) {
    final combos = {for (final scene in scenes) scene.combo}
        .where((combo) => combo != previousCombo)
        .toList();
    // Only one combination available: repeating it beats having nothing.
    if (combos.isEmpty) combos.add(scenes.first.combo);

    final combo = _weightedCombo(combos);
    final candidates = scenes.where((scene) => scene.combo == combo).toList();
    final unused =
        candidates.where((scene) => !usedSceneIds.contains(scene.id)).toList();
    final pool = unused.isEmpty ? candidates : unused;
    return pool[_random.nextInt(pool.length)];
  }

  QuoteCombo _weightedCombo(List<QuoteCombo> combos) {
    final weights = [for (final combo in combos) weight(percentCorrect(combo))];
    final total = weights.fold(0.0, (sum, w) => sum + w);
    var roll = _random.nextDouble() * total;
    for (var index = 0; index < combos.length; index++) {
      roll -= weights[index];
      if (roll < 0) return combos[index];
    }
    return combos.last;
  }
}
