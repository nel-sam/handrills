import 'package:material_ui/material_ui.dart';
import 'package:handrills/hd_themes.dart';
import 'package:handrills/widgets/shared/hd_reward_check_badge.dart';

class DongsaAnswerCell extends StatelessWidget {
  const DongsaAnswerCell({
    super.key,
    required this.answer,
    required this.isSolved,
    required this.isHinted,
    required this.isSelected,
    required this.reduceMotion,
    required this.onTap,
  });

  final String answer;
  final bool isSolved;
  final bool isHinted;
  final bool isSelected;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeColors = theme.extension<HandrillsThemeColors>();
    final correctColor = isHinted
        ? themeColors?.hintedCorrect ?? colorScheme.secondary
        : colorScheme.tertiary;
    final cellColor = isSolved
        ? isHinted
            ? colorScheme.secondaryContainer
            : colorScheme.tertiaryContainer
        : colorScheme.surfaceContainerLow;
    final borderColor = isSolved
        ? correctColor
        : isSelected
            ? colorScheme.secondary
            : colorScheme.outlineVariant;
    final textColor = isSolved
        ? isHinted
            ? correctColor
            : colorScheme.onTertiaryContainer
        // The "?" placeholder.
        : colorScheme.onSurface.withValues(alpha: 0.5);

    return SizedBox(
      height: 44,
      child: Material(
        color: cellColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: borderColor,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                // Long answers like 시작 안 할 거야 shrink instead of cutting off.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    isSolved ? answer : '?',
                    maxLines: 1,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              if (isSolved)
                Positioned(
                  top: -5,
                  right: -5,
                  child: HdRewardCheckBadge(
                    size: 18,
                    reduceMotion: reduceMotion,
                    usedHint: isHinted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
