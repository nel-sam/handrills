import 'package:handrills/hd_helpers.dart';
import 'package:material_ui/material_ui.dart';

/// One tense of the verb chart: its positive and negative forms side by side.
class VerbChartRow extends StatelessWidget {
  const VerbChartRow({
    super.key,
    required this.label,
    required this.positive,
    required this.negative,
  });

  final String label;
  final String positive;
  final String negative;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 16, 2),
            child: Text(
              label,
              style: TextStyle(
                color: colorScheme.primary,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _conjugation(colorScheme, 'positive', positive),
                ),
                Container(
                  width: 1,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  color: colorScheme.outlineVariant,
                ),
                Expanded(
                  child: _conjugation(colorScheme, 'negative', negative),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _conjugation(ColorScheme colorScheme, String labelKey, String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            HD.t(labelKey).toUpperCase(),
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            text,
            style: TextStyle(
              color: colorScheme.primary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
