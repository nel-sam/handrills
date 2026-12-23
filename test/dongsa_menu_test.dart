import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_themes.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/state/dongsa/dongsa_study_store.dart';
import 'package:handrills/widgets/dongsa_exercise/dongsa_exercise.dart';
import 'package:handrills/widgets/menus/dongsa/dongsa_choose_menu.dart';
import 'package:handrills/widgets/menus/dongsa/dongsa_menu.dart';
import 'package:handrills/widgets/menus/dongsa/dongsa_verb_row.dart';
import 'package:handrills/widgets/menus/menu_filter_chip.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpMenu(WidgetTester tester, {ThemeData? theme}) async {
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
        home: const DongsaMenu(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder chip(String label) => find.descendant(
        of: find.byType(MenuFilterChip),
        matching: find.text(label),
      );

  Future<void> openChooser(WidgetTester tester) async {
    await tester.tap(find.text('Choose verbs'));
    await tester.pumpAndSettle();
    expect(find.byType(DongsaChooseMenu), findsOneWidget);
  }

  testWidgets('shows the session, progress and the chooser', (tester) async {
    await pumpMenu(tester);

    expect(find.text('10 verbs'), findsOneWidget);
    expect(find.text('${dongsaBank.length} verbs'), findsOneWidget);
    expect(find.text('${dongsaBank.length} new'), findsOneWidget);
    expect(find.text('Choose verbs'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets("Start opens today's session", (tester) async {
    await pumpMenu(tester);

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    expect(find.byType(DongsaExercise), findsOneWidget);
    expect(find.text('1 / 10'), findsOneWidget);
  });

  testWidgets('groups and ticks narrow the chosen verbs', (tester) async {
    await pumpMenu(tester, theme: handrillsDarkTheme);
    await openChooser(tester);

    expect(
      find.text('Start with ${dongsaBank.length} verbs'),
      findsOneWidget,
    );

    // Leave only the ㅂ irregular group on.
    for (final label in [
      'Regular',
      '하다 verbs',
      'ㄹ stem',
      '으 stem',
      'ㄷ irregular',
      '르 irregular',
      'ㅅ irregular',
    ]) {
      await tester.tap(chip(label));
      await tester.pump();
    }
    expect(find.text('2 VERBS MATCH'), findsOneWidget);
    expect(find.byType(DongsaVerbRow), findsNWidgets(2));

    await tester.tap(find.text('눕다'));
    await tester.pump();
    expect(find.text('Start with 1 verbs'), findsOneWidget);

    await tester.tap(find.text('Start with 1 verbs'));
    await tester.pumpAndSettle();
    expect(find.byType(DongsaExercise), findsOneWidget);
    expect(find.text('돕다'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reset turns every group back on', (tester) async {
    await pumpMenu(tester);
    await openChooser(tester);

    await tester.tap(chip('Regular'));
    await tester.pump();
    await tester.tap(find.text('Reset'));
    await tester.pump();

    expect(
      find.text('Start with ${dongsaBank.length} verbs'),
      findsOneWidget,
    );
  });

  testWidgets('the chooser shows progress made while it is open',
      (tester) async {
    await pumpMenu(tester);
    await openChooser(tester);
    DongsaVerbRow row() => tester.widget<DongsaVerbRow>(
          find.byKey(const ValueKey('dongsa-row-끄다')),
        );
    expect(row().completedCount, 0);

    final menu = tester.widget<DongsaChooseMenu>(find.byType(DongsaChooseMenu));
    await tester
        .runAsync(() => menu.store.recordResult('끄다', StudyResult.perfect));
    await tester.pump();

    expect(row().completedCount, 1);
  });
}
