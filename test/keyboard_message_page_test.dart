import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_themes.dart';
import 'package:handrills/main.dart';
import 'package:handrills/services/config_service.dart';
import 'package:handrills/widgets/auth/login_page.dart';
import 'package:handrills/widgets/keyboard_message/keyboard_message_page.dart';
import 'package:handrills/widgets/keyboard_message/keyboard_setup_card.dart';
import 'package:handrills/widgets/keyboard_message/korean_keyboard_preview.dart';
import 'package:handrills/widgets/menus/main_menu.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fixed_config_service.dart';

Widget _page({required Future<void> Function() onContinue, ThemeData? theme}) =>
    MaterialApp(
      theme: theme ?? handrillsLightTheme,
      localizationsDelegates: [
        MapLocalization.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en', 'US')],
      home: KeyboardMessagePage(
        detailsText: "To use HanDrills you'll need a Korean keyboard installed",
        instructionsButtonText: 'Instructions',
        continueText: 'Continue',
        onContinue: onContinue,
      ),
    );

void main() {
  testWidgets('shows the Korean keyboard, both setup links and Continue',
      (tester) async {
    var continued = false;
    await tester.pumpWidget(_page(onContinue: () async => continued = true));
    await tester.pumpAndSettle();

    expect(find.byType(KoreanKeyboardPreview), findsOneWidget);
    for (final letter in ['ㅂ', 'ㅎ', 'ㅡ', '스페이스']) {
      expect(find.text(letter), findsOneWidget, reason: letter);
    }
    expect(
      find.byKey(const ValueKey('keyboard-preview-globe')),
      findsOneWidget,
    );
    expect(find.byType(KeyboardSetupCard), findsNWidgets(2));
    expect(find.text('iPhone & iPad'), findsOneWidget);
    expect(find.text('Android'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(continued, isTrue);
  });

  testWidgets('does not mention Android on iOS', (tester) async {
    await tester.pumpWidget(_page(onContinue: () async {}));
    await tester.pumpAndSettle();

    expect(find.text('iPhone & iPad'), findsOneWidget);
    expect(find.textContaining('Android'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  for (final (name, theme) in [
    ('light', handrillsLightTheme),
    ('dark', handrillsDarkTheme),
  ]) {
    testWidgets('fits the smallest phone without overflow ($name)',
        (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_page(onContinue: () async {}, theme: theme));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Continue').hitTestable(), findsOneWidget);
    });
  }

  testWidgets('first launch shows the page, then Continue opens the menu',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    // The app's LocalJsonLocalization needs real time to load its asset.
    await tester.runAsync(() async {
      await tester.pumpWidget(
          HandrillsApp(showAds: false, configService: FixedConfigService()));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    expect(find.byType(KeyboardMessagePage), findsOneWidget);
    expect(find.byType(MainMenu), findsNothing);

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.byType(KeyboardMessagePage), findsNothing);
    expect(find.byType(MainMenu), findsOneWidget);
    // Nothing to go back to: the page is replaced, not pushed over.
    expect(find.byType(BackButton), findsNothing);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('isFirstTime'), isFalse);
  });

  testWidgets(
      'with accounts on, first launch asks for a login, then Skip '
      'opens the menu', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(() async {
      await tester.pumpWidget(HandrillsApp(
        showAds: false,
        configService: FixedConfigService(const Config(enableAuth: true)),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FilledButton));
    // The login button's pulse runs twice, then stops.
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsNothing);
    expect(find.byType(MainMenu), findsOneWidget);
  });
}
