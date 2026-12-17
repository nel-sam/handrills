import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/lang_data/quoting/quote_type.dart';
import 'package:handrills/lang_data/quoting/quoting_forms.dart';
import 'package:handrills/lang_data/quoting/quoting_scenes.dart';
import 'package:handrills/state/quoting/quoting_scene_picker.dart';

void main() {
  QuotingScenePicker picker({int? Function(QuoteCombo)? percentCorrect}) =>
      QuotingScenePicker(
        scenes: quotingScenes,
        percentCorrect: percentCorrect ?? (_) => null,
        random: Random(7),
      );

  test('never picks the same combination twice in a row', () {
    final p = picker();
    var previous = p.next().combo;
    for (var i = 0; i < 200; i++) {
      final combo = p.next(previousCombo: previous).combo;
      expect(combo, isNot(previous));
      previous = combo;
    }
  });

  test('every combination comes up', () {
    final p = picker();
    final seen = {for (var i = 0; i < 300; i++) p.next().combo};
    expect(seen, quoteCombos.toSet());
  });

  test('skips scenes already used while others remain', () {
    final p = picker();
    final used = <String>{};
    for (var i = 0; i < 16; i++) {
      final scene = p.next(usedSceneIds: used);
      expect(used, isNot(contains(scene.id)));
      used.add(scene.id);
    }
  });

  test('reuses a scene once its combination has none left', () {
    final proposals = quotingScenes
        .where((scene) => scene.type == QuoteType.proposal)
        .toList();
    final p = QuotingScenePicker(
      scenes: proposals,
      percentCorrect: (_) => null,
      random: Random(1),
    );
    final scene = p.next(
      previousCombo: proposals.first.combo,
      usedSceneIds: {for (final scene in proposals) scene.id},
    );
    expect(proposals, contains(scene));
  });

  test('weaker combinations come up more often', () {
    final weak = quoteCombos.first;
    final p = picker(percentCorrect: (combo) => combo == weak ? 0 : 100);
    final picks = [for (var i = 0; i < 2000; i++) p.next().combo];
    final weakShare = picks.where((combo) => combo == weak).length / 2000;
    // Weight 5 against seven combinations of weight 1: 5/12.
    expect(weakShare, closeTo(5 / 12, 0.05));
  });

  test('weights', () {
    expect(QuotingScenePicker.weight(null), QuotingScenePicker.newWeight);
    expect(QuotingScenePicker.weight(100), 1);
    expect(QuotingScenePicker.weight(0), 5);
  });
}
