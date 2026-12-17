import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/widgets/menus/cards/square_menu_card.dart';
import 'package:handrills/widgets/menus/cards/wide_menu_card.dart';
import 'package:handrills/widgets/susja_exercise/sigan_exercise/clock.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/answer_input.dart';
import 'support/app.dart';
import 'support/keyboard.dart';
import 'support/verbs.dart';

/// Every screen on the smallest supported iPhone (SE), scrolled to the end:
/// Flutter fails the test on any overflow. Screens with inputs also check
/// that the keyboard doesn't cover the input being typed in, or the buttons
/// needed next.
///
/// The simulator can't display this layout, so these runs can't be watched.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('main menu', (tester) async {
    await startApp(tester, smallPhone: true);
    await scrollToEnd(tester);
  });

  testWidgets('verb menu and chooser', (tester) async {
    await openVerbMenu(tester, smallPhone: true);
    await scrollToEnd(tester);
    await tapAndSettle(tester, find.text(HD.t('dongsa_choose_verbs')));
    await scrollToEnd(tester);
    // Start stays pinned under the list.
    expectAboveKeyboard(
      tester,
      find.text(
        HD.t('dongsa_start_with', inserts: [dongsaBank.length.toString()]),
      ),
    );
  });

  testWidgets('verb exercise with the keyboard open, and the verb chart',
      (tester) async {
    await openVerbMenu(tester, smallPhone: true);
    await tapAndSettle(tester, find.text(HD.t('start')));
    await scrollToEnd(tester);
    await openKeyboardOn(tester, answerInput());
    expectAboveKeyboard(tester, answerInput());
    expectAboveKeyboard(tester, find.text(HD.t('next_verb')));
    _expectChartHiddenWhileTyping(HD.t('verbChart'));
    await hideKeyboard(tester);
    await tapAndSettle(tester, find.text(HD.t('verbChart')));
    await scrollToEnd(tester);
  });

  testWidgets('numbers menu, time with the keyboard open and number chart',
      (tester) async {
    await _openNumbersMenu(tester);
    await scrollToEnd(tester);
    await tapAndSettle(
      tester,
      find.widgetWithText(SquareMenuCard, HD.t('time')),
    );
    await scrollToEnd(tester);
    // Three fields stack up here: each has to be visible when focused, and
    // the clock with it.
    await _expectEachInputAboveKeyboard(
      tester,
      question: (_) => find.byType(Clock),
    );
    _expectChartHiddenWhileTyping(HD.t('numberChart'));
    await hideKeyboard(tester);
    await tapAndSettle(tester, find.text(HD.t('numberChart')));
    await scrollToEnd(tester);
  });

  testWidgets('age with the keyboard open', (tester) async {
    await _openNumbersMenu(tester);
    await tapAndSettle(
      tester,
      find.widgetWithText(SquareMenuCard, HD.t('age')),
    );
    await scrollToEnd(tester);
    await _expectEachInputAboveKeyboard(tester, button: HD.t('next'));
    _expectChartHiddenWhileTyping(HD.t('numberChart'));
  });

  testWidgets('counting categories and counting with the keyboard open',
      (tester) async {
    await _openNumbersMenu(tester);
    await tapAndSettle(
      tester,
      find.widgetWithText(WideMenuCard, HD.t('counting')),
    );
    await scrollToEnd(tester);
    await tapAndSettle(tester, find.text(HD.t('start')));
    await scrollToEnd(tester);
    await _expectEachInputAboveKeyboard(tester, button: HD.t('next'));
    _expectChartHiddenWhileTyping(HD.t('numberChart'));
  });
}

/// Scrolls every scroll view on screen to its end, a few times over for lists
/// that build more rows as they go.
Future<void> scrollToEnd(WidgetTester tester) async {
  for (var pass = 0; pass < 5; pass++) {
    var moved = false;
    for (final state in tester.stateList<ScrollableState>(
      find.byType(Scrollable),
    )) {
      final position = state.position;
      if (position.pixels >= position.maxScrollExtent) continue;
      position.jumpTo(position.maxScrollExtent);
      moved = true;
    }
    await settle(tester);
    if (!moved) return;
  }
}

/// Focuses each answer input in turn with the keyboard open, checking that it,
/// the [question] it answers and the [button] the learner needs next are all
/// above the keyboard and not scrolled away under the top of the screen.
Future<void> _expectEachInputAboveKeyboard(
  WidgetTester tester, {
  String? button,
  Finder Function(Finder input)? question,
}) async {
  final inputs = answerInputCount(tester);
  expect(inputs, greaterThan(0));
  for (var index = 0; index < inputs; index++) {
    final input = answerInput(index);
    await openKeyboardOn(tester, input);
    expectAboveKeyboard(tester, input);
    if (question != null) expectAboveKeyboard(tester, question(input));
    if (button != null) expectAboveKeyboard(tester, find.text(button));
  }
}

/// The chart button gives the input room while the keyboard is open.
void _expectChartHiddenWhileTyping(String chart) =>
    expect(find.text(chart), findsNothing);

Future<void> _openNumbersMenu(WidgetTester tester) async {
  await startApp(tester, smallPhone: true);
  await tapAndSettle(
    tester,
    find.widgetWithText(SquareMenuCard, HD.t('numbersExercise')),
  );
}
