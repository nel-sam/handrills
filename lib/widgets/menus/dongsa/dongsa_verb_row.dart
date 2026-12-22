import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/state/dongsa/dongsa_study_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_mastery_dashes.dart';

/// A selectable verb: checkbox, verb, meaning, group and mastery.
class DongsaVerbRow extends StatelessWidget {
  const DongsaVerbRow({
    super.key,
    required this.verb,
    required this.selected,
    required this.completedCount,
    required this.onChanged,
  });

  final Dongsa verb;
  final bool selected;
  final int completedCount;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      // Selected rows take the page tint so they stand out from the card.
      color: selected ? colorScheme.surface : colorScheme.surfaceContainerLow,
      child: InkWell(
        onTap: () => onChanged(!selected),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 4, 16, 4),
          child: Row(
            children: [
              Checkbox(
                value: selected,
                shape: const CircleBorder(),
                onChanged: (value) => onChanged(value ?? false),
              ),
              const SizedBox(width: 4),
              SizedBox(
                width: 92,
                child: Text(
                  verb.infinitive,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      verb.translation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      HD.t(verb.group.labelKey),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              NMasteryDashes(
                completedCount: completedCount,
                total: DongsaStudyStore.masteryThreshold,
                segmentWidth: 10,
                segmentHeight: 5,
                radius: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
