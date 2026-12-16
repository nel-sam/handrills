import 'package:material_ui/material_ui.dart';

/// Top row of an exercise screen: back button, [title] and an
/// "[current] / [total]" pill.
class HdExerciseHeader extends StatelessWidget {
  const HdExerciseHeader({
    super.key,
    required this.title,
    required this.current,
    required this.total,
  });

  final String title;

  /// 1-based number of the question on screen.
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back),
          constraints: const BoxConstraints.tightFor(width: 40, height: 48),
          padding: EdgeInsets.zero,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            border: Border.all(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(
            '$current / $total',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}
