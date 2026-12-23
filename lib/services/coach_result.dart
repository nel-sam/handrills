import 'package:handrills/lang_data/coach/coach_question.dart';

/// One answered question, serialized as an item of the `Results` array
/// sent to `POST /api/coach/analyze`.
class CoachAnswer {
  const CoachAnswer({
    required this.question,
    required this.correctAnswer,
    required this.givenAnswer,
  });

  final String question;
  final String correctAnswer;
  final String givenAnswer;

  /// The answer given by picking the choice at [choiceIndex]. "I don't know"
  /// is sent as [unknownChoice].
  factory CoachAnswer.fromChoice(CoachQuestion question, int choiceIndex) =>
      CoachAnswer(
        question: question.sentenceWith(choiceIndex),
        correctAnswer: question.choices[question.correctAnswerIndex],
        givenAnswer: question.choices[choiceIndex],
      );

  bool get isCorrect => givenAnswer == correctAnswer;

  Map<String, dynamic> toJson() => {
        'Question': question,
        'CorrectAnswer': correctAnswer,
        'GivenAnswer': givenAnswer,
      };
}

/// Response body of `POST /api/coach/analyze`.
class CoachFeedback {
  const CoachFeedback({required this.feedback});

  final String feedback;

  factory CoachFeedback.fromJson(Map<String, dynamic> json) {
    final feedback = json['feedback'];
    if (feedback is! String) {
      throw FormatException(
        'Expected "feedback" to be a string, got: $feedback',
      );
    }
    return CoachFeedback(feedback: feedback);
  }
}
