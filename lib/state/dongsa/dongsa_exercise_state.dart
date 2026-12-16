import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/lang_data/dongsa_forms.dart';
import 'package:nrs_flutter_lib/cute/c_answer_attempt.dart';

class DongsaExerciseState {
  DongsaExerciseState({required this.dongsa})
      : forms = dongsaForms(dongsa),
        activeFormKey = 'present_positive';

  final Dongsa dongsa;
  final List<DongsaForm> forms;
  final Map<String, String> userInput = {};
  final CAnswerAttempt attempt = CAnswerAttempt();
  String activeFormKey;

  String getUserInput(String key) => userInput[key] ?? '';

  void updateUserInput(String key, String newValue) {
    userInput[key] = newValue;
  }

  List<String> correctValues(DongsaForm form) => dongsaCorrectValues(form);

  CAnswerField answerField(DongsaForm form) => (
        key: form.key,
        value: getUserInput(form.key),
        correctValues: correctValues(form),
      );

  List<CAnswerField> get answerFields => forms.map(answerField).toList();
}
