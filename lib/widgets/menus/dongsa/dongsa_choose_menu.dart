import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/lang_data/dongsa_group.dart';
import 'package:handrills/state/dongsa/dongsa_sessions.dart';
import 'package:handrills/state/dongsa/dongsa_study_store.dart';
import 'package:handrills/widgets/dongsa_exercise/dongsa_exercise.dart';
import 'package:handrills/widgets/menus/dongsa/dongsa_verb_row.dart';
import 'package:handrills/widgets/menus/menu_filter_chip.dart';
import 'package:material_ui/material_ui.dart';

/// Narrow the verbs down by group and progress, untick single verbs, then
/// start a session with what's left.
class DongsaChooseMenu extends StatefulWidget {
  const DongsaChooseMenu({super.key, required this.store});

  final DongsaStudyStore store;

  @override
  State<DongsaChooseMenu> createState() => _DongsaChooseMenuState();
}

class _DongsaChooseMenuState extends State<DongsaChooseMenu> {
  Set<DongsaGroup> _groups = DongsaGroup.values.toSet();
  DongsaStatusFilter _status = DongsaStatusFilter.all;

  /// Infinitives the learner unticked. Kept across filter changes, so a
  /// verb stays off when its group is toggled off and on again.
  final Set<String> _unticked = {};

  List<Dongsa> get _matching => dongsaMatching(
        widget.store,
        groups: _groups,
        status: _status,
      );

  void _reset() {
    setState(() {
      _groups = DongsaGroup.values.toSet();
      _status = DongsaStatusFilter.all;
      _unticked.clear();
    });
  }

  void _toggleGroup(DongsaGroup group, bool on) {
    setState(() {
      _groups = {..._groups};
      on ? _groups.add(group) : _groups.remove(group);
    });
  }

  Future<void> _start(List<Dongsa> verbs) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DongsaExercise(
          selectedVerbs: dongsaChosenSession(widget.store, verbs),
          store: widget.store,
        ),
      ),
    );
  }

  // Progress changes while a session started here is open; rebuild so the
  // dashes and the status filters are current on return.
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) => _buildPage(context),
      );

  Widget _buildPage(BuildContext context) {
    final matching = _matching;
    final selected =
        matching.where((verb) => !_unticked.contains(verb.infinitive)).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 12, 0),
              child: _buildHeader(context),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                children: [
                  _sectionLabel(context, HD.t('dongsa_groups')),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final group in DongsaGroup.values)
                        MenuFilterChip(
                          label: HD.t(group.labelKey),
                          selected: _groups.contains(group),
                          onSelected: (on) => _toggleGroup(group, on),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _sectionLabel(context, HD.t('dongsa_status')),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final status in DongsaStatusFilter.values)
                        MenuFilterChip(
                          label: HD.t(status.labelKey),
                          selected: _status == status,
                          onSelected: (_) => setState(() => _status = status),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _sectionLabel(
                    context,
                    HD.t('dongsa_verbs_match',
                        inserts: [matching.length.toString()]),
                  ),
                  const SizedBox(height: 8),
                  _buildVerbList(context, matching),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: selected.isEmpty ? null : () => _start(selected),
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(
                    HD.t('dongsa_start_with',
                        inserts: [selected.length.toString()]),
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back),
          color: colorScheme.onSurface,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            HD.t('dongsa_choose_verbs'),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w900,
                ),
          ),
        ),
        TextButton(onPressed: _reset, child: Text(HD.t('dongsa_reset'))),
      ],
    );
  }

  Widget _sectionLabel(BuildContext context, String text) {
    final theme = Theme.of(context);
    return Text(
      text.toUpperCase(),
      style: theme.textTheme.labelLarge?.copyWith(
        color: theme.colorScheme.primary,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _buildVerbList(BuildContext context, List<Dongsa> matching) {
    final colorScheme = Theme.of(context).colorScheme;
    if (matching.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          HD.t('dongsa_no_matching_verbs'),
          style: TextStyle(color: colorScheme.onSurfaceVariant),
        ),
      );
    }

    return Material(
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, verb) in matching.indexed) ...[
            if (i > 0) Divider(height: 1, color: colorScheme.outlineVariant),
            DongsaVerbRow(
              key: ValueKey('dongsa-row-${verb.infinitive}'),
              verb: verb,
              selected: !_unticked.contains(verb.infinitive),
              completedCount:
                  widget.store.completedPracticeCount(verb.infinitive),
              onChanged: (on) => setState(() {
                on
                    ? _unticked.remove(verb.infinitive)
                    : _unticked.add(verb.infinitive);
              }),
            ),
          ],
        ],
      ),
    );
  }
}
