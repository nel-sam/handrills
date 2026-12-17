import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/dongsa_forms.dart';
import 'package:handrills/state/dongsa/dongsa_exercise_state.dart';
import 'package:handrills/widgets/dongsa_exercise/dongsa_answer_cell.dart';
import 'package:handrills/widgets/dongsa_exercise/dongsa_exercise_state_area.dart';
import 'package:handrills/widgets/menus/cards/square_menu_card.dart';
import 'package:material_ui/material_ui.dart';

import 'answer_input.dart';
import 'app.dart';

/// Starts the app and opens the verb menu from the main menu's Verbs card.
Future<void> openVerbMenu(WidgetTester tester,
    {bool smallPhone = false}) async {
  await startApp(tester, smallPhone: smallPhone);
  await tapAndSettle(
    tester,
    find.widgetWithText(SquareMenuCard, HD.t('verbs')),
  );
}

/// The verb on screen in the exercise.
DongsaExerciseState activeVerb(WidgetTester tester) => tester
    .widget<DongsaExerciseStateArea>(find.byType(DongsaExerciseStateArea))
    .state;

Finder verbCell(DongsaForm form) =>
    find.byKey(ValueKey('dongsa-cell-${form.key}'));

/// Taps a form's cell, making it the one the input answers.
Future<void> selectForm(WidgetTester tester, DongsaForm form) async {
  await tapAndSettle(tester, verbCell(form));
  await pause(tester);
}

/// Types every form of the verb on screen, in order. Solving a form moves
/// the input on to the next unsolved one.
Future<void> solveActiveVerb(WidgetTester tester, {bool spaced = true}) async {
  final verb = activeVerb(tester);
  for (final form in verb.forms) {
    if (verb.activeFormKey != form.key) await selectForm(tester, form);
    await typeSlowly(
      tester,
      answerInput(),
      spaced ? form.answer : form.answer.replaceAll(' ', ''),
    );
  }
}

/// Checks a conjugation cell's fill: green when solved on its own, gold when
/// solved with a hint, plain when unsolved.
void expectVerbCell(
  WidgetTester tester,
  DongsaForm form, {
  required bool solved,
  required bool hinted,
}) {
  final cell = verbCell(form);
  final colors = Theme.of(tester.element(cell)).colorScheme;
  final fill = tester
      .widget<Material>(
        find.descendant(of: cell, matching: find.byType(Material)).first,
      )
      .color;
  final expected = !solved
      ? colors.surfaceContainerLow
      : hinted
          ? colors.secondaryContainer
          : colors.tertiaryContainer;
  expect(fill, expected, reason: '${form.key} cell');
  final widget = tester.widget<DongsaAnswerCell>(cell);
  expect(widget.isSolved, solved, reason: '${form.key} solved');
  expect(widget.isHinted, hinted, reason: '${form.key} hinted');
  if (solved) {
    expect(
      find.descendant(of: cell, matching: find.text(form.answer)),
      findsOneWidget,
    );
  }
}
