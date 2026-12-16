import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/state/dongsa/dongsa_sessions.dart';
import 'package:handrills/state/dongsa/dongsa_study_store.dart';
import 'package:handrills/widgets/dongsa_exercise/dongsa_exercise.dart';
import 'package:handrills/widgets/menus/dongsa/dongsa_choose_card.dart';
import 'package:handrills/widgets/menus/dongsa/dongsa_choose_menu.dart';
import 'package:handrills/widgets/menus/dongsa/dongsa_progress_card.dart';
import 'package:handrills/widgets/menus/dongsa/dongsa_session_card.dart';
import 'package:handrills/widgets/menus/menu_page_header.dart';
import 'package:material_ui/material_ui.dart';

/// Verbs home: a ready-made session, overall progress and the verb chooser.
class DongsaMenu extends StatefulWidget {
  const DongsaMenu({super.key, this.store});

  /// Loaded from preferences when null.
  final DongsaStudyStore? store;

  @override
  State<DongsaMenu> createState() => _DongsaMenuState();
}

class _DongsaMenuState extends State<DongsaMenu> {
  late Future<DongsaStudyStore> _storeFuture = _loadStore();

  /// Picked once per visit, and again after a session, so the preview doesn't
  /// reshuffle on every progress change.
  List<Dongsa>? _session;

  Future<DongsaStudyStore> _loadStore() => widget.store == null
      ? DongsaStudyStore.load()
      : Future.value(widget.store);

  Future<void> _open(DongsaStudyStore store, Widget page) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
    if (mounted) setState(() => _session = dongsaTodaysSession(store));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DongsaStudyStore>(
      future: _storeFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) return _buildError();
        final store = snapshot.data;
        if (store == null) {
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(semanticsLabel: HD.t('loading')),
            ),
          );
        }
        return ListenableBuilder(
          listenable: store,
          builder: (context, _) => _buildPage(store),
        );
      },
    );
  }

  Widget _buildPage(DongsaStudyStore store) {
    final session = _session ??= dongsaTodaysSession(store);
    final statuses = [
      for (final verb in dongsaBank) store.statusFor(verb.infinitive),
    ];
    int countOf(DongsaProgressStatus status) =>
        statuses.where((s) => s == status).length;
    final reviewCount = session
        .where((verb) =>
            store.statusFor(verb.infinitive) != DongsaProgressStatus.newVerb)
        .length;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MenuPageHeader(title: HD.t('verbs')),
              const SizedBox(height: 22),
              DongsaSessionCard(
                verbs: session,
                reviewCount: reviewCount,
                onStart: session.isEmpty
                    ? null
                    : () => _open(
                          store,
                          DongsaExercise(
                            verbShuffle: false,
                            selectedVerbs: session,
                            store: store,
                          ),
                        ),
              ),
              const SizedBox(height: 14),
              DongsaProgressCard(
                mastered: countOf(DongsaProgressStatus.mastered),
                learning: countOf(DongsaProgressStatus.learning),
                newCount: countOf(DongsaProgressStatus.newVerb),
              ),
              const SizedBox(height: 14),
              DongsaChooseCard(
                onTap: () => _open(store, DongsaChooseMenu(store: store)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError() {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  HD.t('dongsa_progress_load_error'),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => setState(() => _storeFuture = _loadStore()),
                  child: Text(HD.t('retry')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
