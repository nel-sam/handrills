import 'dart:convert';

import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_themes.dart';
import 'package:handrills/lang_data/dongsa.dart';
import 'package:handrills/lang_data/dongsa_forms.dart';
import 'package:handrills/widgets/dongsa_exercise/dongsa_answer_cell.dart';
import 'package:handrills/widgets/dongsa_exercise/dongsa_exercise.dart';
import 'package:handrills/widgets/dongsa_exercise/verb_chart.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_exercise_reward_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
          verbShuffle: false,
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
    await pumpExercise(tester);

    await tester.tap(find.text('Hint'));
    await tester.pump();
    await answerAllForms(tester);

    expect(find.byType(NExerciseRewardSheet), findsOneWidget);
    expect(
      find.text('You used a hint, so your mastery score is unchanged.'),
      findsOneWidget,
    );
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('dongsaCompletionCounts'), isNull);
  });

  testWidgets('the verb chart lists positive and negative forms',
      (tester) async {
    await pumpExercise(tester);

    await tester.tap(find.text('Verb chart'));
    await tester.pumpAndSettle();

    expect(find.byType(VerbChart), findsOneWidget);
    expect(find.text('안 먹어'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('먹지 말자'), 100);
    expect(find.text('먹지 말자'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
