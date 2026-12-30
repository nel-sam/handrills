import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_themes.dart';
import 'package:handrills/services/config_service.dart';
import 'package:handrills/widgets/auth/login_button.dart';
import 'package:handrills/widgets/settings/settings_page.dart';
import 'package:nrs_flutter_lib/spotlight/n_spotlight_patterns_page.dart';
import 'package:nrs_flutter_lib/auth/n_auth_notifier.dart';
import 'package:nrs_flutter_lib/widgets/n_settings_button.dart';
import 'package:handrills/widgets/coach/coach.dart';
import 'package:handrills/widgets/menus/cards/hero_menu_card.dart';
import 'package:handrills/widgets/menus/cards/square_menu_card.dart';
import 'package:handrills/widgets/menus/cards/wide_menu_card.dart';
import 'package:handrills/widgets/menus/counting_categories/counting_categories_menu.dart';
import 'package:handrills/widgets/menus/main_menu.dart';
import 'package:handrills/widgets/menus/numbers_menu.dart';
import 'package:handrills/widgets/menus/quoting/quoting_menu.dart';
import 'package:handrills/widgets/menus/dongsa/dongsa_menu.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:handrills/state/config/config_notifier.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fixed_config_service.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpMenu(
    WidgetTester tester,
    Widget menu, {
    ThemeData? theme,
    Config config = const Config(),
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    // Above the MaterialApp, as in the app, so pushed pages see them too.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) =>
                ConfigNotifier(configService: FixedConfigService(config))
                  ..load(),
          ),
          ChangeNotifierProvider(create: (_) => NAuthNotifier()..load()),
        ],
        child: MaterialApp(
          theme: theme ?? handrillsLightTheme,
          localizationsDelegates: [
            MapLocalization.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en', 'US')],
          home: menu,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('main menu: Coach hero, two square cards side by side',
      (tester) async {
    await pumpMenu(tester, const MainMenu());

    expect(find.byType(HeroMenuCard), findsOneWidget);
    expect(find.byType(SquareMenuCard), findsNWidgets(2));
    final numbers = find.widgetWithText(SquareMenuCard, '숫자');
    final verbs = find.widgetWithText(SquareMenuCard, '동사');
    expect(tester.getTopLeft(numbers).dy, tester.getTopLeft(verbs).dy);
    expect(tester.getSize(numbers).width, tester.getSize(numbers).height);
    expect(tester.getSize(numbers), tester.getSize(verbs));
    // Each card's watermark letter.
    expect(find.text('숫'), findsOneWidget);
    expect(find.text('동'), findsOneWidget);
  });

  testWidgets('main menu: Coach hero opens the Coach', (tester) async {
    await pumpMenu(tester, const MainMenu());

    await tester.tap(find.byType(HeroMenuCard));
    await tester.pumpAndSettle();
    expect(find.byType(Coach), findsOneWidget);
  });

  testWidgets('main menu: Verbs card opens the verb menu', (tester) async {
    await pumpMenu(tester, const MainMenu());

    await tester.tap(find.widgetWithText(SquareMenuCard, '동사'));
    await tester.pumpAndSettle();
    expect(find.byType(DongsaMenu), findsOneWidget);
  });

  testWidgets('main menu: Numbers card opens the numbers menu', (tester) async {
    await pumpMenu(tester, const MainMenu());

    await tester.tap(find.widgetWithText(SquareMenuCard, '숫자'));
    await tester.pumpAndSettle();
    expect(find.byType(NumbersMenu), findsOneWidget);
  });

  testWidgets('main menu: Quoting card opens the quoting menu', (tester) async {
    await pumpMenu(tester, const MainMenu());

    await tester.scrollUntilVisible(find.text('인용'), 100);
    await tester.tap(find.text('인용'));
    await tester.pumpAndSettle();
    expect(find.byType(QuotingMenu), findsOneWidget);
  });

  testWidgets('main menu: Particles card opens the patterns', (tester) async {
    await pumpMenu(tester, const MainMenu());

    // The cards beside each other line up, whatever their labels.
    expect(
      tester.getSize(find.byType(WideMenuCard).first),
      tester.getSize(find.byType(WideMenuCard).last),
    );
    await tester.scrollUntilVisible(find.text('조사'), 100);
    await tester.tap(find.text('조사'));
    await tester.pumpAndSettle();
    expect(find.byType(NSpotlightPatternsPage), findsOneWidget);
  });

  testWidgets('numbers menu: time and age tiles, counting row', (tester) async {
    await pumpMenu(tester, const NumbersMenu(), theme: handrillsDarkTheme);

    expect(find.byType(SquareMenuCard), findsNWidgets(2));
    expect(find.text('시간'), findsOneWidget);
    expect(find.text('나이'), findsOneWidget);
    expect(find.text('수 세기'), findsOneWidget);

    await tester.tap(find.byType(WideMenuCard));
    await tester.pumpAndSettle();
    expect(find.byType(CountingCategoriesMenu), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('main menu: no settings button while accounts are off',
      (tester) async {
    await pumpMenu(
      tester,
      const MainMenu(),
      config: const Config(enableAuth: false),
    );

    expect(find.byType(NSettingsButton), findsNothing);
  });

  testWidgets('main menu: the settings button opens the account settings',
      (tester) async {
    await pumpMenu(tester, const MainMenu());

    await tester.tap(find.byType(NSettingsButton));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsPage), findsOneWidget);
    expect(find.byType(LoginButton), findsOneWidget);
  });
}
