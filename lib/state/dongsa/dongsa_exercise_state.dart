import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/lang_data/dongsa_forms.dart';
import 'package:nrs_flutter_lib/widgets/n_answer_attempt.dart';

class DongsaExerciseState {
  DongsaExerciseState({required this.dongsa})
      : forms = dongsaForms(dongsa),
        activeFormKey = 'present_positive';

  final Dongsa dongsa;
  final List<DongsaForm> forms;
  final Map<String, String> userInput = {};
  final NAnswerAttempt attempt = NAnswerAttempt();
  String activeFormKey;

  String getUserInput(String key) => userInput[key] ?? '';

  void updateUserInput(String key, String newValue) {
    userInput[key] = newValue;
  }

  List<String> correctValues(DongsaForm form) => dongsaCorrectValues(form);

  NAnswerField answerField(DongsaForm form) => (
        key: form.key,
        value: getUserInput(form.key),
        correctValues: correctValues(form),
      );

  List<NAnswerField> get answerFields => forms.map(answerField).toList();
}
