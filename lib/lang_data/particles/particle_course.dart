import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/particles/particle_decks.dart';
import 'package:handrills/lang_data/particles/particle_items.dart';
import 'package:handrills/lang_data/particles/particle_patterns.dart';
import 'package:handrills/services/speech_service.dart';
import 'package:nrs_flutter_lib/spotlight/model/n_spotlight_course.dart';
import 'package:nrs_flutter_lib/spotlight/model/n_spotlight_language.dart';

/// Teaches 은/는 for what is already known and 이/가 for new information.
const particleCourse = NSpotlightCourse(
  language: NSpotlightLanguage(
    topicForms: ['은', '는'],
    subjectForms: ['이', '가'],
    wordSeparator: ' ',
    formPattern: 'KR_FORM',
  ),
  patterns: particlePatterns,
  decks: particleDecks,
  items: particleItems,
  t: HD.t,
  speak: SpeechService.speak,
);
