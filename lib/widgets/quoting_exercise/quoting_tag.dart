import 'package:handrills/lang_data/quoting/quote_type.dart';
import 'package:material_ui/material_ui.dart';

/// A small label above the scene: what kind of sentence it is, or its time.
class QuotingTag extends StatelessWidget {
  const QuotingTag({
    super.key,
    required this.icon,
    required this.label,
    this.isBold = false,
  });

  final IconData icon;
  final String label;

  /// Primary colors instead of the soft secondary ones.
  final bool isBold;

  static IconData typeIcon(QuoteType type) => switch (type) {
        QuoteType.statement => Icons.chat_bubble_outline,
        QuoteType.question => Icons.help_outline,
        QuoteType.command => Icons.campaign_outlined,
        QuoteType.proposal => Icons.group_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final background =
        isBold ? colorScheme.primary : colorScheme.secondaryContainer;
    final foreground =
        isBold ? colorScheme.onPrimary : colorScheme.onSecondaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Text(
            label.toUpperCase(),
            style: theme.textTheme.labelMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}
