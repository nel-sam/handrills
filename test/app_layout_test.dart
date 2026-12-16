import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_themes.dart';
import 'package:handrills/main.dart';
import 'package:handrills/widgets/menus/main_menu.dart';
import 'package:handrills/widgets/shared/ad_card.dart';
import 'package:handrills/widgets/shared/hd_chart_button.dart';
import 'package:handrills/widgets/susja_exercise/age/age_exercise.dart';
import 'package:handrills/widgets/susja_exercise/number_chart/number_chart.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_footer_menu.dart';
import 'package:nrs_flutter_lib/widgets/n_home_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _exerciseApp(Widget home) => MaterialApp(
      theme: handrillsLightTheme,
      localizationsDelegates: [
        MapLocalization.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en', 'US')],
      home: home,
    );

/// The app itself uses [LocalJsonLocalization], whose asset load needs real
/// time to finish.
Future<void> _pumpApp(WidgetTester tester, HandrillsApp app) async {
  await tester.runAsync(() async {
    await tester.pumpWidget(app);
    await Future<void>.delayed(const Duration(milliseconds: 100));
  });
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'isFirstTime': false});
  });

  testWidgets('shows the main menu with no ad when ads are off',
      (tester) async {
    await _pumpApp(tester, const HandrillsApp(showAds: false));

    expect(find.byType(MainMenu), findsOneWidget);
    expect(find.byType(AdCard), findsNothing);
  });

  testWidgets('shows the ad once, below the screen', (tester) async {
    // On desktop the ad doesn't load, so no ads plugin is needed.
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await _pumpApp(tester, const HandrillsApp());

    expect(find.byType(AdCard), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(AdCard)).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.byType(MainMenu)).dy),
    );
  });

  testWidgets('exercise shows a chart button and no footer menu',
      (tester) async {
    // The balloons animate forever, so pumpAndSettle would never return.
    await tester.pumpWidget(_exerciseApp(const AgeExercise()));
    await tester.pump();

    expect(find.byType(HdChartButton), findsOneWidget);
    expect(find.byType(NFooterMenu), findsNothing);
    expect(find.byType(NHomeButton), findsNothing);
    expect(find.byType(AdCard), findsNothing);

    await tester.tap(find.byType(HdChartButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(NumberChart), findsOneWidget);
  });

  testWidgets('exercise hides the chart button while the keyboard is open',
      (tester) async {
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);

    // The balloons animate forever, so pumpAndSettle would never return.
    await tester.pumpWidget(_exerciseApp(const AgeExercise()));
    await tester.pump();

    expect(find.byType(HdChartButton), findsNothing);
    // Lets the nav notifier's debounce timer run out.
    await tester.pump(const Duration(milliseconds: 500));
  });
}
