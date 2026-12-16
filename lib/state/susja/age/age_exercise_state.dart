import 'package:nrs_flutter_lib/cute/c_answer_attempt.dart';

class AgeExerciseState {
  final int age;
  final List<String> correctAnswers;
  String userInput = '';
  final CAnswerAttempt attempt = CAnswerAttempt();

  static const answerKey = 'answer';

  AgeExerciseState({
    required this.age,
    required this.correctAnswers,
  });

  bool get isCorrect => correctAnswers.contains(userInput);

  void updateAge(String newVal) {
    userInput = newVal;
  }

  CAnswerField get answerField => (
        key: answerKey,
        value: userInput,
        correctValues: correctAnswers,
      );
}
