/// Where a quoting scene takes place.
enum QuotingBackground {
  cafe,
  classroom,
  park,
  home;

  String get assetPath => 'assets/quoting/backgrounds/$name.svg';
}
