import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/state/dongsa/dongsa_exercise_state.dart';

class DongsaGenerator {
  late List<Dongsa> bank;

  /// [selectedVerbs] in session order, as the study selector put them.
  DongsaGenerator(List<Dongsa> selectedVerbs) {
    bank = [...selectedVerbs];
  }

  createExercise(int index) {
    return DongsaExerciseState(dongsa: bank[index]);
  }
}
