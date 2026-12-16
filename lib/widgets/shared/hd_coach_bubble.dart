import 'package:handrills/hd_helpers.dart';
import 'package:handrills/widgets/shared/hd_coach_tip_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// The coach's instruction for the question: avatar, [text] in a speech
/// bubble, and an info button when [onInfo] is given.
class HdCoachBubble extends StatelessWidget {
  const HdCoachBubble({
    super.key,
    required this.text,
    this.onInfo,
  });

  final String text;

  /// Opens the coach tip.
  final VoidCallback? onInfo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final onInfo = this.onInfo;
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.primary,
            shape: BoxShape.circle,
          ),
          child: Text(
            hdCoachAvatar,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.onPrimary,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        if (onInfo != null) ...[
          const SizedBox(width: 8),
          IconButton(
            onPressed: onInfo,
            tooltip: HD.t('information'),
            icon: const Icon(Icons.info_outline),
            style: IconButton.styleFrom(
              backgroundColor: colors.primaryContainer,
              foregroundColor: colors.onPrimaryContainer,
            ),
          ),
        ],
      ],
    );
  }
}
