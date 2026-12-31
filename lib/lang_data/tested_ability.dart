/// A single skill that a question or a drill can test.
enum TestedAbility {
  // Verbs (one per form)
  verbCasualPresent('verb_casual_present'),
  verbCasualPresentNegative('verb_casual_present_negative'),
  verbCasualPast('verb_casual_past'),
  verbCasualPastNegative('verb_casual_past_negative'),
  verbCasualFuture('verb_casual_future'),
  verbCasualFutureNegative('verb_casual_future_negative'),
  verbCasualPropositive('verb_casual_propositive'),
  verbCasualPropositiveNegative('verb_casual_propositive_negative'),

  // Particles 은/는 · 이/가 (one per pattern)
  eunIIntroducingTopic('eun_i_introducing_topic'),
  eunIDescribingTopic('eun_i_describing_topic'),
  eunIAnsweringQuestionWord('eun_i_answering_question_word'),
  eunITopicInQuestion('eun_i_topic_in_question'),
  eunIQuestionWordAfter('eun_i_question_word_after'),
  eunIFirstMention('eun_i_first_mention'),
  eunISecondMention('eun_i_second_mention'),
  eunINoticingSomethingNew('eun_i_noticing_something_new'),
  eunILikingNeedingExisting('eun_i_liking_needing_existing'),
  eunITopicAndSubjectTogether('eun_i_topic_and_subject_together'),
  eunITimePlaceAsTopic('eun_i_time_place_as_topic'),
  eunIObjectAsTopic('eun_i_object_as_topic'),
  eunIContrast('eun_i_contrast'),
  eunIEmphasisOnWho('eun_i_emphasis_on_who'),
  eunIInsideClause('eun_i_inside_clause'),
  eunIForm('eun_i_form'),
  eunIPronounForms('eun_i_pronoun_forms'),

  // Quoting (one per type and tense)
  quotingStatementPast('quoting_statement_past'),
  quotingStatementPresent('quoting_statement_present'),
  quotingStatementFuture('quoting_statement_future'),
  quotingQuestionPast('quoting_question_past'),
  quotingQuestionPresent('quoting_question_present'),
  quotingQuestionFuture('quoting_question_future'),
  quotingCommandPresent('quoting_command_present'),
  quotingProposalPresent('quoting_proposal_present'),

  // Counting (one per counter)
  counterPeople('counter_people'),
  counterAnimals('counter_animals'),
  counterBottles('counter_bottles'),
  counterThings('counter_things'),
  counterBooks('counter_books'),
  counterSlices('counter_slices'),
  counterCarsMachines('counter_cars_machines'),
  counterDays('counter_days'),
  counterMonths('counter_months'),
  counterYears('counter_years'),

  // Age and time
  ageReading('age_reading'),
  timeHour('time_hour'),
  timeMinute('time_minute'),
  timeSecond('time_second'),

  // Only in Coach questions: particles
  particleEulReulObject('particle_eul_reul_object'),
  particleETime('particle_e_time'),
  particleEseoPlace('particle_eseo_place'),
  particleRoMeans('particle_ro_means'),
  particleEgeTo('particle_ege_to'),
  particleButeoKkajiRange('particle_buteo_kkaji_range'),
  particleHagoWaAnd('particle_hago_wa_and'),
  particleDoAlso('particle_do_also'),

  // Only in Coach questions: verb forms and patterns
  verbPolitePast('verb_polite_past'),
  verbPoliteFuture('verb_polite_future'),
  verbPoliteProgressive('verb_polite_progressive'),
  negationAn('negation_an'),
  negationMot('negation_mot'),
  copulaIeyo('copula_ieyo'),
  copulaNegative('copula_negative'),
  existenceItda('existence_itda'),
  abilityLSuItda('ability_l_su_itda'),
  abilityLJulAlda('ability_l_jul_alda'),
  desireGoSipda('desire_go_sipda'),
  requestAJuseyo('request_a_juseyo'),
  permissionAdoDwaeyo('permission_ado_dwaeyo'),
  prohibitionJiMaseyo('prohibition_ji_maseyo'),
  prohibitionMyeonAnDwaeyo('prohibition_myeon_an_dwaeyo'),
  obligationAyaHaeyo('obligation_aya_haeyo'),
  attemptABoda('attempt_a_boda'),
  suggestionLkkayo('suggestion_lkkayo'),
  offerADeurilkkayo('offer_a_deurilkkayo'),
  experienceEunJeok('experience_eun_jeok'),
  durationEunJi('duration_eun_ji'),
  changeAJida('change_a_jida'),
  becomingIDoeda('becoming_i_doeda'),

  // Only in Coach questions: connecting ideas
  reasonAseo('reason_aseo'),
  reasonNikka('reason_nikka'),
  purposeRyeogo('purpose_ryeogo'),
  purposeReo('purpose_reo'),
  purposeWihaeseo('purpose_wihaeseo'),
  conditionMyeon('condition_myeon'),
  contrastJiman('contrast_jiman'),
  nounModifierTense('noun_modifier_tense'),
  nounClauseNeunGeot('noun_clause_neun_geot'),
  comparisonBoda('comparison_boda'),
  superlativeJeil('superlative_jeil'),

  // Only in Coach questions: honorifics
  honorificVerbs('honorific_verbs'),
  humbleVerbs('humble_verbs'),
  honorificExpressions('honorific_expressions'),

  // Only in Coach questions: words and usage
  nativeNumbers('native_numbers'),
  sinoNumbers('sino_numbers'),
  dates('dates'),
  timeWords('time_words'),
  counterCups('counter_cups'),
  prices('prices'),
  daysOfWeek('days_of_week'),
  questionWords('question_words'),
  locationWords('location_words'),
  negativeAdverbs('negative_adverbs'),
  likingJoahadaJota('liking_joahada_jota'),
  givingReceiving('giving_receiving'),
  setExpressions('set_expressions');

  const TestedAbility(this.id);

  /// Saved with results, so never change it.
  final String id;
}
