import 'package:handrills/constants.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/numbers.dart';
import 'package:handrills/state/susja/sigan/sigan_exercise_state.dart';
import 'package:nrs_flutter_lib/nrs_flutter_lib.dart';

class SiganGenerator {
  static SiganExerciseState createExercise(int index) {
    // getRandomNumber's max is exclusive.
    final hourDigit = Nrs.getRandomNumber(min: 0, max: 24);

    // Hours up to 12 use the short native forms (한, 두, 세), the rest Sino.
    final hour = hourDigit < 13
        ? nativeNumberBank[hourDigit]
        : HD.getSinoNumber(hourDigit);
    final min = HD.getRandomSinoNumber(min: 1, max: 60);
    final sec = HD.getRandomSinoNumber(min: 1, max: 60);

    return SiganExerciseState(
      hour: _twoDigits(hour.digit),
      min: _twoDigits(min.digit),
      sec: _twoDigits(sec.digit),
      correctHours: _withUnit(hour.alternate, '시'),
      correctMins: _withUnit(min.written, '분'),
      correctSecs: _withUnit(sec.written, '초'),
    );
  }

  static String _twoDigits(int digit) => digit.toString().padLeft(2, '0');

  /// The spaced form is the standard spelling, and the one hints spell out.
  static List<String> _withUnit(String number, String unit) =>
      ['$number $unit', '$number$unit'];

  static int getMaxIndex() {
    return SIGAN_EXERCISE_COUNT - 1;
  }
}
