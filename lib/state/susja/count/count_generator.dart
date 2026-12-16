import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/numbers.dart';
import 'package:handrills/state/susja/count/count_category.dart';
import 'package:handrills/state/susja/count/count_exercise_state.dart';
import 'package:nrs_flutter_lib/nrs_flutter_lib.dart';

class CountGenerator {
  /// A question from a random one of [categories].
  static CountExerciseState createRandomExercise(
    Iterable<CountCategory> categories,
  ) {
    final options = categories.toList();
    if (options.isEmpty) {
      throw ArgumentError.value(categories, 'categories', 'Must not be empty.');
    }
    return createExercise(
      options[Nrs.getRandomNumber(min: 0, max: options.length)],
    );
  }

  static CountExerciseState createExercise(CountCategory category) {
    // getRandomNumber's max is exclusive.
    final count = Nrs.getRandomNumber(min: 1, max: category.maxCount + 1);
    return CountExerciseState(
      category: category,
      count: count,
      correctAnswers: answersFor(category, count),
    );
  }

  /// Native counts take the short forms before a counter (한 명, 스무 명).
  /// The spaced form is the standard spelling, and the one hints spell out.
  static List<String> answersFor(CountCategory category, int count) {
    final number = category.isSino
        ? HD.getSinoNumber(count).written
        : nativeNumberBank[count].alternate;
    return ['$number ${category.counter}', '$number${category.counter}'];
  }
}
