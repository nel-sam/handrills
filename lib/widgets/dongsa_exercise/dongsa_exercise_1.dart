import 'package:material_ui/material_ui.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/state/dongsa/dongsa_notifier.dart';
import 'package:handrills/state/enums.dart';
import 'package:handrills/state/exercise_nav_notifier.dart';
import 'package:handrills/widgets/dongsa_exercise/dongsa_exercise_state_area.dart';
import 'package:handrills/widgets/dongsa_exercise/verb_chart.dart';
import 'package:handrills/widgets/shared/hd_chart_button.dart';
import 'package:handrills/widgets/shared/nav_header_wrapper.dart';
import 'package:nrs_flutter_lib/nrs_flutter_lib.dart';
import 'package:provider/provider.dart';

class DongsaExerciseLevel1 extends StatelessWidget {
  final bool verbShuffle;
  final List<Dongsa> selectedVerbs;

  DongsaExerciseLevel1(
      {required this.verbShuffle, required this.selectedVerbs});

  @override
  Widget build(BuildContext context) {
    ExerciseNavNotifier nav = ExerciseNavNotifier(
        exerciseType: ExerciseType.Dongsa,
        shuffle: verbShuffle,
        selectedVerbs: selectedVerbs);
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        appBar: Nrs.NrsAppBar(title: '${HD.t('verbs')} (반말)', context: context),
        body: Center(
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ChangeNotifierProvider<ExerciseNavNotifier>(
                      create: (context) => ExerciseNavNotifier(
                          exerciseType: ExerciseType.Dongsa,
                          shuffle: verbShuffle,
                          selectedVerbs: selectedVerbs),
                      child: Consumer<ExerciseNavNotifier>(
                        builder: (context, navNotifier, child) {
                          nav = navNotifier;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              NavHeaderWrapper(navNotifier: navNotifier),
                              ChangeNotifierProvider<DongsaNotifier>(
                                create: (context) =>
                                    DongsaNotifier(navNotifier.getActive),
                                child: Consumer<DongsaNotifier>(
                                  builder: (context, dongsaNotifier, child) {
                                    return DongsaExerciseStateArea(
                                        state: dongsaNotifier.getActive());
                                  },
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        persistentFooterAlignment: AlignmentDirectional.center,
        // The chart gives the input room while the keyboard is open.
        persistentFooterButtons: MediaQuery.viewInsetsOf(context).bottom > 0
            ? null
            : [
                HdChartButton(
                  text: HD.t('verbChart'),
                  chart: (_) => VerbChart(dongsa: nav.getActive().dongsa),
                ),
              ],
      ),
    );
  }
}
