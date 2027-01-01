import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:handrills/state/quoting/quoting_study_store.dart';
import 'package:handrills/state/susja/count/count_study_store.dart';
import 'package:handrills/state/susja/number_results.dart';
import 'package:handrills/state/dongsa/dongsa_study_store.dart';
import 'package:handrills/state/guidance_flags.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:handrills/constants.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/hd_themes.dart';
import 'package:handrills/services/config_service.dart';
import 'package:handrills/state/config/config_notifier.dart';
import 'package:handrills/widgets/auth/login_page.dart';
import 'package:handrills/widgets/keyboard_message/keyboard_message_page.dart';
import 'package:handrills/widgets/menus/main_menu.dart';
import 'package:handrills/widgets/shared/ad_card.dart';
import 'package:handrills/widgets/shared/keyboard_inset_above_footer.dart';
import 'package:handrills/widgets/shared/max_width_content.dart';
import 'package:handrills/widgets/shared/tablet_scale.dart';
import 'package:localization/localization.dart';
import 'package:nrs_flutter_lib/auth/n_api_client.dart';
import 'package:nrs_flutter_lib/auth/n_auth_notifier.dart';
import 'package:nrs_flutter_lib/auth/n_auth_service.dart';
import 'package:nrs_flutter_lib/auth/n_token_storage.dart';
import 'package:nrs_flutter_lib/pro/n_pro_notifier.dart';
import 'package:nrs_flutter_lib/pro/n_unless_pro.dart';
import 'package:nrs_flutter_lib/spotlight/state/n_spotlight_store.dart';
import 'package:nrs_flutter_lib/study/sync/n_study_sync.dart';
import 'package:nrs_flutter_lib/study/sync/n_study_sync_observer.dart';
import 'package:nrs_flutter_lib/update/n_app_version.dart';
import 'package:nrs_flutter_lib/update/n_update_gate.dart';
import 'package:nrs_flutter_lib/update/n_update_labels.dart';
import 'package:nrs_flutter_lib/widgets/n_spinner.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  NAuthService.config = AUTH_CONFIG;
  NApiClient.defaultBaseUrl = LANG_COACH_API_HOST;
  NStudySync.instance = NStudySync(app: 'handrills', books: [
    DongsaStudyStore.book,
    CountStudyStore.log,
    QuotingStudyStore.log,
    NSpotlightStore.log,
    timeResults,
    ageResults,
  ]);
  NProNotifier.instance = NProNotifier(config: PRO_CONFIG);
  unawaited(NProNotifier.instance?.start());
  // Before runApp: the config load and the login state both read tokens.
  try {
    await NTokenStorage().clearIfReinstalled();
  } catch (error) {
    // Never block the app from starting; the old session stays at worst.
    debugPrint('Install check failed: ${error.runtimeType}');
  }
  // Before runApp: the first API call sends the version.
  await NAppVersion.load();
  // One-time guidance counts as seen until this loads, a moment after launch.
  unawaited(GuidanceFlags.load());
  // Configure before initialize: initialize holds the Ads lock on another
  // thread while it waits for WebView to start on the main thread. A
  // configure call after it waited for that lock on the main thread, a
  // deadlock that kept the app on the splash screen (mostly after a data wipe).
  final RequestConfiguration requestConfiguration = RequestConfiguration(
      ageRestrictedTreatment: AgeRestrictedTreatment.unspecified);
  MobileAds.instance.updateRequestConfiguration(requestConfiguration);
  MobileAds.instance.initialize();

  runApp(const HandrillsApp());
}

Future<bool> getIsFirstTimeSetting() async {
  final preferences = (await SharedPreferences.getInstance());
  final isFirstTime = preferences.getBool('isFirstTime') ?? true;
  return isFirstTime;
}

Future setFirstTimeSetting() async {
  final preferences = (await SharedPreferences.getInstance());
  await preferences.setBool("isFirstTime", false);
}

class HandDrillsHomePage extends StatefulWidget {
  HandDrillsHomePage({Key? key}) : super(key: key);

  @override
  _HandDrillsHomePageState createState() => _HandDrillsHomePageState();
}

class HandrillsApp extends StatelessWidget {
  const HandrillsApp(
      {super.key, this.showAds = true, this.configService, this.authNotifier});

  /// Off in widget tests, where the ads plugin isn't available.
  final bool showAds;

  /// Calls the API when not given; tests pass a local one.
  final ConfigService? configService;

  /// Defaults to the real Clerk sign-in.
  final NAuthNotifier? authNotifier;

  @override
  Widget build(BuildContext context) {
    // The home page shows a spinner until the config is loaded (or failed),
    // since enableAuth decides whether to ask for a login. The API's app
    // service plan can take a while to wake up, which is why the request
    // allows 15 seconds. When it fails, sessions use the local study tuning.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ConfigNotifier(configService: configService)..load(),
        ),
        ChangeNotifierProvider(
          create: (_) {
            final auth = authNotifier ?? NAuthNotifier();
            NStudySync.instance?.attach(auth);
            NProNotifier.instance?.attach(auth);
            return auth..load();
          },
        ),
      ],
      child: _buildApp(),
    );
  }

  Widget _buildApp() {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        navigatorObservers: [NStudySyncObserver()],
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
          return NUpdateGate(
            minSupportedVersion: context.select<ConfigNotifier, String?>(
              (config) => config.state.config.minSupportedVersion,
            ),
            listing: STORE_LISTING,
            labels: NUpdateLabels(
              title: HD.t('update_title'),
              details: HD.t('update_details'),
              button: HD.t('update_button'),
            ),
            onReturn: () => context.read<ConfigNotifier>().refresh(),
            child: ColoredBox(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: Column(
                children: [
                  Expanded(
                    child: KeyboardInsetAboveFooter(
                      child: TabletScale(
                        child: MaxWidthContent(
                          child: child ?? const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                  if (showAds)
                    // Pro removes the ads.
                    const NUnlessPro(
                      child: SafeArea(top: false, child: AdCard()),
                    ),
                ],
              ),
            ),
          );
        });
  }
}

class _HandDrillsHomePageState extends State<HandDrillsHomePage> {
  // Read once: build runs again whenever the config or login changes.
  Future<bool> _isFirstTime = getIsFirstTimeSetting();

  // Decided once, when the config and login state have loaded: logging out
  // later in Settings keeps the menu.
  bool? _askLogin;

  void _openMainMenu() => setState(() => _askLogin = false);

  @override
  Widget build(BuildContext context) {
    final isConfigLoaded =
        context.select<ConfigNotifier, bool>((config) => config.state.isLoaded);
    final isAuthLoaded =
        context.select<NAuthNotifier, bool>((auth) => auth.isLoaded);
    final enableAuth = context.select<ConfigNotifier, bool>(
        (config) => config.state.config.enableAuth);
    // Whether to ask for a login waits for both.
    if (!isConfigLoaded || !isAuthLoaded) {
      return const Center(child: NSpinner());
    }
    final askLogin =
        _askLogin ??= enableAuth && !context.read<NAuthNotifier>().isLoggedIn;

    return FutureBuilder<bool>(
        future: _isFirstTime,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: NSpinner());
          }
          if (snapshot.data ?? true) {
            return KeyboardMessagePage(
              detailsText: HD.t('korean_keyboard_needed'),
              instructionsButtonText: HD.t('instructions'),
              continueText: HD.t('continue'),
              onContinue: () async {
                await setFirstTimeSetting();
                if (!mounted) return;
                setState(() {
                  _isFirstTime = Future.value(false);
                });
              },
            );
          }
          if (askLogin) {
            return LoginPage(onSkip: _openMainMenu, onLogin: _openMainMenu);
          }
          return MainMenu();
        });
  }
}
