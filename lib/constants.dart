import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/auth/n_auth_config.dart';
import 'package:nrs_flutter_lib/pro/n_pro_config.dart';
import 'package:nrs_flutter_lib/update/n_store_listing.dart';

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

/// Uses Clerk's development instance instead of production, to go with a
/// local API (its appsettings.Development.json trusts that instance):
/// flutter run --dart-define=CLERK_DEV=true --dart-define=LANG_COACH_API_HOST=http://localhost:5030
const bool CLERK_DEV = bool.fromEnvironment('CLERK_DEV');

/// handrills's OAuth application in Clerk (public client, PKCE).
const AUTH_CONFIG = CLERK_DEV
    ? NAuthConfig(
        app: 'handrills',
        clientId: '3JQjRB9VcOGDPGiY',
        redirectUrl: 'handrills://auth/',
        discoveryUrl:
            'https://usable-toucan-5530.clerk.accounts.dev/.well-known/openid-configuration',
      )
    : NAuthConfig(
        app: 'handrills',
        clientId: 'HmSbWdguj6rbcnzP',
        redirectUrl: 'handrills://auth/',
        discoveryUrl:
            'https://clerk.nelsonsamayoa.com/.well-known/openid-configuration',
      );

// Override with: flutter run --dart-define=LANG_COACH_API_HOST=http://localhost:5030
const String LANG_COACH_API_HOST = String.fromEnvironment(
  'LANG_COACH_API_HOST',
  defaultValue:
      'https://nrsdev-langapp-api-e9emahf0cefuaegm.westeurope-01.azurewebsites.net/',
);

/// RevenueCat's public SDK keys for this app (Project settings, API keys).
/// Empty until RevenueCat is set up: Pro then can't be bought here.
const PRO_CONFIG = NProConfig(
  appleApiKey: 'appl_QqJXBeMjjybNOrbsFWCQyZXpiGF',
  googleApiKey: 'goog_etRSgoCOZaCnNGZoyRwhECyaHvG',
);

/// Where the update page sends people.
const STORE_LISTING = NStoreListing(
  appStoreId: '1602883122',
  androidPackage: 'com.nrsdev.handrills',
);
