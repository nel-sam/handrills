/// What kind of sentence the speaker said, which decides the quote ending.
/// The names are part of saved progress: renaming one loses it.
enum QuoteType {
  /// -(ㄴ/는)다고
  statement('quote_type_statement'),

  /// -냐고
  question('quote_type_question'),

  /// -(으)라고
  command('quote_type_command'),

  /// -자고
  proposal('quote_type_proposal');

  const QuoteType(this.labelKey);

  final String labelKey;
}
