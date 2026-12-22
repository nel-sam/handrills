import 'package:handrills/lang_data/quoting/quoting_scene.dart';
import 'package:nrs_flutter_lib/widgets/n_answer_attempt.dart';

class QuotingExerciseState {
  QuotingExerciseState({required this.scene})
      : correctAnswers = scene.correctValues;

  final QuotingScene scene;
  final List<String> correctAnswers;
  String userInput = '';
  final NAnswerAttempt attempt = NAnswerAttempt();

  /// Whether this question's result went into its combination's % correct.
  /// Each question counts once, at completion or when first left unfinished.
  bool resultRecorded = false;

  static const answerKey = 'answer';

  bool get isCorrect => correctAnswers.contains(userInput);

  NAnswerField get answerField =>
      (key: answerKey, value: userInput, correctValues: correctAnswers);
}
