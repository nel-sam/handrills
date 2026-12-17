import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/lang_data/quoting/quote_type.dart';
import 'package:handrills/lang_data/quoting/quoting_forms.dart';
import 'package:handrills/lang_data/quoting/quoting_pose.dart';
import 'package:handrills/lang_data/quoting/quoting_scenes.dart';

void main() {
  test('scene ids are unique', () {
    final ids = quotingScenes.map((scene) => scene.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('every combination has at least 4 scenes', () {
    for (final combo in quoteCombos) {
      final count = quotingScenes.where((scene) => scene.combo == combo).length;
      expect(count, greaterThanOrEqualTo(4), reason: quoteComboKey(combo));
    }
  });

  for (final scene in quotingScenes) {
    test('${scene.id}: ${scene.before} ${scene.answer} ${scene.after}', () {
      // Throws if the verb isn't in the bank or the combo is invalid.
      expect(scene.answer, isNotEmpty);
      expect(scene.speaker, isNot(scene.listener));
      expect(scene.before.trim(), isNotEmpty);
      // The quote is what was said, so it ends like a sentence of its type.
      final lastChar = scene.quote[scene.quote.length - 1];
      expect(
        lastChar,
        scene.type == QuoteType.question ? '?' : anyOf('.', '!'),
      );
      expect(scene.before, startsWith(scene.speaker.name));
    });
  }

  test('scenes are translated in every language', () {
    for (final file in ['lib/i18n/en_US.json', 'lib/i18n/es_MX.json']) {
      final strings =
          jsonDecode(File(file).readAsStringSync()) as Map<String, dynamic>;
      for (final scene in quotingScenes) {
        for (final key in ['${scene.id}_quote', '${scene.id}_frame']) {
          expect(strings[key], isA<String>(), reason: '$key in $file');
        }
      }
      for (final type in QuoteType.values) {
        expect(strings[type.labelKey], isA<String>(), reason: file);
      }
    }
  });

  test('every scene has its art', () {
    for (final scene in quotingScenes) {
      final paths = [
        scene.background.assetPath,
        scene.speaker.assetPath(QuotingPose.speakerPose(scene.type)),
        scene.listener.assetPath(QuotingPose.listen),
      ];
      for (final path in paths) {
        expect(File(path).existsSync(), isTrue, reason: '${scene.id}: $path');
      }
    }
  });

  test('every combination has an ending pattern', () {
    final patterns = quoteCombos.map(quoteEndingPattern).toSet();
    expect(patterns.length, quoteCombos.length);
  });
}
