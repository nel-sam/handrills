import 'package:nrs_flutter_lib/study/study_progress.dart';
import 'package:handrills/lang_data/tested_ability.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/lang_data/dongsa_forms.dart';
import 'package:nrs_flutter_lib/widgets/n_answer_attempt.dart';

/// The ability each form tests, by form key.
const _formAbilities = {
  'present_positive': TestedAbility.verbCasualPresent,
  'present_negative': TestedAbility.verbCasualPresentNegative,
  'past_positive': TestedAbility.verbCasualPast,
  'past_negative': TestedAbility.verbCasualPastNegative,
  'future_positive': TestedAbility.verbCasualFuture,
  'future_negative': TestedAbility.verbCasualFutureNegative,
  'propositive_positive': TestedAbility.verbCasualPropositive,
  'propositive_negative': TestedAbility.verbCasualPropositiveNegative,
};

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

  /// How it went for each ability: every form is its own.
  Map<String, StudyResult> get abilityResults => attempt.abilityResults({
        for (final form in forms)
          if (_formAbilities[form.key] case final ability?)
            form.key: [ability.id],
      });
}
