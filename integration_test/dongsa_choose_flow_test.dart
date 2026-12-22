import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/lang_data/dongsa_group.dart';
import 'package:handrills/state/dongsa/dongsa_study_store.dart';
import 'package:handrills/widgets/dongsa_exercise/dongsa_exercise.dart';
import 'package:handrills/widgets/menus/dongsa/dongsa_choose_menu.dart';
import 'package:handrills/widgets/menus/dongsa/dongsa_menu.dart';
import 'package:handrills/widgets/menus/dongsa/dongsa_verb_row.dart';
import 'package:handrills/widgets/menus/menu_filter_chip.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_exercise_reward_sheet.dart';

import 'support/answer_input.dart';
import 'support/app.dart';
import 'support/verbs.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the menu starts with every verb new', (tester) async {
    await openVerbMenu(tester);

    final total = dongsaBank.length;
    expect(find.text('10 ${HD.t('dongsa_verb_count')}'), findsOneWidget);
    expect(find.text('0 ${HD.t('dongsa_to_review')}'), findsOneWidget);
    expect(find.text('10 ${HD.t('dongsa_new')}'), findsOneWidget);
    expect(find.text('$total ${HD.t('dongsa_verb_count')}'), findsOneWidget);
    expect(find.text('$total ${HD.t('dongsa_new')}'), findsOneWidget);
  });

  testWidgets('a finished session updates the menu', (tester) async {
    await openVerbMenu(tester);
    await tapAndSettle(tester, find.text(HD.t('start')));
    final verb = activeVerb(tester);

    await solveActiveVerb(tester);
    expect(find.byType(NExerciseRewardSheet), findsOneWidget);
    await continueFromRewardSheet(tester, HD.t('next_verb'));
    await tapAndSettle(tester, find.byTooltip('Back'));
    await pumpUntilFound(tester, find.byType(DongsaMenu));

    // Opening a verb marks it seen, so the practiced verb and the one after
    // it are learning now, and lead the next session.
    expect(find.text('2 ${HD.t('dongsa_learning')}'), findsOneWidget);
    expect(find.text('2 ${HD.t('dongsa_to_review')}'), findsOneWidget);
    final store = await DongsaStudyStore.load();
    expect(store.completedPracticeCount(verb.dongsa.infinitive), 1);
  });

  testWidgets('groups narrow the list and the session', (tester) async {
    await _openChooser(tester);
    final total = dongsaBank.length;
    expect(_startWith(total), findsOneWidget);
    expect(_matchCount(total), findsOneWidget);

    await _keepOnlyGroups(tester, {DongsaGroup.bIrregular, DongsaGroup.hada});
    final expected = dongsaBank
        .where((verb) =>
            verb.group == DongsaGroup.bIrregular ||
            verb.group == DongsaGroup.hada)
        .map((verb) => verb.infinitive)
        .toSet();
    expect(_matchCount(expected.length), findsOneWidget);
    expect(find.byType(DongsaVerbRow), findsNWidgets(expected.length));

    await tapAndSettle(tester, _startWith(expected.length));
    final seen = <String>{};
    for (var i = 0; i < expected.length; i++) {
      seen.add(activeVerb(tester).dongsa.infinitive);
      if (i < expected.length - 1) {
        await tapAndSettle(tester, find.text(HD.t('next_verb')));
        await pumpUntilFound(
          tester,
          find.text('${i + 2} / ${expected.length}'),
        );
      }
    }
    expect(seen, expected);
  });

  testWidgets('an unticked verb stays off when its group comes back',
      (tester) async {
    await _openChooser(tester);
    final total = dongsaBank.length;

    await tapAndSettle(tester, _row('켜다'));
    expect(_startWith(total - 1), findsOneWidget);
    expect(tester.widget<DongsaVerbRow>(_row('켜다')).selected, isFalse);

    await _scrollToTop(tester);
    await tapAndSettle(tester, _chip(DongsaGroup.regular));
    await tapAndSettle(tester, _chip(DongsaGroup.regular));

    expect(tester.widget<DongsaVerbRow>(_row('켜다')).selected, isFalse);
    expect(_startWith(total - 1), findsOneWidget);
  });

  testWidgets('no group on lists nothing and turns Start off', (tester) async {
    await _openChooser(tester);

    await _keepOnlyGroups(tester, {});

    expect(find.text(HD.t('dongsa_no_matching_verbs')), findsOneWidget);
    expect(find.byType(DongsaVerbRow), findsNothing);
    final start = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: _startWith(0),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    );
    expect(start.onPressed, isNull);

    await tapAndSettle(tester, find.text(HD.t('dongsa_reset')));
    expect(_startWith(dongsaBank.length), findsOneWidget);
  });

  testWidgets('finishing a chosen verb shows its progress on return',
      (tester) async {
    await _openChooser(tester);
    await _chooseOnly(tester, '쓰다');
    expect(_dashes(tester, '쓰다'), 0);

    await tapAndSettle(tester, _startWith(1));
    await solveActiveVerb(tester);
    await _finishSession(tester);

    expect(_dashes(tester, '쓰다'), 1);
    await tapAndSettle(
      tester,
      _statusChip(HD.t('dongsa_status_review')),
    );
    expect(find.byType(DongsaVerbRow), findsOneWidget);
    expect(_row('쓰다'), findsOneWidget);
    await tapAndSettle(tester, _statusChip(HD.t('dongsa_status_new')));
    expect(_row('쓰다'), findsNothing);
  });

  testWidgets('three perfect runs master a verb', (tester) async {
    await _openChooser(tester);
    await _chooseOnly(tester, '돕다');
    final mastery = DongsaStudyStore.masteryThreshold;

    for (var run = 1; run <= mastery; run++) {
      await tapAndSettle(tester, _startWith(1));
      await solveActiveVerb(tester);
      final verb = activeVerb(tester);
      expectRewardSheet(
        tester,
        hinted: false,
        message: HD.t(
          run == mastery
              ? 'dongsa_mastered_message'
              : 'dongsa_complete_message',
          inserts: [verb.forms.length.toString(), '돕다'],
        ),
      );
      await _finishSession(tester);
      expect(_dashes(tester, '돕다'), run);
    }

    await tapAndSettle(
      tester,
      _statusChip(HD.t('dongsa_status_mastered')),
    );
    expect(_row('돕다'), findsOneWidget);
    expect(find.byType(DongsaVerbRow), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Back'));
    await pumpUntilFound(tester, find.byType(DongsaMenu));
    expect(find.text('1 ${HD.t('dongsa_mastered')}'), findsOneWidget);
  });
}

/// Scrolls the chooser back up to its chips. Tapping a row scrolls it to the
/// top, and the list only builds what's near the screen.
Future<void> _scrollToTop(WidgetTester tester) async {
  tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position
      .jumpTo(0);
  await settle(tester);
}

Future<void> _openChooser(WidgetTester tester) async {
  await openVerbMenu(tester);
  await tapAndSettle(tester, find.text(HD.t('dongsa_choose_verbs')));
  await pumpUntilFound(tester, find.byType(DongsaChooseMenu));
}

Finder _chip(DongsaGroup group) => find.descendant(
      of: find.byType(MenuFilterChip),
      matching: find.text(HD.t(group.labelKey)),
    );

Finder _statusChip(String label) => find.descendant(
      of: find.byType(MenuFilterChip),
      matching: find.text(label),
    );

Finder _row(String infinitive) =>
    find.byKey(ValueKey('dongsa-row-$infinitive'));

Finder _startWith(int count) => find.text(
      HD.t('dongsa_start_with', inserts: [count.toString()]),
    );

Finder _matchCount(int count) => find.text(
      HD.t('dongsa_verbs_match', inserts: [count.toString()]).toUpperCase(),
    );

int _dashes(WidgetTester tester, String infinitive) =>
    tester.widget<DongsaVerbRow>(_row(infinitive)).completedCount;

/// Turns every group chip off except [groups].
Future<void> _keepOnlyGroups(
  WidgetTester tester,
  Set<DongsaGroup> groups,
) async {
  for (final group in DongsaGroup.values) {
    if (!groups.contains(group)) await tapAndSettle(tester, _chip(group));
  }
}

/// Leaves only [infinitive] ticked: its group alone, and its group mates
/// unticked.
Future<void> _chooseOnly(WidgetTester tester, String infinitive) async {
  final verb = dongsaBank.firstWhere((verb) => verb.infinitive == infinitive);
  await _keepOnlyGroups(tester, {verb.group});
  for (final other in dongsaBank) {
    if (other.group == verb.group && other.infinitive != infinitive) {
      await tapAndSettle(tester, _row(other.infinitive));
    }
  }
  await _scrollToTop(tester);
  expect(_startWith(1), findsOneWidget);
}

/// Continues from the last verb's reward sheet back to the chooser.
Future<void> _finishSession(WidgetTester tester) async {
  await continueFromRewardSheet(tester, HD.t('finish_session'));
  await pumpUntil(
    tester,
    () => find.byType(DongsaExercise).evaluate().isEmpty,
    description: 'the verb exercise to close',
  );
  expect(find.byType(DongsaChooseMenu), findsOneWidget);
}
