import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/quoting/quote_type.dart';
import 'package:handrills/lang_data/quoting/quoting_forms.dart';
import 'package:handrills/state/quoting/quoting_study_store.dart';
import 'package:handrills/widgets/menus/quoting/quoting_combo_row.dart';
import 'package:handrills/widgets/menus/quoting/quoting_start_card.dart';
import 'package:handrills/widgets/quoting_exercise/quoting_exercise.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_spinner.dart';

/// Starts a quoting session and shows how each quote combination is going.
class QuotingMenu extends StatefulWidget {
  const QuotingMenu({super.key, this.store});

  /// Loaded from device storage when not given.
  final QuotingStudyStore? store;

  @override
  State<QuotingMenu> createState() => _QuotingMenuState();
}

class _QuotingMenuState extends State<QuotingMenu> {
  late final Future<QuotingStudyStore> _store;

  @override
  void initState() {
    super.initState();
    final store = widget.store;
    _store = store == null ? QuotingStudyStore.load() : Future.value(store);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
          child: Column(
            children: [
              _buildHeader(context),
              const SizedBox(height: 8),
              Expanded(
                child: FutureBuilder<QuotingStudyStore>(
                  future: _store,
                  builder: (context, snapshot) {
                    final store = snapshot.data;
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(HD.t('quoting_progress_error')),
                      );
                    }
                    if (store == null) {
                      return const Center(child: NSpinner());
                    }
                    return ListenableBuilder(
                      listenable: store,
                      builder: (context, _) => _buildContent(context, store),
                    );
                  },
                ),
              ),
            ],
          ),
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
            HD.t('quotingExercise'),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w900,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, QuotingStudyStore store) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        QuotingStartCard(
          sceneCount: QuotingExercise.itemCount,
          onStart: () => _startSession(context, store),
        ),
        const SizedBox(height: 20),
        Text(
          HD.t('quoting_endings'),
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        for (final combo in quoteCombos) ...[
          QuotingComboRow(
            key: ValueKey('quoting-combo-${quoteComboKey(combo)}'),
            pattern: quoteEndingPattern(combo),
            name: _comboName(combo),
            status: _statusText(store, combo),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  /// "Question · Past"; commands and proposals have no tense to show.
  String _comboName(QuoteCombo combo) {
    final type = HD.t(combo.type.labelKey);
    return switch (combo.type) {
      QuoteType.statement ||
      QuoteType.question =>
        '$type · ${HD.t(combo.tense.labelKey)}',
      QuoteType.command || QuoteType.proposal => type,
    };
  }

  String _statusText(QuotingStudyStore store, QuoteCombo combo) {
    final percent = store.percentCorrect(combo);
    if (percent != null) {
      return HD.t('counting_percent_correct', inserts: [percent.toString()]);
    }
    return HD.t(
      store.answerCount(combo) == 0 ? 'counting_new' : 'counting_just_started',
    );
  }

  Future<void> _startSession(BuildContext context, QuotingStudyStore store) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => QuotingExercise(store: store)),
    );
  }
}
