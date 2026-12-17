import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/lang_data/coach/coach_question.dart';
import 'package:handrills/services/coach_result.dart';
import 'package:handrills/widgets/coach/coach.dart';

void main() {
  const question = CoachQuestion(
    question: '커피___ 차를 마셔요.',
    correctAnswerIndex: 0,
    choices: ['하고', '를', '에'],
    testedAbilities: ['and-particle'],
  );
  final withUnknown = question.withUnknownChoice();

  group('sentence', () {
    test('keeps the blank when nothing is selected', () {
      expect(withUnknown.sentenceWith(null), '커피___ 차를 마셔요.');
    });

    test('keeps the blank for "I don\'t know"', () {
      expect(withUnknown.isUnknownChoice(3), isTrue);
      expect(withUnknown.sentenceWith(3), '커피___ 차를 마셔요.');
    });

    test('fills in the selected choice, every time from scratch', () {
      for (final (choice, sentence) in [
        (1, '커피를 차를 마셔요.'),
        (0, '커피하고 차를 마셔요.'),
        (2, '커피에 차를 마셔요.'),
        (3, '커피___ 차를 마셔요.'),
        (0, '커피하고 차를 마셔요.'),
      ]) {
        expect(withUnknown.sentenceWith(choice), sentence);
      }
    });

    test('splits around a blank at the start or end', () {
      const start = CoachQuestion(
        question: '___ 가요.',
        correctAnswerIndex: 0,
        choices: ['학교에'],
        testedAbilities: [],
      );
      expect(start.parts, ('', ' 가요.'));
      expect(start.sentenceWith(0), '학교에 가요.');
    });
  });

  group('answers', () {
    test('send the filled sentence with the right and the given answer', () {
      final answer = CoachAnswer.fromChoice(withUnknown, 1);
      expect(answer.toJson(), {
        'Question': '커피를 차를 마셔요.',
        'CorrectAnswer': '하고',
        'GivenAnswer': '를',
      });
      expect(answer.isCorrect, isFalse);
      expect(CoachAnswer.fromChoice(withUnknown, 0).isCorrect, isTrue);
    });

    test('"I don\'t know" is sent as unknown and is never correct', () {
      final answer = CoachAnswer.fromChoice(withUnknown, 3);
      expect(answer.question, '커피___ 차를 마셔요.');
      expect(answer.givenAnswer, unknownChoice);
      expect(answer.isCorrect, isFalse);
    });
  });

  test('every bundled question is well formed', () {
    final bank =
        parseCoachQuestions(File(Coach.questionAsset).readAsStringSync());
    expect(bank.length, 100);
    expect(bank.map((q) => q.question).toSet().length, bank.length);
    for (final q in bank) {
      expect(questionBlank.allMatches(q.question).length, 1,
          reason: q.question);
      // The API expects 6 choices with "unknown" last, added by the Coach.
      expect(q.choices.length, 5, reason: q.question);
      expect(q.choices.toSet().length, 5, reason: q.question);
      expect(q.correctAnswerIndex, inInclusiveRange(0, 4), reason: q.question);
      expect(q.testedAbilities, isNotEmpty, reason: q.question);
      expect(q.withUnknownChoice().choices.last, unknownChoice);
    }
  });
}
