/// When the quoted action happens, from the speaker's point of view.
/// The names are part of saved progress: renaming one loses it.
enum QuoteTense {
  past('quote_tense_past'),
  present('quote_tense_present'),
  future('quote_tense_future');

  const QuoteTense(this.labelKey);

  final String labelKey;
}
