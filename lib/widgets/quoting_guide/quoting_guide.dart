import 'package:handrills/hd_helpers.dart';
import 'package:handrills/hd_themes.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/lang_data/quoting/quote_tense.dart';
import 'package:handrills/lang_data/quoting/quote_type.dart';
import 'package:handrills/lang_data/quoting/quoting_forms.dart';
import 'package:handrills/lang_data/quoting/quoting_scenes.dart';
import 'package:handrills/widgets/quoting_exercise/quoting_tag.dart';
import 'package:handrills/widgets/quoting_guide/quoting_guide_card.dart';
import 'package:handrills/widgets/quoting_guide/quoting_guide_example.dart';
import 'package:handrills/widgets/quoting_guide/quoting_guide_forms.dart';
import 'package:handrills/widgets/quoting_guide/quoting_presentation.dart';
import 'package:handrills/widgets/shared/hd_page_header.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/presentation/n_presentation_labels.dart';
import 'package:nrs_flutter_lib/presentation/n_presentation_player.dart';

/// How to report what someone said in Korean: a presentation of the
/// essentials, and below it the texts with the idea, the endings of each kind
/// of sentence, stems that change, and what the drills leave out.
class QuotingGuide extends StatelessWidget {
  const QuotingGuide({super.key});

  /// One stem ending in a vowel and one ending in a consonant.
  static const _exampleVerbs = ['가다', '먹다'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
              child: HdPageHeader(title: HD.t('quoting_guide')),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                child: Column(
                  spacing: 12,
                  children: [
                    NPresentationPlayer(
                      presentation: quotingPresentation(),
                      labels: NPresentationLabels(
                        play: HD.t('play'),
                        pause: HD.t('pause'),
                        stop: HD.t('stop'),
                        replay: HD.t('replay'),
                        previous: HD.t('previous'),
                        next: HD.t('next'),
                      ),
                      cinemaTheme: handrillsDarkTheme,
                    ),
                    _topic(context, 'basics'),
                    for (final type in QuoteType.values) _typeCard(type),
                    _topic(context, 'l_stems', [
                      _quoted('살다', QuoteType.statement),
                      _quoted('살다', QuoteType.question),
                      _quoted('살다', QuoteType.command),
                    ]),
                    _topic(context, 'irregular', [
                      _quoted('듣다', QuoteType.command),
                      _quoted('돕다', QuoteType.command),
                      _quoted('짓다', QuoteType.command),
                      _quoted('듣다', QuoteType.proposal),
                    ]),
                    _topic(context, 'adjectives_nouns', const [
                      (from: '바쁘다', to: '바쁘다고'),
                      (from: '좋다', to: '좋다고'),
                      (from: '의사', to: '의사라고'),
                      (from: '학생', to: '학생이라고'),
                    ]),
                    _topic(context, 'give_me', const [
                      (from: '물 주세요', to: '물을 달라고 했어요'),
                    ]),
                    _topic(context, 'spoken', const [
                      (from: '간다고 해요', to: '간대요'),
                      (from: '가냐고 해요', to: '가냬요'),
                      (from: '가라고 해요', to: '가래요'),
                      (from: '가자고 해요', to: '가재요'),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The card with the "quoting_guide_[key]" texts.
  Widget _topic(
    BuildContext context,
    String key, [
    List<QuotingGuideForm> forms = const [],
  ]) {
    final theme = Theme.of(context);
    return QuotingGuideCard(
      header: Text(
        HD.t('quoting_guide_${key}_title'),
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.onSurface,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
      body: HD.t('quoting_guide_$key'),
      children: [if (forms.isNotEmpty) QuotingGuideForms(forms: forms)],
    );
  }

  Widget _typeCard(QuoteType type) {
    final combos = quoteCombos.where((combo) => combo.type == type).toList();
    return QuotingGuideCard(
      header: QuotingTag(
        icon: QuotingTag.typeIcon(type),
        label: HD.t(type.labelKey),
        isBold: true,
      ),
      body: HD.t('quoting_guide_${type.name}'),
      children: [
        for (final combo in combos)
          QuotingGuideForms(
            // Commands and proposals have no tense to name.
            label: [
              if (combos.length > 1) HD.t(combo.tense.labelKey),
              quoteEndingPattern(combo),
            ].join('  '),
            forms: [
              for (final infinitive in _exampleVerbs)
                (from: infinitive, to: quotedForm(_verb(infinitive), combo)),
            ],
          ),
        QuotingGuideExample(
          scene: quotingScenes.firstWhere((scene) => scene.type == type),
        ),
      ],
    );
  }

  /// [infinitive] quoted in the present.
  static QuotingGuideForm _quoted(String infinitive, QuoteType type) => (
        from: infinitive,
        to: quotedForm(
          _verb(infinitive),
          quoteCombos.firstWhere(
            (combo) => combo.type == type && combo.tense == QuoteTense.present,
          ),
        ),
      );

  static Dongsa _verb(String infinitive) =>
      dongsaBank.firstWhere((verb) => verb.infinitive == infinitive);
}
