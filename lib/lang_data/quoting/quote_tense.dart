/// When the quoted action happens, from the speaker's point of view.
enum QuoteTense {
  past('quote_tense_past'),
  present('quote_tense_present'),
  future('quote_tense_future');

  const QuoteTense(this.labelKey);

  final String labelKey;
}
