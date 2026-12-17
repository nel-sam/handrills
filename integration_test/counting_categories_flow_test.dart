import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/state/susja/count/count_category.dart';
import 'package:handrills/state/susja/count/count_exercise_state.dart';
import 'package:handrills/widgets/menus/cards/square_menu_card.dart';
import 'package:handrills/widgets/menus/cards/wide_menu_card.dart';
import 'package:handrills/widgets/menus/counting_categories/counting_categories_menu.dart';
import 'package:handrills/widgets/menus/counting_categories/counting_category_tile.dart';
import 'package:handrills/widgets/susja_exercise/counting.dart/counting_exercise_state_area.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/answer_input.dart';
import 'support/app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a session only asks about the selected categories',
      (tester) async {
    await _openCategories(tester);
    final total = CountCategory.values.length;
    expect(_cardCount(total, total), findsOneWidget);

    // Keep only Books and Days: one native and one Sino counter.
    await tapAndSettle(tester, find.text(HD.t('clear')));
    expect(_cardCount(0, total), findsOneWidget);
    await tapAndSettle(tester, _tile(CountCategory.books));
    await tapAndSettle(tester, _tile(CountCategory.days));
    expect(_cardCount(2, total), findsOneWidget);

    await tapAndSettle(tester, find.text(HD.t('start')));
    const allowed = {CountCategory.books, CountCategory.days};
    for (var i = 0; i < 5; i++) {
      final question = _activeQuestion(tester);
      expect(allowed, contains(question.category));
      expect(question.count, inInclusiveRange(1, question.category.maxCount));
      expect(question.correctAnswers.first,
          endsWith(' ${question.category.counter}'));
      await tapAndSettle(tester, find.text(HD.t('next')));
    }
  });

  testWidgets('Start is off with no category selected', (tester) async {
    await _openCategories(tester);

    await tapAndSettle(tester, find.text(HD.t('clear')));

    final start = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text(HD.t('start')),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    );
    expect(start.onPressed, isNull);

    await tapAndSettle(tester, find.text(HD.t('selectall')));
    final total = CountCategory.values.length;
    expect(_cardCount(total, total), findsOneWidget);
  });

  testWidgets('the selection is remembered after leaving', (tester) async {
    await _openCategories(tester);
    await tapAndSettle(tester, _tile(CountCategory.people));
    final total = CountCategory.values.length;
    expect(_cardCount(total - 1, total), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Back'));
    await tapAndSettle(
      tester,
      find.widgetWithText(WideMenuCard, HD.t('counting')),
    );

    expect(_cardCount(total - 1, total), findsOneWidget);
    expect(
      tester.widget<CountingCategoryTile>(_tile(CountCategory.people)).selected,
      isFalse,
    );
  });

  testWidgets('answering updates the category status', (tester) async {
    await _openCategories(tester);
    await tapAndSettle(tester, find.text(HD.t('clear')));
    await tapAndSettle(tester, _tile(CountCategory.animals));
    expect(_status(tester, CountCategory.animals), HD.t('counting_new'));

    await tapAndSettle(tester, find.text(HD.t('start')));
    await typeSlowly(
      tester,
      answerInput(),
      _activeQuestion(tester).correctAnswers.first,
    );
    await continueFromRewardSheet(tester, HD.t('next'));
    await tapAndSettle(tester, find.byTooltip('Back'));
    await pumpUntilFound(tester, find.byType(CountingCategoriesMenu));

    expect(
      _status(tester, CountCategory.animals),
      HD.t('counting_just_started'),
    );
  });
}

Future<void> _openCategories(WidgetTester tester) async {
  await startApp(tester);
  await tapAndSettle(
    tester,
    find.widgetWithText(SquareMenuCard, HD.t('numbersExercise')),
  );
  await tapAndSettle(
    tester,
    find.widgetWithText(WideMenuCard, HD.t('counting')),
  );
}

Finder _tile(CountCategory category) =>
    find.byKey(ValueKey('counting-category-${category.key}'));

Finder _cardCount(int selected, int total) => find.text(
      HD.t(
        'counting_categories_selected',
        inserts: [selected.toString(), total.toString()],
      ),
    );

String _status(WidgetTester tester, CountCategory category) =>
    tester.widget<CountingCategoryTile>(_tile(category)).status;

CountExerciseState _activeQuestion(WidgetTester tester) => tester
    .widget<CountingExerciseStateArea>(find.byType(CountingExerciseStateArea))
    .state;
