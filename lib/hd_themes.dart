import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/spotlight/n_spotlight_colors.dart';
import 'package:nrs_flutter_lib/themes.dart';

/// Colors that ColorScheme has no role for.
@immutable
class HandrillsThemeColors extends ThemeExtension<HandrillsThemeColors> {
  const HandrillsThemeColors({
    required this.hintedCorrect,
    required this.onHintedCorrect,
  });

  final Color hintedCorrect;
  final Color onHintedCorrect;

  @override
  HandrillsThemeColors copyWith({
    Color? hintedCorrect,
    Color? onHintedCorrect,
  }) =>
      HandrillsThemeColors(
        hintedCorrect: hintedCorrect ?? this.hintedCorrect,
        onHintedCorrect: onHintedCorrect ?? this.onHintedCorrect,
      );

  @override
  HandrillsThemeColors lerp(covariant HandrillsThemeColors? other, double t) {
    if (other == null) return this;
    return HandrillsThemeColors(
      hintedCorrect: Color.lerp(hintedCorrect, other.hintedCorrect, t)!,
      onHintedCorrect: Color.lerp(onHintedCorrect, other.onHintedCorrect, t)!,
    );
  }
}

// Same role hierarchy as nalelu's nal_themes.dart. Where nalelu uses orange,
// handrills uses pink. The cream and peach neutrals are shared with nalelu.
const _charcoal = Color.fromARGB(255, 20, 18, 17);
const _deepPink = Color(0xFFD81B60);
const _pink = Color(0xFFEC407A);
const _brightPink = Color(0xFFFF7AA2);
const _hintedCorrect = Color(0xFF996000);
const _berry = Color(0xFF8A0F3C);
const _cream = Color(0xFFFFF5EB);
const _peach = Color(0xFFFFDCC2);
const _ink = Color(0xFF2A1218);
const _darkInk = Color(0xFF2A0614);
const _mutedText = Color.fromRGBO(122, 90, 72, 1);
const _softBorder = Color(0xFFF2C9AA);
const _strongBorder = Color(0xFFD9A47F);
const _progressTrack = Color(0xFFF2D5BE);
const _success = Color(0xFF14804D);
const _successLight = Color(0xFFDDF5E8);
const _successDark = Color(0xFF0F6B40);

// Light surface levels, warmer and darker than _cream as they go up.
const _creamContainer = Color(0xFFFDEBDC);
const _creamContainerHigh = Color(0xFFF9E1CE);
const _creamContainerHighest = Color(0xFFF5D7C0);

// Dark theme: warm neutral surfaces, a pink primary with dark text, and a
// dark berry hero card.
const _darkCharcoal = Color(0xFF0E0C0B);
const _darkContainerLow = Color(0xFF1D1B19);
const _darkContainer = Color(0xFF292622);
const _darkContainerHigh = Color(0xFF33302B);
const _darkContainerHighest = Color(0xFF393430);
const _darkPink = Color(0xFFF48FB1);
const _darkOnPink = Color(0xFF260814);
const _darkCream = Color(0xFFFAE3BD);
const _darkBerry = Color(0xFF93194A);
const _darkOnBerry = Color(0xFFFAD9E6);
const _darkMutedText = Color(0xFFC9C2B9);
const _darkOutline = Color(0xFF6B635B);
const _darkHero = Color(0xFF36121F);
const _darkSuccess = Color(0xFF55A46F);
const _darkOnSuccess = Color(0xFF0B1F12);
const _darkSuccessContainer = Color(0xFF17291E);
const _darkOnSuccessContainer = Color(0xFFA2E1B9);
const _darkHintedCorrect = Color(0xFFF6CA5A);

// The particles exercise: its stage, speech bubbles and results.
const _spotlight = NSpotlightColors(
  wall: Color(0xFF2B1448),
  curtain: Color(0xFF8C1148),
  curtainFold: Color(0xFF720D3B),
  floor: Color(0xFF4A2470),
  beam: Color(0xFFFFF3C4),
  figure: Color(0xFF6E3AA8),
  dimFigure: Color(0xFF4A3A5A),
  skin: Color(0xFFFFD2A8),
  dimSkin: Color(0xFFA09090),
  feet: Color(0xFF2B1448),
  newChip: Color(0xFFFFF3C4),
  onNewChip: Color(0xFF4A3500),
  oldChip: Color(0x4DFFFFFF),
  onOldChip: Color(0xFFEADFF0),
  tryChip: Color(0xFFEAD8FF),
  onTryChip: Color(0xFF5B2A8C),
  question: Color(0xFFF5EEF5),
  questionBorder: Color(0xFFE3D5EA),
  answer: Color(0xFFFFE3EE),
  answerBorder: Color(0xFFF5A9C6),
  marker: Color(0xFFBFEBD3),
  correct: Color(0xFF2FA66A),
  correctContainer: Color(0xFFEAF8F1),
  onCorrectContainer: Color(0xFF0F6B40),
  wrong: Color(0xFFE5484D),
  wrongContainer: Color(0xFFFDECEC),
  onWrongContainer: Color(0xFFB3243B),
  practice: Color(0xFFE8A020),
  practiceChip: Color(0xFFFFE9A8),
  onPracticeChip: Color(0xFF7A4A00),
  disabled: Color(0xFFF5E4D5),
  onDisabled: Color(0xFF8F7566),
);

const _darkSpotlight = NSpotlightColors(
  wall: Color(0xFF2B1448),
  curtain: Color(0xFF8C1148),
  curtainFold: Color(0xFF720D3B),
  floor: Color(0xFF4A2470),
  beam: Color(0xFFFFF3C4),
  figure: Color(0xFF6E3AA8),
  dimFigure: Color(0xFF4A3A5A),
  skin: Color(0xFFFFD2A8),
  dimSkin: Color(0xFFA09090),
  feet: Color(0xFF2B1448),
  newChip: Color(0xFFFFF3C4),
  onNewChip: Color(0xFF4A3500),
  oldChip: Color(0x4DFFFFFF),
  onOldChip: Color(0xFFEADFF0),
  tryChip: Color(0xFF3D2A54),
  onTryChip: Color(0xFFE3CCFF),
  question: Color(0xFF2B2630),
  questionBorder: Color(0xFF463D4E),
  answer: Color(0xFF3A1525),
  answerBorder: Color(0xFF7C2F4F),
  marker: Color(0xFF1F5A3C),
  correct: Color(0xFF55A46F),
  correctContainer: Color(0xFF17291E),
  onCorrectContainer: Color(0xFFA2E1B9),
  wrong: Color(0xFFF0777B),
  wrongContainer: Color(0xFF341A1C),
  onWrongContainer: Color(0xFFFFB3B5),
  practice: Color(0xFFE8A020),
  practiceChip: Color(0xFF4A3710),
  onPracticeChip: Color(0xFFFFDE8A),
  disabled: Color(0xFF292622),
  onDisabled: Color(0xFF9A9087),
);

final handrillsLightTheme = ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: _cream,
  colorScheme: ColorScheme.light(
    primary: _deepPink,
    onPrimary: Colors.white,
    primaryContainer: _peach,
    onPrimaryContainer: _berry,
    secondary: _brightPink,
    onSecondary: _darkInk,
    secondaryContainer: _peach,
    onSecondaryContainer: _berry,
    tertiary: _success,
    onTertiary: Colors.white,
    tertiaryContainer: _successLight,
    onTertiaryContainer: _successDark,
    surface: _cream,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Colors.white,
    surfaceContainer: _creamContainer,
    surfaceContainerHigh: _creamContainerHigh,
    surfaceContainerHighest: _creamContainerHighest,
    onSurface: _ink,
    onSurfaceVariant: _mutedText,
    outline: _strongBorder,
    outlineVariant: _softBorder,
    // The dark "hero" cards, in both themes.
    inverseSurface: _darkInk,
    onInverseSurface: Colors.white,
    inversePrimary: _brightPink,
  ),
  textTheme: nrsTextTheme,
  appBarTheme: nrsAppBarThemeLight,
  extensions: const [
    _spotlight,
    HandrillsThemeColors(
      hintedCorrect: _hintedCorrect,
      onHintedCorrect: Colors.white,
    ),
  ],
  switchTheme: SwitchThemeData(
    thumbColor: WidgetStatePropertyAll(Colors.white),
    trackColor: WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.selected) ? _deepPink : _softBorder,
    ),
  ),
  progressIndicatorTheme: ProgressIndicatorThemeData(
    color: _pink,
    linearTrackColor: _progressTrack,
  ),
);

final handrillsDarkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: _charcoal,
  colorScheme: ColorScheme.dark(
    primary: _darkPink,
    onPrimary: _darkOnPink,
    primaryContainer: _darkContainer,
    onPrimaryContainer: _darkCream,
    secondary: _brightPink,
    onSecondary: _darkInk,
    secondaryContainer: _darkBerry,
    onSecondaryContainer: _darkOnBerry,
    tertiary: _darkSuccess,
    onTertiary: _darkOnSuccess,
    tertiaryContainer: _darkSuccessContainer,
    onTertiaryContainer: _darkOnSuccessContainer,
    surface: _charcoal,
    surfaceContainerLowest: _darkCharcoal,
    surfaceContainerLow: _darkContainerLow,
    surfaceContainer: _darkContainer,
    surfaceContainerHigh: _darkContainerHigh,
    surfaceContainerHighest: _darkContainerHighest,
    onSurface: _cream,
    onSurfaceVariant: _darkMutedText,
    outline: _darkOutline,
    outlineVariant: _darkContainerHighest,
    // The hero cards.
    inverseSurface: _darkHero,
    onInverseSurface: _darkCream,
    inversePrimary: _darkPink,
  ),
  textTheme: nrsTextTheme,
  appBarTheme: nrsAppBarThemeDark,
  extensions: const [
    _darkSpotlight,
    HandrillsThemeColors(
      hintedCorrect: _darkHintedCorrect,
      onHintedCorrect: _darkOnPink,
    ),
  ],
  switchTheme: SwitchThemeData(
    thumbColor: WidgetStatePropertyAll(Colors.white),
    trackColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? _darkPink
          : _darkContainerHighest,
    ),
  ),
  progressIndicatorTheme: ProgressIndicatorThemeData(
    color: _darkPink,
    linearTrackColor: _darkContainerHighest,
  ),
);
