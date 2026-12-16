/// How a verb's stem changes when conjugated. Verbs in one group follow the
/// same pattern, so practicing a group drills one rule.
enum DongsaGroup {
  /// 아/어 picked by the stem's last vowel, sometimes contracted: 가 → 가,
  /// 보 → 봐.
  regular('dongsa_group_regular', isIrregular: false),

  /// Noun + 하다: 하 → 해, negated as noun 안 해.
  hada('dongsa_group_hada', isIrregular: false),

  /// ㄹ drops before ㄴ, ㅂ, ㅅ and the future ㄹ: 살 거야.
  lStem('dongsa_group_l_stem', isIrregular: false),

  /// 으 drops before 아/어: 쓰 → 써.
  euStem('dongsa_group_eu_stem', isIrregular: false),

  /// ㄷ → ㄹ before a vowel: 듣 → 들어.
  dIrregular('dongsa_group_d_irregular', isIrregular: true),

  /// ㅂ → 우 (오 in 돕다) before a vowel: 눕 → 누워.
  bIrregular('dongsa_group_b_irregular', isIrregular: true),

  /// 르 → ㄹㄹ before 아/어: 부르 → 불러.
  reuIrregular('dongsa_group_reu_irregular', isIrregular: true),

  /// ㅅ drops before a vowel: 짓 → 지어.
  sIrregular('dongsa_group_s_irregular', isIrregular: true);

  const DongsaGroup(this.labelKey, {required this.isIrregular});

  final String labelKey;
  final bool isIrregular;
}
