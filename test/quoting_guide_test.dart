import 'dart:convert';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_themes.dart';
import 'package:handrills/lang_data/quoting/quoting_forms.dart';
import 'package:handrills/widgets/quoting_guide/quoting_guide.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (locale, theme) in [
    (const Locale('en', 'US'), handrillsLightTheme),
    (const Locale('es', 'MX'), handrillsDarkTheme),
  ]) {
    testWidgets('explains every ending on a small phone ($locale)',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          locale: locale,
          localizationsDelegates: [
            MapLocalization.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: [locale],
          home: const QuotingGuide(),
        ),
      );
      await tester.pumpAndSettle();

      final strings = jsonDecode(
        File('lib/i18n/$locale.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final guideKeys = strings.keys.where(
        // The tip is on the exercise, not in the guide.
        (key) => key.startsWith('quoting_guide') && key != 'quoting_guide_tip',
      );
      expect(guideKeys, isNotEmpty);
      for (final key in guideKeys) {
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Text &&
                widget.data?.replaceAll('\u2060', '') == strings[key],
          ),
          findsOneWidget,
          reason: key,
        );
      }
      // A missing translation shows its key.
      expect(find.textContaining('quoting_guide'), findsNothing);
      for (final combo in quoteCombos) {
        expect(
          find.textContaining(quoteEndingPattern(combo)),
          findsWidgets,
          reason: quoteComboKey(combo),
        );
      }
      for (final form in [
        '먹다 → 먹는다고',
        '살다 → 사냐고',
        '듣다 → 들으라고',
        '듣다 → 듣자고',
      ]) {
        expect(find.text(form, findRichText: true), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
