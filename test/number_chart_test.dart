import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_themes.dart';
import 'package:handrills/widgets/susja_exercise/number_chart/number_block.dart';
import 'package:handrills/widgets/susja_exercise/number_chart/number_chart.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpChart(WidgetTester tester, ThemeData theme) async {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: [
        MapLocalization.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en', 'US')],
      theme: theme,
      home: const NumberChart(),
    ),
  );
  await tester.pumpAndSettle();
}

final _scrollView = find.byType(CustomScrollView);

void main() {
  for (final (name, theme) in [
    ('light', handrillsLightTheme),
    ('dark', handrillsDarkTheme),
  ]) {
    testWidgets(
        'shows native numbers with counter forms, then 0 to 100 '
        '($name)', (tester) async {
      await _pumpChart(tester, theme);

      final first = find.byType(NumberBlock).first;
      expect(tester.getSize(first).width, tester.getSize(first).height);
      // 1: 하나, and 한 before counters.
      expect(find.text('하나'), findsOneWidget);
      expect(find.text('한'), findsOneWidget);
      expect(find.text('다섯'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('아흔아홉'),
        500,
        scrollable: find.descendant(
          of: _scrollView,
          matching: find.byType(Scrollable),
        ),
      );
      await tester.scrollUntilVisible(
        find.text('백'),
        500,
        scrollable: find.descendant(
          of: _scrollView,
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text('Sino-Korean Numbers'), findsNothing,
          reason: 'scrolled past the header');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('collapsing native numbers brings Sino-Korean right up',
      (tester) async {
    await _pumpChart(tester, handrillsLightTheme);
    final nativeHeader = find.text('Native Numbers');
    final sinoHeader = find.text('Sino-Korean Numbers');
    expect(sinoHeader.hitTestable(), findsNothing);

    await tester.tap(nativeHeader);
    await tester.pumpAndSettle();

    expect(find.text('하나'), findsNothing);
    expect(sinoHeader.hitTestable(), findsOneWidget);
    expect(find.text('영'), findsOneWidget);
    expect(find.text('일'), findsOneWidget);

    await tester.tap(sinoHeader);
    await tester.pumpAndSettle();
    expect(find.byType(NumberBlock), findsNothing);

    await tester.tap(nativeHeader);
    await tester.pumpAndSettle();
    expect(find.text('하나'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
