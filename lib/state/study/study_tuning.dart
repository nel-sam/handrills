import 'package:nrs_flutter_lib/study/study_mix.dart';
import 'package:nrs_flutter_lib/study/study_progress.dart';

/// How HanDrills builds study sessions, unless the API config sends
/// other values (see [useStudyMix]). Tune here; to see the effect, run
/// `dart run tool/simulate_study_mix.dart` in nrs-flutter-lib with the same
/// values.
const handrillsStudyMix = StudyMix(
  size: 10,
  learningShare: 0.6,
  newShare: 0.25,
  masteredShare: 0.15,
  weights: StudyWeights(
    base: 1,
    perMiss: 1,
    perDay: 0.5,
    maxDays: 14,
    neutralMisses: 1,
    neutralDays: 3,
  ),
  order: StudyOrder(bookends: true, newSpan: 0.5),
  rustiness: RustinessRule(imperfectInARow: 2, dropTo: 2),
);

enum StudyExercise { dongsa }

/// Exercises that differ from [handrillsStudyMix], as a whole
/// `StudyMix(...)`. Leave an exercise out to use the default.
const _overrides = <StudyExercise, StudyMix>{};

StudyMix _defaultMix = handrillsStudyMix;

/// Uses [mix] from the API config in place of [handrillsStudyMix], or goes back
/// to it when [mix] is null: the API is unreachable, or its tuning is missing
/// or invalid. Sessions read their mix when they start, so one in progress
/// keeps the mix it started with.
void useStudyMix(StudyMix? mix) => _defaultMix = mix ?? handrillsStudyMix;

StudyMix studyMixFor(StudyExercise exercise) =>
    _overrides[exercise] ?? _defaultMix;
