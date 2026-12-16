import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_themes.dart';
import 'package:handrills/widgets/menus/cards/hero_menu_card.dart';
import 'package:handrills/widgets/menus/cards/square_menu_card.dart';
import 'package:handrills/widgets/menus/cards/wide_menu_card.dart';
import 'package:handrills/widgets/menus/counting_categories/counting_categories_menu.dart';
import 'package:handrills/widgets/menus/main_menu.dart';
import 'package:handrills/widgets/menus/numbers_menu.dart';
import 'package:handrills/widgets/menus/dongsa/dongsa_menu.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpMenu(
    WidgetTester tester,
    Widget menu, {
    ThemeData? theme,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? handrillsLightTheme,
        localizationsDelegates: [
          MapLocalization.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en', 'US')],
        home: menu,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('main menu: verbs hero opens the verb menu', (tester) async {
    await pumpMenu(tester, const MainMenu());

    expect(find.byType(HeroMenuCard), findsOneWidget);
    expect(find.text('동사'), findsOneWidget);
    expect(find.text('숫자'), findsOneWidget);

    await tester.tap(find.byType(HeroMenuCard));
    await tester.pumpAndSettle();
    expect(find.byType(DongsaMenu), findsOneWidget);
  });

  testWidgets('main menu: numbers card opens the numbers menu',
      (tester) async {
    await pumpMenu(tester, const MainMenu());

    await tester.tap(find.byType(WideMenuCard));
    await tester.pumpAndSettle();
    expect(find.byType(NumbersMenu), findsOneWidget);
  });

  testWidgets('numbers menu: time and age tiles, counting row',
      (tester) async {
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
}
