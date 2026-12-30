import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/state/guidance_flags.dart';
import 'package:handrills/widgets/quoting_guide/quoting_guide.dart';
import 'package:handrills/widgets/reference_guides/verb_reference_page.dart';
import 'package:handrills/widgets/shared/hd_page_header.dart';
import 'package:handrills/widgets/susja_exercise/number_chart/number_chart.dart';
import 'package:nrs_flutter_lib/widgets/n_reference_row_card.dart';

/// Every guide and chart in one place, to look something up without starting
/// an exercise.
class ReferenceGuidesPage extends StatelessWidget {
  const ReferenceGuidesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final rows = [
      NReferenceRowCard(
        icon: Icons.swap_horiz,
        title: HD.t('verbCharts'),
        label: '동사',
        onTap: () => _open(context, const VerbReferencePage()),
      ),
      NReferenceRowCard(
        icon: Icons.pin_outlined,
        title: HD.t('numberChart'),
        label: '숫자',
        onTap: () => _open(context, const NumberChart()),
      ),
      NReferenceRowCard(
        icon: Icons.format_quote,
        title: HD.t('quoting_guide'),
        label: '인용',
        onTap: () {
          // The quoting exercise stops pointing at a guide that was found here.
          unawaited(GuidanceFlags.markQuotingGuideOpened());
          _open(context, const QuotingGuide());
        },
      ),
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
              child: HdPageHeader(title: HD.t('referenceGuides')),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                itemCount: rows.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, index) => rows[index],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
}
