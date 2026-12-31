import 'package:nrs_flutter_lib/study/study_progress.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_themes.dart';
import 'package:handrills/state/enums.dart';
import 'package:handrills/state/exercise_nav_notifier.dart';
import 'package:handrills/state/susja/number_results.dart';
import 'package:handrills/state/susja/sigan/sigan_exercise_state.dart';
import 'package:handrills/state/susja/sigan/sigan_generator.dart';
import 'package:handrills/widgets/susja_exercise/sigan_exercise/sigan_exercise.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_coach_tip_sheet.dart';
import 'package:nrs_flutter_lib/widgets/n_exercise_reward_sheet.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/recording_sync.dart';

void main() {
  Future<void> pumpSiganExercise(WidgetTester tester) async {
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
        // Stops the clock's blinking colons, so pumpAndSettle can finish.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const SiganExercise(),
      ),
    );
    await tester.pumpAndSettle();
  }

  SiganExerciseState activeState(WidgetTester tester) =>
      Provider.of<ExerciseNavNotifier>(
        tester.element(find.byType(TextField).first),
        listen: false,
      ).getActive();

  Future<void> enterAnswers(
    WidgetTester tester,
    SiganExerciseState state, {
    bool spaced = true,
  }) async {
    final fields = find.byType(TextField);
    final answers = [
      state.correctHours.first,
      state.correctMins.first,
      state.correctSecs.first,
    ];
    for (var i = 0; i < answers.length; i++) {
      await tester.enterText(
        fields.at(i),
        spaced ? answers[i] : answers[i].replaceAll(' ', ''),
      );
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 300));
  }

  group('SiganGenerator', () {
    test('uses short Native forms for hours 1 to 12, Sino after', () {
      for (var i = 0; i < 300; i++) {
        final state = SiganGenerator.createExercise(i);
        final hour = int.parse(state.hour);
        expect(hour, inInclusiveRange(0, 23));
        expect(int.parse(state.min), inInclusiveRange(1, 59));
        expect(int.parse(state.sec), inInclusiveRange(1, 59));
        expect(state.correctHours, hasLength(2));
        if (hour == 1) expect(state.correctHours.first, '한 시');
        if (hour == 12) expect(state.correctHours.first, '열두 시');
        if (hour == 13) expect(state.correctHours.first, '십삼 시');
        expect(state.correctHours, isNot(contains('하나 시')));
      }
    });

    test('has a ten-question session', () {
      final nav = ExerciseNavNotifier(exerciseType: ExerciseType.Sigan);
      expect(nav.itemCount, 10);
    });
  });

  testWidgets('opens the ten-question time exercise with its coach tip',
      (tester) async {
    await pumpSiganExercise(tester);

    expect(find.text('1 / 10'), findsOneWidget);
    expect(find.text('Write the time in hangul'), findsOneWidget);
    expect(find.byKey(const ValueKey('sigan-progress-9')), findsOneWidget);
    expect(find.byKey(const ValueKey('sigan-field-시')), findsOneWidget);
    expect(find.byKey(const ValueKey('sigan-field-분')), findsOneWidget);
    expect(find.byKey(const ValueKey('sigan-field-초')), findsOneWidget);

    await tester.tap(find.byTooltip('Information'));
    await tester.pumpAndSettle();
    expect(find.byType(NCoachTipSheet), findsOneWidget);
    expect(find.text('한 시'), findsOneWidget);
  });

  testWidgets('a correct time shows the reward sheet', (tester) async {
    await pumpSiganExercise(tester);
    final state = activeState(tester);

    await enterAnswers(tester, state);

    expect(find.byType(NExerciseRewardSheet), findsOneWidget);
    expect(find.text('You wrote the time correctly!'), findsOneWidget);
    for (final answer in [
      state.correctHours.first,
      state.correctMins.first,
      state.correctSecs.first,
    ]) {
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('reward-answers')),
          matching: find.text(answer),
        ),
        findsWidgets,
      );
    }
    expect(state.attempt.completionHandled, isTrue);
  });

  testWidgets('saves the hour, minute and second apart', (tester) async {
    final sync = RecordingSync.install();
    SharedPreferences.setMockInitialValues({});
    await pumpSiganExercise(tester);
    final state = activeState(tester);

    // The hint goes to the hour.
    await tester.tap(find.text('Hint'));
    await tester.pump();
    await enterAnswers(tester, state);

    final preferences = await SharedPreferences.getInstance();
    expect(timeResults.read(preferences), {
      'hour:${int.parse(state.hour)}': [false],
      'minute:${int.parse(state.min)}': [true],
      'second:${int.parse(state.sec)}': [true],
    });
    expect([
      for (final event in sync.events) event.abilities
    ], [
      {'time_hour': StudyResult.hinted},
      {'time_minute': StudyResult.perfect},
      {'time_second': StudyResult.perfect},
    ]);
  });

  testWidgets('accepts the units without a space', (tester) async {
    await pumpSiganExercise(tester);

    await enterAnswers(tester, activeState(tester), spaced: false);

    expect(find.byType(NExerciseRewardSheet), findsOneWidget);
  });

  testWidgets('Hint fills the first unfinished field', (tester) async {
    await pumpSiganExercise(tester);
    final state = activeState(tester);

    await tester.tap(find.text('Hint'));
    await tester.pump();

    expect(state.userHour, state.correctHours.first.characters.first);
    expect(state.attempt.usedHint, isTrue);
    expect(state.userMin, isEmpty);
  });
}
