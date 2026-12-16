import 'package:handrills/hd_helpers.dart';
import 'package:handrills/widgets/susja_exercise/number_chart/number_block.dart';
import 'package:material_ui/material_ui.dart';

/// Sino-Korean numbers 0 to 100.
class SinoNumberChart extends StatelessWidget {
  const SinoNumberChart({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
          childAspectRatio: 1,
        ),
        itemCount: 101,
        itemBuilder: (context, index) {
          final number = HD.getSinoNumber(index);
          return NumberBlock(
            digit: number.digit,
            written: number.written,
            tileColor: colorScheme.inverseSurface,
            digitColor: colorScheme.inversePrimary,
            textColor: colorScheme.onInverseSurface,
          );
        },
      ),
    );
  }
}
