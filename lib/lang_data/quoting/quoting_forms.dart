import 'package:handrills/lang_data/tested_ability.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/lang_data/dongsa_group.dart';
import 'package:handrills/lang_data/quoting/quote_tense.dart';
import 'package:handrills/lang_data/quoting/quote_type.dart';

typedef QuoteCombo = ({QuoteType type, QuoteTense tense});

/// Every combination the exercise asks for. Commands and proposals have no
/// past or future: they're always about what to do now.
const quoteCombos = <QuoteCombo>[
  (type: QuoteType.statement, tense: QuoteTense.past),
  (type: QuoteType.statement, tense: QuoteTense.present),
  (type: QuoteType.statement, tense: QuoteTense.future),
  (type: QuoteType.question, tense: QuoteTense.past),
  (type: QuoteType.question, tense: QuoteTense.present),
  (type: QuoteType.question, tense: QuoteTense.future),
  (type: QuoteType.command, tense: QuoteTense.present),
  (type: QuoteType.proposal, tense: QuoteTense.present),
];

/// Storage key for [combo], e.g. "statement_past".
///
/// Careful: renaming a [QuoteType] or [QuoteTense] value changes the key and
/// loses its saved progress.
String quoteComboKey(QuoteCombo combo) =>
    '${combo.type.name}_${combo.tense.name}';

/// The ability [combo] tests.
TestedAbility quoteAbility(QuoteCombo combo) => switch (combo) {
      (type: QuoteType.statement, tense: QuoteTense.past) =>
        TestedAbility.quotingStatementPast,
      (type: QuoteType.statement, tense: QuoteTense.present) =>
        TestedAbility.quotingStatementPresent,
      (type: QuoteType.statement, tense: QuoteTense.future) =>
        TestedAbility.quotingStatementFuture,
      (type: QuoteType.question, tense: QuoteTense.past) =>
        TestedAbility.quotingQuestionPast,
      (type: QuoteType.question, tense: QuoteTense.present) =>
        TestedAbility.quotingQuestionPresent,
      (type: QuoteType.question, tense: QuoteTense.future) =>
        TestedAbility.quotingQuestionFuture,
      (type: QuoteType.command, tense: _) =>
        TestedAbility.quotingCommandPresent,
      (type: QuoteType.proposal, tense: _) =>
        TestedAbility.quotingProposalPresent,
    };

/// The ending [combo] adds, as learners see it in grammar tables.
String quoteEndingPattern(QuoteCombo combo) => switch (combo) {
      (type: QuoteType.statement, tense: QuoteTense.past) => '-았/었다고',
      (type: QuoteType.statement, tense: QuoteTense.present) => '-(ㄴ/는)다고',
      (type: QuoteType.statement, tense: QuoteTense.future) => '-(으)ㄹ 거라고',
      (type: QuoteType.question, tense: QuoteTense.past) => '-았/었냐고',
      (type: QuoteType.question, tense: QuoteTense.present) => '-냐고',
      (type: QuoteType.question, tense: QuoteTense.future) => '-(으)ㄹ 거냐고',
      (type: QuoteType.command, tense: _) => '-(으)라고',
      (type: QuoteType.proposal, tense: _) => '-자고',
    };

/// [dongsa] as an indirect quote, the part before 하다: 간다고, 갔냐고,
/// 가라고, 가자고. Questions use the spoken -냐고, not the formal -느냐고.
String quotedForm(Dongsa dongsa, QuoteCombo combo) {
  if (!quoteCombos.contains(combo)) {
    throw ArgumentError.value(combo, 'combo', 'not a quote combination');
  }
  final stem = dongsa.stem;
  final pastStem = dongsa.banmar.pastStem;
  final futureStem = dongsa.banmar.futureStem;
  final isLStem = dongsa.group == DongsaGroup.lStem;

  return switch (combo) {
    (type: QuoteType.statement, tense: QuoteTense.present) =>
      '${_presentStatementStem(dongsa)}다고',
    (type: QuoteType.statement, tense: QuoteTense.past) => '$pastStem다고',
    (type: QuoteType.statement, tense: QuoteTense.future) => '$futureStem 거라고',
    // ㄹ drops before ㄴ: 살다 → 사냐고.
    (type: QuoteType.question, tense: QuoteTense.present) =>
      '${isLStem ? _withoutFinalL(stem) : stem}냐고',
    (type: QuoteType.question, tense: QuoteTense.past) => '$pastStem냐고',
    (type: QuoteType.question, tense: QuoteTense.future) => '$futureStem 거냐고',
    // The future stem already holds each irregular change before -(으):
    // 들을 → 들으라고, 도울 → 도우라고, 지을 → 지으라고, 갈 → 가라고.
    // ㄹ-stems keep their ㄹ: 살라고.
    (type: QuoteType.command, tense: _) =>
      '${isLStem ? stem : _withoutFinalL(futureStem)}라고',
    (type: QuoteType.proposal, tense: _) => '$stem자고',
  };
}

/// The stem with -(ㄴ/는) attached: 가 → 간, 먹 → 먹는, 살 → 산.
String _presentStatementStem(Dongsa dongsa) {
  final stem = dongsa.stem;
  if (dongsa.group == DongsaGroup.lStem) {
    return _withFinal(_withoutFinalL(stem), _finalN);
  }
  return _finalOf(stem) == 0 ? _withFinal(stem, _finalN) : '$stem는';
}

const _hangulStart = 0xAC00;
const _finalCount = 28;
const _finalN = 4;
const _finalL = 8;

int _finalOf(String word) => (word.runes.last - _hangulStart) % _finalCount;

String _withFinal(String word, int finalIndex) {
  final last = word.runes.last;
  final open = last - (last - _hangulStart) % _finalCount;
  return String.fromCharCodes([
    ...word.runes.take(word.runes.length - 1),
    open + finalIndex,
  ]);
}

/// Drops a final ㄹ from the last syllable: 살 → 사, 먹을 → 먹으.
String _withoutFinalL(String word) {
  assert(_finalOf(word) == _finalL, '$word does not end in ㄹ');
  return _withFinal(word, 0);
}
