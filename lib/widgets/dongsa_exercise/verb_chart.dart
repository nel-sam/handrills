import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/lang_data/dongsa_forms.dart';
import 'package:handrills/widgets/dongsa_exercise/verb_chart_row.dart';
import 'package:handrills/widgets/shared/hd_hero_card.dart';
import 'package:material_ui/material_ui.dart';

class VerbChart extends StatelessWidget {
  const VerbChart({super.key, required this.dongsa});

  final Dongsa dongsa;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final forms = dongsaForms(dongsa);
    String answerFor(String tense, {required bool isPositive}) => forms
        .firstWhere(
            (form) => form.tenseKey == tense && form.isPositive == isPositive)
        .answer;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        toolbarHeight: 72,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          color: theme.colorScheme.onSurface,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        titleSpacing: 0,
        title: Text(
          HD.t('verbChart'),
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          HdHeroCard(
            child: SizedBox(
              height: 108,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dongsa.infinitive,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: theme.colorScheme.inversePrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    dongsa.translation,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onInverseSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          for (final tense in dongsaTenseKeys) ...[
            const SizedBox(height: 16),
            VerbChartRow(
              label: HD.t(tense),
              positive: answerFor(tense, isPositive: true),
              negative: answerFor(tense, isPositive: false),
            ),
          ],
        ],
      ),
    );
  }
}
