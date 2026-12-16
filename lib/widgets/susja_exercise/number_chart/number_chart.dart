import 'package:material_ui/material_ui.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/widgets/shared/hd_page_header.dart';
import 'package:handrills/widgets/shared/hd_section_header.dart';
import 'package:handrills/widgets/susja_exercise/number_chart/native_number_chart.dart';
import 'package:handrills/widgets/susja_exercise/number_chart/sino_number_chart.dart';

/// Native and Sino-Korean numbers in one scrolling page, each section
/// collapsible.
class NumberChart extends StatefulWidget {
  const NumberChart({super.key});

  @override
  State<NumberChart> createState() => _NumberChartState();
}

class _NumberChartState extends State<NumberChart> {
  bool _nativeExpanded = true;
  bool _sinoExpanded = true;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
              child: HdPageHeader(title: HD.t('numberChart')),
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: HdSectionHeader(
                      title: HD.t('nativeNumbers'),
                      indicatorColor: colorScheme.primary,
                      expanded: _nativeExpanded,
                      onPressed: () {
                        setState(() => _nativeExpanded = !_nativeExpanded);
                      },
                    ),
                  ),
                  if (_nativeExpanded) const NativeNumberChart(),
                  SliverToBoxAdapter(
                    child: HdSectionHeader(
                      title: HD.t('sinoNumbers'),
                      indicatorColor: colorScheme.inverseSurface,
                      expanded: _sinoExpanded,
                      onPressed: () {
                        setState(() => _sinoExpanded = !_sinoExpanded);
                      },
                    ),
                  ),
                  if (_sinoExpanded) const SinoNumberChart(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
