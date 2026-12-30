import 'package:handrills/hd_helpers.dart';
import 'package:material_ui/material_ui.dart';

/// Points down at the guide button in the button row, for learners who haven't
/// opened the quoting guide yet. Looks like the answer input's tip.
class QuotingGuideTip extends StatelessWidget {
  const QuotingGuideTip({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: Material(
          color: colorScheme.inverseSurface,
          elevation: 3,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    HD.t('quoting_guide_tip'),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onInverseSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_downward,
                  size: 20,
                  color: colorScheme.onInverseSurface,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
