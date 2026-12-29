import 'package:material_ui/material_ui.dart';

typedef QuotingGuideForm = ({String from, String to});

/// Words next to their quoted forms, "가다 → 간다고", under an optional
/// [label] such as "Present  -(ㄴ/는)다고".
class QuotingGuideForms extends StatelessWidget {
  const QuotingGuideForms({super.key, this.label, required this.forms});

  final String? label;
  final List<QuotingGuideForm> forms;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final label = this.label;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
        ],
        Wrap(
          spacing: 18,
          runSpacing: 4,
          children: [
            for (final form in forms)
              Text.rich(
                TextSpan(
                  text: '${form.from} → ',
                  children: [
                    TextSpan(
                      text: form.to,
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurface,
                  fontSize: 17,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
