import 'package:material_ui/material_ui.dart';
import 'package:handrills/hd_themes.dart';
import 'package:nrs_flutter_lib/widgets/n_reward_check_badge.dart';

/// Applies handrills correct-answer colors to the shared reward badge.
class HdRewardCheckBadge extends StatelessWidget {
  const HdRewardCheckBadge({
    super.key,
    required this.size,
    required this.reduceMotion,
    this.usedHint = false,
    this.startDelay = Duration.zero,
  });

  final double size;
  final bool reduceMotion;
  final bool usedHint;
  final Duration startDelay;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final handrillsColors = Theme.of(context).extension<HandrillsThemeColors>();
    final badgeColor = usedHint
        ? handrillsColors?.hintedCorrect ?? colorScheme.secondary
        : colorScheme.tertiary;
    final checkColor = usedHint
        ? handrillsColors?.onHintedCorrect ?? colorScheme.onSecondary
        : colorScheme.onTertiary;

    return NRewardCheckBadge(
      size: size,
      reduceMotion: reduceMotion,
      startDelay: startDelay,
      badgeColor: badgeColor,
      checkColor: checkColor,
    );
  }
}
