import 'package:nrs_flutter_lib/cute/c_answer_attempt.dart';

class SiganExerciseState {
  final List<String> correctHours;
  String userHour = '';
  final List<String> correctMins;
  String userMin = '';
  final List<String> correctSecs;
  String userSec = '';
  final CAnswerAttempt attempt = CAnswerAttempt();
  final String hour;
  final String min;
  final String sec;

  SiganExerciseState({
    required this.hour,
    required this.min,
    required this.sec,
    required this.correctHours,
    required this.correctMins,
    required this.correctSecs,
  });

  CAnswerField get hourField =>
      (key: 'hour', value: userHour, correctValues: correctHours);
  CAnswerField get minuteField =>
      (key: 'minute', value: userMin, correctValues: correctMins);
  CAnswerField get secondField =>
      (key: 'second', value: userSec, correctValues: correctSecs);

  List<CAnswerField> get answerFields => [hourField, minuteField, secondField];

  bool get isAnswerComplete =>
      correctHours.contains(userHour) &&
      correctMins.contains(userMin) &&
      correctSecs.contains(userSec);

  void updateHour(String input) => userHour = input;

  void updateMin(String input) => userMin = input;

  void updateSec(String input) => userSec = input;
}
