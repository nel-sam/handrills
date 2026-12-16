import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:handrills/constants.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/hd_themes.dart';
import 'package:handrills/widgets/menus/main_menu.dart';
import 'package:handrills/widgets/shared/ad_card.dart';
import 'package:handrills/widgets/shared/keyboard_inset_above_footer.dart';
import 'package:handrills/widgets/shared/max_width_content.dart';
import 'package:localization/localization.dart';
import 'package:nrs_flutter_lib/widgets/n_keyboard_message.dart';
import 'package:nrs_flutter_lib/widgets/n_spinner.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize();

  final RequestConfiguration requestConfiguration = RequestConfiguration(
      ageRestrictedTreatment: AgeRestrictedTreatment.unspecified);
  MobileAds.instance.updateRequestConfiguration(requestConfiguration);

  runApp(const HandrillsApp());
}

Future<bool> getIsFirstTimeSetting() async {
  final preferences = (await SharedPreferences.getInstance());
  final isFirstTime = preferences.getBool('isFirstTime') ?? true;
  return isFirstTime;
}

Future setFirstTimeSetting() async {
  final preferences = (await SharedPreferences.getInstance());
  preferences.setBool("isFirstTime", false);
}

class HandDrillsHomePage extends StatefulWidget {
  HandDrillsHomePage({Key? key}) : super(key: key);

  @override
  _HandDrillsHomePageState createState() => _HandDrillsHomePageState();
}

class HandrillsApp extends StatelessWidget {
  const HandrillsApp({super.key, this.showAds = true});

  /// Off in widget tests, where the ads plugin isn't available.
  final bool showAds;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: APP_NAME,
        localizationsDelegates: [
          LocalJsonLocalization.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: [
          const Locale('en', 'US'),
          const Locale('es', 'MX'),
        ],
        theme: handrillsLightTheme,
        darkTheme: handrillsDarkTheme,
        themeMode: ThemeMode.system,
        home: HandDrillsHomePage(),
        builder: (context, child) {
          return ColoredBox(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: MaxWidthContent(
              child: Column(
                children: [
                  Expanded(
                    child: KeyboardInsetAboveFooter(
                      child: child ?? const SizedBox.shrink(),
                    ),
                  ),
                  if (showAds)
                    const SafeArea(
                      top: false,
                      child: AdCard(),
                    ),
                ],
              ),
            ),
          );
        });
  }
}

class _HandDrillsHomePageState extends State<HandDrillsHomePage> {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: getIsFirstTimeSetting(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            if ((snapshot.data as bool)) {
              return NKeyboardMessage(
                welcomeText: HD.t('welcome_to_handrills'),
                detailsText: HD.t('korean_keyboard_needed'),
                instructionsButtonText: HD.t('instructions'),
                continueLinkText: HD.t('continue'),
                imageUrl: 'assets/banners/slant_keyboard.png',
                onContinue: () async {
                  await setFirstTimeSetting();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => MainMenu()),
                  );
                },
              );
            } else {
              return MainMenu();
            }
          } else {
            return NSpinner();
          }
        });
  }
}
