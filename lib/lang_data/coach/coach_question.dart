import 'dart:convert';

/// Marks the gap in a coach question's sentence.
const questionBlank = '___';

/// The "I don't know" choice, as the API expects it.
const unknownChoice = 'unknown';

/// One multiple-choice question of the Coach's level check.
class CoachQuestion {
  const CoachQuestion({
    required this.question,
    required this.correctAnswerIndex,
    required this.choices,
    required this.testedAbilities,
    this.hasUnknownChoice = false,
  });

  /// The sentence, with [questionBlank] where the answer goes.
  final String question;
  final int correctAnswerIndex;
  final List<String> choices;
  final List<String> testedAbilities;

  /// Whether the last choice is "I don't know" rather than a word.
  final bool hasUnknownChoice;

  factory CoachQuestion.fromJson(Map<String, dynamic> json) => CoachQuestion(
        question: json['question'] as String,
        correctAnswerIndex: json['correct-answer-index'] as int,
        choices: (json['choices'] as List<dynamic>).cast<String>(),
        testedAbilities:
            (json['tested-abilities'] as List<dynamic>).cast<String>(),
      );

  /// This question with "I don't know" added as its last choice.
  CoachQuestion withUnknownChoice() => CoachQuestion(
        question: question,
        correctAnswerIndex: correctAnswerIndex,
        choices: [...choices, unknownChoice],
        testedAbilities: testedAbilities,
        hasUnknownChoice: true,
      );

  /// "I don't know": a choice that isn't a word to put in the sentence.
  bool isUnknownChoice(int index) =>
      hasUnknownChoice && index == choices.length - 1;

  /// The sentence around the blank: the text before it and after it.
  (String before, String after) get parts {
    final index = question.indexOf(questionBlank);
    if (index < 0) return (question, '');
    return (
      question.substring(0, index),
      question.substring(index + questionBlank.length),
    );
  }

  /// The sentence with the choice at [choiceIndex] in place of the blank,
  /// or with the blank while nothing, or "I don't know", is selected.
  String sentenceWith(int? choiceIndex) {
    if (choiceIndex == null || isUnknownChoice(choiceIndex)) return question;
    final (before, after) = parts;
    return '$before${choices[choiceIndex]}$after';
  }
}

List<CoachQuestion> parseCoachQuestions(String json) => [
      for (final item in jsonDecode(json) as List<dynamic>)
        CoachQuestion.fromJson(item as Map<String, dynamic>),
    ];
