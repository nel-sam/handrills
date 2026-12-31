import 'dart:convert';

import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_themes.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/lang_data/dongsa_forms.dart';
import 'package:handrills/state/study/study_tuning.dart';
import 'package:handrills/widgets/dongsa_exercise/dongsa_answer_cell.dart';
import 'package:handrills/widgets/dongsa_exercise/dongsa_exercise.dart';
import 'package:handrills/widgets/dongsa_exercise/verb_chart.dart';
import 'package:handrills/widgets/shared/hd_chart_button.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/study/study_progress.dart';
import 'package:nrs_flutter_lib/widgets/n_exercise_reward_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/recording_sync.dart';

void main() {
  Dongsa verb(String infinitive) =>
      dongsaBank.firstWhere((dongsa) => dongsa.infinitive == infinitive);

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpExercise(WidgetTester tester) async {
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
        home: DongsaExercise(
          selectedVerbs: [verb('먹다'), verb('가다')],
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Types every form of 먹다 into the active input, which moves on to the
  /// next unsolved form after each correct answer.
  Future<void> answerAllForms(WidgetTester tester, {bool spaced = true}) async {
    for (final form in dongsaForms(verb('먹다'))) {
      await tester.enterText(
        find.byType(TextField),
        spaced ? form.answer : form.answer.replaceAll(' ', ''),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  testWidgets('shows the verb, its position and a cell per form',
      (tester) async {
    await pumpExercise(tester);

    expect(find.text('먹다'), findsOneWidget);
    expect(find.text('To eat'), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.byType(DongsaAnswerCell), findsNWidgets(8));
    expect(find.text('0 / 8'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('EN hides the translation and remembers it', (tester) async {
    await pumpExercise(tester);

    await tester.tap(find.text('EN'));
    await tester.pump();

    expect(find.text('To eat'), findsNothing);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('showVerbTranslations'), isFalse);
  });

  testWidgets('solving every form saves mastery and moves to the next verb',
      (tester) async {
    await pumpExercise(tester);

    await answerAllForms(tester, spaced: false);

    expect(find.text('8 / 8'), findsOneWidget);
    expect(find.byType(NExerciseRewardSheet), findsOneWidget);
    // Every form is listed on the sheet, spaced, with its label.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('reward-answers')),
        matching: find.text('먹었어'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('reward-answers')),
        matching: find.text('Negative Past'),
      ),
      findsOneWidget,
    );
    final preferences = await SharedPreferences.getInstance();
    final counts = preferences.getString('dongsaCompletionCounts');
    expect(counts, isNotNull);
    expect(jsonDecode(counts!), {'먹다': 1});

    await tester.tap(find.text('Next verb').last);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('가다'), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a hint completes the verb without raising mastery',
      (tester) async {
    final sync = RecordingSync.install();
    await pumpExercise(tester);

    await tester.tap(find.byIcon(Icons.lightbulb_outline));
    await tester.pump();
    await answerAllForms(tester);

    expect(find.byType(NExerciseRewardSheet), findsOneWidget);
    expect(
      find.text('You used a hint, so your mastery score is unchanged.'),
      findsOneWidget,
    );
    // The hint only counts against the form it was used on.
    final event = sync.events.single;
    expect(event.result, StudyResult.hinted);
    expect(event.abilities, hasLength(8));
    expect(event.abilities['verb_casual_present'], StudyResult.hinted);
    expect(event.abilities['verb_casual_past'], StudyResult.perfect);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('dongsaCompletionCounts'), '{"먹다":0}');
    // The hinted result is saved, which makes the verb a learning one.
    expect(preferences.getString('dongsaHistory'), contains('"r":"h"'));
  });

  testWidgets(
      'Next past an unanswered verb saves a corrected result; going '
      'back saves nothing', (tester) async {
    await pumpExercise(tester);
    final preferences = await SharedPreferences.getInstance();

    await tester.tap(find.text('Next verb'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
    final history = jsonDecode(preferences.getString('dongsaHistory')!)
        as Map<String, dynamic>;
    expect(history.keys, ['먹다']);
    expect((history['먹다'] as Map)['r'], 'c');

    await tester.tap(find.byTooltip('Previous'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2'), findsOneWidget);
    final after = jsonDecode(preferences.getString('dongsaHistory')!)
        as Map<String, dynamic>;
    expect(after.keys, ['먹다']);
    expect((after['먹다'] as Map)['r'], 'c');
  });

  testWidgets('tuning that arrives mid-session waits for the next session',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'dongsaCompletionCounts': jsonEncode({'먹다': 3}),
    });
    addTearDown(() => useStudyMix(null));
    await pumpExercise(tester);

    // From the API, mid-session: one imperfect result would drop a mastered
    // verb to 0.
    useStudyMix(handrillsStudyMix.copyWith(
      rustiness: const RustinessRule(imperfectInARow: 1, dropTo: 0),
    ));
    await tester.tap(find.text('Next verb'));
    await tester.pumpAndSettle();

    // The session keeps the rule it started with: two in a row.
    final preferences = await SharedPreferences.getInstance();
    expect(
      jsonDecode(preferences.getString('dongsaCompletionCounts')!),
      {'먹다': 3},
    );
  });

  testWidgets('the info button opens the verb chart with every form',
      (tester) async {
    await pumpExercise(tester);

    // About this verb only, so it isn't in the button row.
    expect(find.byType(HdChartButton), findsNothing);
    await tester.tap(find.byTooltip('Verb chart'));
    await tester.pumpAndSettle();

    expect(find.byType(VerbChart), findsOneWidget);
    expect(find.text('안 먹어'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('먹지 말자'), 100);
    expect(find.text('먹지 말자'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
