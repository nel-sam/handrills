import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/widgets/dongsa_exercise/verb_chart.dart';
import 'package:handrills/widgets/shared/hd_page_header.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_reference_search_page.dart';

/// Every verb in Korean alphabetical order, with a search by verb or meaning.
/// Each opens its chart.
class VerbReferencePage extends StatelessWidget {
  const VerbReferencePage({super.key});

  @override
  Widget build(BuildContext context) {
    final verbs = [...dongsaBank]
      ..sort((a, b) => a.infinitive.compareTo(b.infinitive));
    return NReferenceSearchPage(
      header: HdPageHeader(title: HD.t('verbCharts')),
      searchHint: HD.t('searchVerbs'),
      noResultsText: HD.t('noVerbsFound'),
      entries: [
        for (final verb in verbs)
          NReferenceEntry(
            title: verb.infinitive,
            label: verb.translation,
            searchTerms: [verb.infinitive, verb.translation],
            page: (_) => VerbChart(dongsa: verb),
          ),
      ],
    );
  }
}
