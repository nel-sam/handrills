import 'package:handrills/state/susja/count/count_category.dart';
import 'package:nrs_flutter_lib/widgets/n_answer_attempt.dart';

class CountExerciseState {
  final CountCategory category;
  final int count;
  final List<String> correctAnswers;
  String userInput = '';
  final NAnswerAttempt attempt = NAnswerAttempt();

  /// Whether this question's result went into the category's % correct.
  /// Each question counts once, at completion or when first left unfinished.
  bool resultRecorded = false;

  static const answerKey = 'answer';

  CountExerciseState({
    required this.category,
    required this.count,
    required this.correctAnswers,
  });

  bool get isCorrect => correctAnswers.contains(userInput);

  NAnswerField get answerField =>
      (key: answerKey, value: userInput, correctValues: correctAnswers);

  void updateCount(String value) {
    userInput = value;
  }
}
