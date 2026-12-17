import 'package:handrills/lang_data/quoting/quote_type.dart';

/// How a character stands in a scene. The speaker's pose shows what kind of
/// sentence they said; the listener always listens.
enum QuotingPose {
  talk,
  ask,
  point,
  invite,
  listen;

  static QuotingPose speakerPose(QuoteType type) => switch (type) {
        QuoteType.statement => talk,
        QuoteType.question => ask,
        QuoteType.command => point,
        QuoteType.proposal => invite,
      };
}
