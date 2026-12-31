import 'package:nrs_flutter_lib/study/study_progress.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_themes.dart';
import 'package:handrills/state/exercise_nav_notifier.dart';
import 'package:handrills/state/susja/age/age_exercise_state.dart';
import 'package:handrills/state/susja/number_results.dart';
import 'package:handrills/widgets/shared/hd_universal_text_input_wrapper.dart';
import 'package:handrills/widgets/susja_exercise/age/age_exercise.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_coach_tip_sheet.dart';
import 'package:nrs_flutter_lib/widgets/n_exercise_reward_sheet.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/recording_sync.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpAgeExercise(WidgetTester tester) async {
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
        home: const AgeExercise(),
      ),
    );
    await tester.pump();
  }

  AgeExerciseState activeState(WidgetTester tester) =>
      Provider.of<ExerciseNavNotifier>(
        tester.element(find.byType(TextField)),
        listen: false,
      ).getActive();

  Future<void> settleSheet(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('opens the ten-question age exercise with its coach tip',
      (tester) async {
    await pumpAgeExercise(tester);

    expect(find.text('1 / 10'), findsOneWidget);
    expect(find.byKey(const ValueKey('age-balloons-hero')), findsOneWidget);
    expect(find.byKey(const ValueKey('age-progress-9')), findsOneWidget);
    expect(find.byKey(const ValueKey('age-progress-10')), findsNothing);
    expect(find.byType(HdUniversalTextInputWrapper), findsOneWidget);

    await tester.tap(find.byTooltip('Information'));
    await settleSheet(tester);
    expect(find.byType(NCoachTipSheet), findsOneWidget);
    expect(find.text('한 살'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await settleSheet(tester);
    expect(find.byType(NCoachTipSheet), findsNothing);
  });

  testWidgets('a correct answer shows the reward sheet', (tester) async {
    await pumpAgeExercise(tester);

    await tester.enterText(
      find.byType(TextField),
      activeState(tester).correctAnswers.first,
    );
    await settleSheet(tester);

    expect(find.byType(NExerciseRewardSheet), findsOneWidget);
    expect(
      find.text('You got the age right. Keep practicing!'),
      findsOneWidget,
    );
    // The answer stays readable on the sheet.
    final state = activeState(tester);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('reward-answers')),
        matching: find.text(state.correctAnswers.first),
      ),
      findsOneWidget,
    );
  });

  testWidgets('saves one result per question, completed or left with Next',
      (tester) async {
    final sync = RecordingSync.install();
    await pumpAgeExercise(tester);
    final state = activeState(tester);
    await tester.enterText(find.byType(TextField), state.correctAnswers.first);
    await settleSheet(tester);

    final preferences = await SharedPreferences.getInstance();
    expect(ageResults.read(preferences), {
      '${state.age}': [true],
    });

    await tester.tap(find.text('Next').last);
    await settleSheet(tester);
    await tester.pump(const Duration(seconds: 1));
    final skipped = activeState(tester);
    await tester.tap(find.byTooltip('Next'));
    await settleSheet(tester);

    final results = ageResults.read(preferences);
    expect(results['${skipped.age}']?.last, isFalse);
    expect(results.values.expand((r) => r), hasLength(2));
    expect([
      for (final event in sync.events) event.abilities
    ], [
      {'age_reading': StudyResult.perfect},
      {'age_reading': StudyResult.corrected},
    ]);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('accepts the age without a space before 살', (tester) async {
    await pumpAgeExercise(tester);
    final state = activeState(tester);
    expect(state.correctAnswers.first, contains(' 살'));

    await tester.enterText(
      find.byType(TextField),
      state.correctAnswers.first.replaceAll(' ', ''),
    );
    await settleSheet(tester);

    expect(find.byType(NExerciseRewardSheet), findsOneWidget);
  });

  testWidgets('finishing with hints shows the hint message', (tester) async {
    await pumpAgeExercise(tester);
    final answer = activeState(tester).correctAnswers.first;

    for (var i = 0; i < answer.runes.length; i++) {
      await tester.tap(find.text('Hint'));
      await tester.pump();
    }
    await settleSheet(tester);

    expect(activeState(tester).attempt.usedHint, isTrue);
    expect(find.text('You completed the age with a hint.'), findsOneWidget);
  });

  testWidgets('Next moves on and counts the skipped question as corrected',
      (tester) async {
    await pumpAgeExercise(tester);
    final first = activeState(tester);

    await tester.tap(find.byTooltip('Next'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('2 / 10'), findsOneWidget);
    expect(first.attempt.countsTowardMastery, isFalse);
  });
}
