import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_themes.dart';
import 'package:handrills/state/susja/count/count_category.dart';
import 'package:handrills/state/susja/count/count_study_store.dart';
import 'package:handrills/widgets/menus/counting_categories/counting_categories_menu.dart';
import 'package:handrills/widgets/susja_exercise/counting.dart/counting_exercise.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_exercise_reward_sheet.dart';
import 'package:nrs_flutter_lib/study/study_progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpHome(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: handrillsLightTheme,
        localizationsDelegates: [
          MapLocalization.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en', 'US')],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: home,
      ),
    );
    await tester.pumpAndSettle();
  }

  group('categories menu', () {
    testWidgets('shows every category, selected, with Start', (tester) async {
      final store = await CountStudyStore.load();
      await pumpHome(tester, CountingCategoriesMenu(store: store));

      expect(find.text('10 of 10 categories'), findsOneWidget);
      for (final category in CountCategory.values) {
        await tester.scrollUntilVisible(
          find.byKey(ValueKey('counting-category-${category.key}')),
          100,
        );
      }
      expect(find.text('New'), findsWidgets);
    });

    testWidgets('Clear disables Start, and tapping a tile selects it',
        (tester) async {
      final store = await CountStudyStore.load();
      await pumpHome(tester, CountingCategoriesMenu(store: store));

      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(find.text('0 of 10 categories'), findsOneWidget);
      final start = find.widgetWithText(FilledButton, 'Start');
      expect(tester.widget<FilledButton>(start).onPressed, isNull);

      await tester.tap(find.byKey(const ValueKey('counting-category-people')));
      await tester.pumpAndSettle();
      expect(store.selectedCategories, [CountCategory.people]);
      expect(tester.widget<FilledButton>(start).onPressed, isNotNull);
    });

    testWidgets('Start opens a twelve-question session', (tester) async {
      final store = await CountStudyStore.load();
      await pumpHome(tester, CountingCategoriesMenu(store: store));

      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();

      expect(find.byType(CountingExercise), findsOneWidget);
      expect(find.text('1 / 12'), findsOneWidget);
    });
  });

  group('exercise', () {
    Future<CountStudyStore> pumpExercise(WidgetTester tester) async {
      final store = await CountStudyStore.load();
      await pumpHome(
        tester,
        CountingExercise(store: store, categories: const [CountCategory.days]),
      );
      return store;
    }

    String expectedAnswer(WidgetTester tester) {
      final count = int.parse(
        tester
            .widgetList<Text>(find.byType(Text))
            .map((text) => text.data ?? '')
            .firstWhere((data) => int.tryParse(data) != null),
      );
      // Days use Sino numbers, so the answer follows from the count.
      return _sinoDays(count);
    }

    testWidgets('a correct answer shows the reward and records it',
        (tester) async {
      final store = await pumpExercise(tester);

      final answer = expectedAnswer(tester);
      await tester.enterText(find.byType(TextField), answer);
      await tester.pumpAndSettle();

      expect(find.byType(NExerciseRewardSheet), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('reward-answers')),
          matching: find.text(answer),
        ),
        findsOneWidget,
      );
      expect(find.text('You got it right. Keep counting!'), findsOneWidget);
      expect(store.answerCount(CountCategory.days), 1);
    });

    testWidgets('Next on an unanswered question records it as wrong',
        (tester) async {
      final store = await pumpExercise(tester);

      await tester.tap(find.byTooltip('Next'));
      await tester.pumpAndSettle();

      expect(find.text('2 / 12'), findsOneWidget);
      expect(store.answerCount(CountCategory.days), 1);
      for (var i = 0; i < 9; i++) {
        await store.recordResult(CountCategory.days, StudyResult.perfect);
      }
      expect(store.percentCorrect(CountCategory.days), 90);
    });
  });
}

String _sinoDays(int count) {
  const digits = ['', '일', '이', '삼', '사', '오', '육', '칠', '팔', '구'];
  final tens = count ~/ 10;
  final ones = count % 10;
  final tensText = tens == 0 ? '' : '${tens == 1 ? '' : digits[tens]}십';
  return '$tensText${digits[ones]} 일';
}
