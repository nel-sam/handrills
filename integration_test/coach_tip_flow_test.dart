import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/state/susja/count/count_category.dart';
import 'package:handrills/widgets/menus/cards/square_menu_card.dart';
import 'package:handrills/widgets/menus/cards/wide_menu_card.dart';
import 'package:handrills/widgets/susja_exercise/number_chart/number_chart.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_coach_tip_sheet.dart';

import 'support/app.dart';

/// The coach tip sheet opened from the info button on each number exercise.
/// Every tip has the same parts: the coach label and avatar, a title, the
/// guidance, a row of example cards, the Number chart link and Got it.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Time', () {
    testWidgets('the coach tip shows native hour examples', (tester) async {
      await _openSquare(tester, 'time');
      await _openCoachTip(tester);
      _expectCommonParts(tester);
      expect(_inSheet(find.text(HD.t('typeTheTime'))), findsOneWidget);
      expect(_inSheet(find.text(HD.t('timeDesc'))), findsOneWidget);
      _expectExamples(
        heading: HD.t('nativeNumbers'),
        readings: ['한 시', '두 시', '세 시'],
      );
    });

    testWidgets('Got it closes the tip', (tester) async {
      await _openSquare(tester, 'time');
      await _openCoachTip(tester);
      await _expectGotItCloses(tester);
    });

    testWidgets('the link opens the Number chart', (tester) async {
      await _openSquare(tester, 'time');
      await _openCoachTip(tester);
      await _expectLinkOpensNumberChart(tester);
    });
  });

  group('Age', () {
    testWidgets('the coach tip shows native age examples', (tester) async {
      await _openSquare(tester, 'age');
      await _openCoachTip(tester);
      _expectCommonParts(tester);
      expect(_inSheet(find.text(HD.t('age'))), findsOneWidget);
      expect(_inSheet(find.text(HD.t('ageDesc'))), findsOneWidget);
      _expectExamples(
        heading: HD.t('nativeNumbers'),
        readings: ['한 살', '두 살', '세 살'],
      );
    });

    testWidgets('Got it closes the tip', (tester) async {
      await _openSquare(tester, 'age');
      await _openCoachTip(tester);
      await _expectGotItCloses(tester);
    });

    testWidgets('the link opens the Number chart', (tester) async {
      await _openSquare(tester, 'age');
      await _openCoachTip(tester);
      await _expectLinkOpensNumberChart(tester);
    });
  });

  group('Counting', () {
    testWidgets('a native category shows native examples with its counter',
        (tester) async {
      await _openCounting(tester, only: CountCategory.people);
      await _openCoachTip(tester);
      _expectCommonParts(tester);
      expect(_sheet(tester).title, HD.t('people'));
      _expectExamples(
        heading: HD.t('nativeNumbers'),
        readings: ['한 명', '두 명', '세 명'],
      );
      expect(
          _inSheet(find.text(HD.t('sinoNumbers').toUpperCase())), findsNothing);
    });

    testWidgets('a Sino category shows Sino examples with its counter',
        (tester) async {
      await _openCounting(tester, only: CountCategory.months);
      await _openCoachTip(tester);
      _expectCommonParts(tester);
      expect(_sheet(tester).title, HD.t('months'));
      _expectExamples(
        heading: HD.t('sinoNumbers'),
        readings: ['일 개월', '이 개월', '삼 개월'],
      );
    });

    testWidgets('Got it closes the tip', (tester) async {
      await _openCounting(tester);
      await _openCoachTip(tester);
      await _expectGotItCloses(tester);
    });

    testWidgets('the link opens the Number chart', (tester) async {
      await _openCounting(tester);
      await _openCoachTip(tester);
      await _expectLinkOpensNumberChart(tester);
    });
  });
}

Future<void> _openNumbers(WidgetTester tester) async {
  await startApp(tester);
  await tapAndSettle(
    tester,
    find.widgetWithText(SquareMenuCard, HD.t('numbersExercise')),
  );
}

Future<void> _openSquare(WidgetTester tester, String labelKey) async {
  await _openNumbers(tester);
  await tapAndSettle(
    tester,
    find.widgetWithText(SquareMenuCard, HD.t(labelKey)),
  );
}

/// Opens Counting with every category, or with [only] that one selected.
Future<void> _openCounting(WidgetTester tester, {CountCategory? only}) async {
  await _openNumbers(tester);
  await tapAndSettle(
    tester,
    find.widgetWithText(WideMenuCard, HD.t('counting')),
  );
  if (only != null) {
    await tapAndSettle(tester, find.text(HD.t('clear')));
    await tapAndSettle(
      tester,
      find.byKey(ValueKey('counting-category-${only.key}')),
    );
  }
  await tapAndSettle(tester, find.text(HD.t('start')));
}

void _expectExamples({
  required String heading,
  required List<String> readings,
}) {
  expect(_inSheet(find.text(heading.toUpperCase())), findsOneWidget);
  for (final (index, reading) in readings.indexed) {
    expect(_inSheet(find.text('${index + 1}')), findsOneWidget);
    expect(_inSheet(find.text(reading)), findsOneWidget);
  }
}

Future<void> _openCoachTip(WidgetTester tester) async {
  await tapAndSettle(tester, find.byTooltip(HD.t('information')));
  await pumpUntilFound(tester, find.byType(NCoachTipSheet));
}

NCoachTipSheet _sheet(WidgetTester tester) =>
    tester.widget<NCoachTipSheet>(find.byType(NCoachTipSheet));

Finder _inSheet(Finder finder) =>
    find.descendant(of: find.byType(NCoachTipSheet), matching: finder);

void _expectCommonParts(WidgetTester tester) {
  final sheet = _sheet(tester);
  expect(_inSheet(find.text(HD.t('coach_tip').toUpperCase())), findsOneWidget);
  expect(_inSheet(find.text('쌤')), findsOneWidget);
  expect(_inSheet(find.text(sheet.title)), findsOneWidget);
  expect(_inSheet(find.text(sheet.description)), findsOneWidget);
  expect(_inSheet(find.text(HD.t('seeNumberChart'))), findsOneWidget);
  expect(_inSheet(find.text(HD.t('gotIt'))), findsOneWidget);
}

Future<void> _expectGotItCloses(WidgetTester tester) async {
  await tapAndSettle(tester, _inSheet(find.text(HD.t('gotIt'))));
  expect(find.byType(NCoachTipSheet), findsNothing);
  expect(find.byTooltip(HD.t('information')), findsOneWidget);
}

Future<void> _expectLinkOpensNumberChart(WidgetTester tester) async {
  await tapAndSettle(tester, _inSheet(find.text(HD.t('seeNumberChart'))));
  await pumpUntilFound(tester, find.byType(NumberChart));
  expect(find.byType(NCoachTipSheet), findsNothing);
}
