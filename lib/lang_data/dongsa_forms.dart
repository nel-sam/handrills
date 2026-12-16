import 'package:handrills/lang_data/dongsa.dart';

/// One conjugation the verb exercise asks for. [answer] is the spaced,
/// canonical spelling: hints and the verb chart use it.
typedef DongsaForm = ({
  String key,
  String tenseKey,
  bool isPositive,
  String answer,
});

/// Row order of the exercise grid and the verb chart.
const dongsaTenseKeys = ['present', 'past', 'future', 'propositive'];

/// Positive and negative 반말 forms of [dongsa], in [dongsaTenseKeys] order.
List<DongsaForm> dongsaForms(Dongsa dongsa) {
  final banmar = dongsa.banmar;
  final future = '${banmar.futureStem} 거야';
  final positives = {
    'present': banmar.present,
    'past': banmar.past,
    'future': future,
    'propositive': '${dongsa.stem}자',
  };
  final negatives = {
    'present': _withAn(dongsa, banmar.present),
    'past': _withAn(dongsa, banmar.past),
    'future': _withAn(dongsa, future),
    // 안 does not negate suggestions: "let's not" is stem + 지 말자.
    'propositive': '${dongsa.stem}지 말자',
  };

  return [
    for (final tense in dongsaTenseKeys) ...[
      (
        key: '${tense}_positive',
        tenseKey: tense,
        isPositive: true,
        answer: positives[tense]!,
      ),
      (
        key: '${tense}_negative',
        tenseKey: tense,
        isPositive: false,
        answer: negatives[tense]!,
      ),
    ],
  ];
}

/// Every spelling accepted for [form]: the spaced answer first, then the same
/// answer without spaces.
List<String> dongsaCorrectValues(DongsaForm form) =>
    {form.answer, form.answer.replaceAll(' ', '')}.toList();

/// Short negation of [conjugated]. In noun + 하다 verbs like 시작하다, 안 goes
/// between the noun and 하다: 시작 안 해.
String _withAn(Dongsa dongsa, String conjugated) {
  final stem = dongsa.stem;
  if (stem.length > 1 && stem.endsWith('하')) {
    final noun = stem.substring(0, stem.length - 1);
    if (conjugated.startsWith(noun)) {
      return '$noun 안 ${conjugated.substring(noun.length)}';
    }
  }
  return '안 $conjugated';
}
