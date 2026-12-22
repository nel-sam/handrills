import 'package:material_ui/material_ui.dart';

const AGE_EXERCISE_COUNT = 10;
const String APP_NAME = "HanDrills";

const SIGAN_EXERCISE_COUNT = 10;

class HDIcons {
  static IconData numbers = Icons.widgets_outlined;
  static IconData verbs = Icons.nordic_walking_outlined;
}

/// English labels on the menu cards: large and tightly spaced.
const MENU_CARD_LABEL_FONT_SIZE = 27.0;
const MENU_CARD_LETTER_SPACING = -2.0;

/// Sent to the API config, which returns this app's study tuning.
const String CONFIG_APP_ID = 'handrills';

// Override with: flutter run --dart-define=LANG_COACH_API_HOST=http://localhost:5030
const String LANG_COACH_API_HOST = String.fromEnvironment(
  'LANG_COACH_API_HOST',
  defaultValue:
      'https://nrsdev-langapp-api-e9emahf0cefuaegm.westeurope-01.azurewebsites.net/',
);
