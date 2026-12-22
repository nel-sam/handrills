import 'package:nrs_flutter_lib/widgets/n_spinner.dart';
import 'package:material_ui/material_ui.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/state/dongsa/dongsa_exercise_state.dart';
import 'package:handrills/state/dongsa/dongsa_study_store.dart';
import 'package:handrills/state/enums.dart';
import 'package:handrills/state/exercise_nav_notifier.dart';
import 'package:handrills/widgets/dongsa_exercise/dongsa_exercise_state_area.dart';
import 'package:handrills/widgets/dongsa_exercise/verb_chart.dart';
import 'package:handrills/widgets/shared/hd_chart_button.dart';
import 'package:nrs_flutter_lib/widgets/n_tap_to_answer.dart';
import 'package:handrills/state/study/study_tuning.dart';
import 'package:nrs_flutter_lib/study/study_mix.dart';
import 'package:provider/provider.dart';

class DongsaExercise extends StatefulWidget {
  const DongsaExercise({
    super.key,
    required this.selectedVerbs,
    this.store,
  });

  final List<Dongsa> selectedVerbs;
  final DongsaStudyStore? store;

  @override
  State<DongsaExercise> createState() => _DongsaExerciseState();
}

class _DongsaExerciseState extends State<DongsaExercise> {
  /// Read once, so tuning that arrives mid-session waits for the next one.
  final StudyMix _mix = studyMixFor(StudyExercise.dongsa);

  late Future<DongsaStudyStore> _studyStoreFuture;

  @override
  void initState() {
    super.initState();
    final store = widget.store;
    _studyStoreFuture =
        store == null ? DongsaStudyStore.load() : Future.value(store);
  }

  void _retryLoadingProgress() {
    setState(() => _studyStoreFuture = DongsaStudyStore.load());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DongsaStudyStore>(
      future: _studyStoreFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) return _buildLoadError(context);
        final store = snapshot.data;
        if (store == null) {
          return Scaffold(
            body: const Center(child: NSpinner()),
          );
        }

        return ChangeNotifierProvider<ExerciseNavNotifier>(
          create: (_) => ExerciseNavNotifier(
            exerciseType: ExerciseType.Dongsa,
            selectedVerbs: widget.selectedVerbs,
          ),
          child: Builder(
            builder: (exerciseContext) => Scaffold(
              // A tap on the verb or question opens the answer. Around the
              // whole session, so the tip on where to type shows only on the
              // first verb.
              body: NTapToAnswer(
                child: SafeArea(
                  child: Consumer<ExerciseNavNotifier>(
                    builder: (context, navNotifier, child) {
                      final DongsaExerciseState state = navNotifier.getActive();
                      final infinitive = state.dongsa.infinitive;
                      return DongsaExerciseStateArea(
                        key: ValueKey(infinitive),
                        state: state,
                        current: navNotifier.currentIndex + 1,
                        total: navNotifier.itemCount,
                        masteryCount: store.completedPracticeCount(infinitive),
                        isLastVerb: navNotifier.isLast,
                        onResult: (result) =>
                            store.recordResult(infinitive, result, mix: _mix),
                        onPrevious: navNotifier.setPrevious,
                        onNextVerb: () {
                          if (navNotifier.isLast) {
                            Navigator.of(exerciseContext).maybePop();
                          } else {
                            navNotifier.setNext();
                          }
                        },
                      );
                    },
                  ),
                ),
              ),
              persistentFooterAlignment: AlignmentDirectional.center,
              // The chart gives the input room while the keyboard is open.
              // This context is above the Scaffold, so its MediaQuery still
              // includes the keyboard.
              persistentFooterButtons:
                  MediaQuery.viewInsetsOf(exerciseContext).bottom > 0
                      ? null
                      : [
                          HdChartButton(
                            text: HD.t('verbChart'),
                            chart: (_) {
                              final DongsaExerciseState state = exerciseContext
                                  .read<ExerciseNavNotifier>()
                                  .getActive();
                              return VerbChart(dongsa: state.dongsa);
                            },
                          ),
                        ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadError(BuildContext context) {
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
                  onPressed: _retryLoadingProgress,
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
