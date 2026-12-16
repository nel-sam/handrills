import 'package:material_ui/material_ui.dart';

/// One segment per question of the session, filled up to the one on screen.
class HdSessionProgress extends StatelessWidget {
  const HdSessionProgress({
    super.key,
    required this.currentIndex,
    required this.total,
    this.segmentKeyPrefix = 'progress',
  });

  /// 0-based index of the question on screen.
  final int currentIndex;
  final int total;

  /// Segment keys are `'$segmentKeyPrefix-$index'`, for tests.
  final String segmentKeyPrefix;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (var index = 0; index < total; index++)
          Expanded(
            child: Container(
              key: ValueKey('$segmentKeyPrefix-$index'),
              height: 8,
              margin: EdgeInsets.only(right: index == total - 1 ? 0 : 4),
              decoration: BoxDecoration(
                color: index <= currentIndex
                    ? colors.secondary
                    : colors.outlineVariant,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
      ],
    );
  }
}
