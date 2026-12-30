import 'package:material_ui/material_ui.dart';

/// One topic of the quoting guide: its [header], what to know about it, and
/// the examples in [children].
class QuotingGuideCard extends StatelessWidget {
  const QuotingGuideCard({
    super.key,
    required this.header,
    required this.body,
    this.children = const [],
  });

  final Widget header;
  final String body;
  final List<Widget> children;

  /// The hyphen of an ending such as -라고.
  static final _endingHyphen = RegExp('-(?=[(ㄱ-ㅎ가-힣])');

  /// [text] with a word joiner after the hyphen of each ending, which keeps a
  /// line from breaking there.
  static String withWholeEndings(String text) =>
      text.replaceAll(_endingHyphen, '-\u2060');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header,
          const SizedBox(height: 10),
          Text(
            withWholeEndings(body),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface,
              fontSize: 15,
              height: 1.45,
            ),
          ),
          for (final child in children) ...[const SizedBox(height: 12), child],
        ],
      ),
    );
  }
}
