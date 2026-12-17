import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/lang_data/quoting/quote_type.dart';
import 'package:handrills/lang_data/quoting/quoting_background.dart';
import 'package:handrills/lang_data/quoting/quoting_character.dart';
import 'package:handrills/lang_data/quoting/quoting_forms.dart';

/// One question of the quoting exercise: [speaker] says [quote] to
/// [listener], and the learner completes [before] ___ [after] with the
/// quoted form of [verbInfinitive].
class QuotingScene {
  const QuotingScene({
    required this.id,
    required this.speaker,
    required this.listener,
    required this.background,
    required this.combo,
    required this.verbInfinitive,
    required this.quote,
    required this.before,
    this.after = '했어요',
  });

  /// Also the prefix of its translation keys: "${id}_quote", "${id}_frame".
  final String id;
  final QuotingCharacter speaker;
  final QuotingCharacter listener;
  final QuotingBackground background;
  final QuoteCombo combo;
  final String verbInfinitive;

  /// What the speaker said, word for word.
  final String quote;

  /// The reported sentence around the blank.
  final String before;
  final String after;

  Dongsa get verb =>
      dongsaBank.firstWhere((verb) => verb.infinitive == verbInfinitive);

  /// The canonical answer, e.g. "도울 거라고".
  String get answer => quotedForm(verb, combo);

  /// The answer as typed with or without its space: "도울 거라고",
  /// "도울거라고".
  List<String> get correctValues =>
      {answer, answer.replaceAll(' ', '')}.toList();

  String get quoteTranslation => HD.t('${id}_quote');
  String get frameTranslation => HD.t('${id}_frame');

  QuoteType get type => combo.type;
}
