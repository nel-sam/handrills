import 'package:handrills/constants.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/numbers.dart';
import 'package:handrills/state/susja/age/age_exercise_state.dart';

class AgeGenerator {
  static AgeExerciseState createExercise(int index) {
    HanNumber number = HD.getRandomNativeNumber(min: 1);

    // The spaced form is the standard spelling, and the one hints spell out.
    return AgeExerciseState(age: number.digit, correctAnswers: [
      '${number.alternate} 살',
      '${number.alternate}살',
    ]);
  }

  static int getMaxIndex() {
    return AGE_EXERCISE_COUNT - 1;
  }
}
