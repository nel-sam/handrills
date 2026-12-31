import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_themes.dart';
import 'package:handrills/lang_data/quoting/quote_tense.dart';
import 'package:handrills/lang_data/quoting/quote_type.dart';
import 'package:handrills/lang_data/quoting/quoting_forms.dart';
import 'package:handrills/lang_data/quoting/quoting_scene.dart';
import 'package:handrills/lang_data/quoting/quoting_scenes.dart';
import 'package:handrills/state/guidance_flags.dart';
import 'package:handrills/state/quoting/quoting_scene_picker.dart';
import 'package:handrills/state/quoting/quoting_study_store.dart';
import 'package:handrills/widgets/menus/quoting/quoting_menu.dart';
import 'package:handrills/widgets/quoting_exercise/quoting_exercise.dart';
import 'package:handrills/widgets/quoting_guide/quoting_guide.dart';
import 'package:handrills/widgets/shared/hd_chart_button.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/study/study_progress.dart';
import 'package:nrs_flutter_lib/widgets/n_exercise_reward_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  QuotingScene sceneById(String id) =>
      quotingScenes.firstWhere((scene) => scene.id == id);

  Future<void> pumpHome(
    WidgetTester tester,
    Widget home, {
    ThemeData? theme,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? handrillsLightTheme,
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

  /// An exercise whose every question is [scene].
  Future<QuotingStudyStore> pumpExercise(
    WidgetTester tester,
    QuotingScene scene, {
    ThemeData? theme,
  }) async {
    final store = await QuotingStudyStore.load();
    await pumpHome(
      tester,
      QuotingExercise(
        store: store,
        picker: QuotingScenePicker(
          scenes: [scene],
          percentCorrect: store.percentCorrect,
        ),
      ),
      theme: theme,
    );
    return store;
  }

  group('exercise', () {
    testWidgets('shows the tags, quote, scene art and frame', (tester) async {
      await pumpExercise(tester, sceneById('quote_scene_13'));

      expect(find.text('1 / 10'), findsOneWidget);
      expect(find.text('QUESTION'), findsOneWidget);
      expect(find.text('PAST'), findsOneWidget);
      expect(find.text('지은'), findsOneWidget);
      expect(find.text('“어제 뭐 먹었어?”'), findsOneWidget);
      expect(find.byKey(const ValueKey('quoting-speaker')), findsOneWidget);
      expect(find.byKey(const ValueKey('quoting-listener')), findsOneWidget);
      // Background, speaker and listener.
      expect(find.byType(SvgPicture), findsNWidgets(3));
      final frame = tester.widget<RichText>(
        find.descendant(
          of: find.byKey(const ValueKey('quoting-frame')),
          matching: find.byType(RichText),
        ),
      );
      expect(frame.text.toPlainText(), '지은이 어제 뭐 ______ 물어봤어요.');
      // Translations stay hidden until EN is on.
      expect(find.text('What did you eat yesterday?'), findsNothing);
    });

    testWidgets('commands show no time tag', (tester) async {
      await pumpExercise(tester, sceneById('quote_scene_25'));

      expect(find.text('COMMAND'), findsOneWidget);
      expect(find.byKey(const ValueKey('quoting-tense-tag')), findsNothing);
    });

    testWidgets('EN shows both translations and is remembered', (tester) async {
      final store = await pumpExercise(tester, sceneById('quote_scene_13'));

      await tester
          .tap(find.byKey(const ValueKey('quoting-translation-toggle')));
      await tester.pumpAndSettle();

      expect(find.text('What did you eat yesterday?'), findsOneWidget);
      expect(find.text('Jieun asked what I ate yesterday.'), findsOneWidget);
      expect(store.showTranslations, isTrue);
      expect((await QuotingStudyStore.load()).showTranslations, isTrue);
    });

    testWidgets('a correct answer fills the blank, rewards and records it',
        (tester) async {
      final scene = sceneById('quote_scene_13');
      final store = await pumpExercise(tester, scene);

      await tester.enterText(find.byType(TextField), '먹었냐고');
      await tester.pumpAndSettle();

      expect(find.byType(NExerciseRewardSheet), findsOneWidget);
      expect(find.text('You got it right. Keep quoting!'), findsOneWidget);
      expect(store.answerCount(scene.combo), 1);
      final frame = tester.widget<RichText>(
        find.descendant(
          of: find.byKey(const ValueKey('quoting-frame')),
          matching: find.byType(RichText),
        ),
      );
      expect(frame.text.toPlainText(), '지은이 어제 뭐 먹었냐고 물어봤어요.');
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('reward-answers')),
          matching: find.text('지은이 어제 뭐 먹었냐고 물어봤어요.'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the answer is accepted without its space', (tester) async {
      final scene = sceneById('quote_scene_21');
      expect(scene.answer, contains(' '));
      await pumpExercise(tester, scene);

      await tester.enterText(
        find.byType(TextField),
        scene.answer.replaceAll(' ', ''),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NExerciseRewardSheet), findsOneWidget);
    });

    testWidgets('Next on an unanswered question records it as wrong',
        (tester) async {
      final scene = sceneById('quote_scene_29');
      final store = await pumpExercise(tester, scene);

      await tester.tap(find.byTooltip('Next'));
      await tester.pumpAndSettle();

      expect(find.text('2 / 10'), findsOneWidget);
      expect(store.answerCount(scene.combo), 1);
    });

    testWidgets('the button row opens the guide and keeps the answer',
        (tester) async {
      final scene = sceneById('quote_scene_13');
      final store = await pumpExercise(tester, scene);
      await tester.enterText(find.byType(TextField), '먹');
      await tester.pumpAndSettle();

      await tester.tap(find.byType(HdChartButton));
      await tester.pumpAndSettle();
      expect(find.byType(QuotingGuide), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.byType(QuotingGuide), findsNothing);
      expect(find.text('1 / 10'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        '먹',
      );
      expect(store.answerCount(scene.combo), 0);
    });

    testWidgets('lays out in dark mode without overflow', (tester) async {
      await pumpExercise(
        tester,
        sceneById('quote_scene_31'),
        theme: handrillsDarkTheme,
      );
      await tester
          .tap(find.byKey(const ValueKey('quoting-translation-toggle')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('guide tip', () {
    final guideTip = find.text('Tap here to learn about quoting');
    final answerTip = find.text('Tap here and type your answer');

    setUp(GuidanceFlags.load);
    tearDown(GuidanceFlags.reset);

    testWidgets('opens the guide, then never shows again', (tester) async {
      await pumpExercise(tester, sceneById('quote_scene_13'));
      expect(guideTip, findsOneWidget);
      expect(answerTip, findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(guideTip);
      await tester.pumpAndSettle();
      expect(find.byType(QuotingGuide), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(guideTip, findsNothing);
      expect(answerTip, findsOneWidget);

      // A new session.
      await tester.pumpWidget(const SizedBox());
      await pumpExercise(tester, sceneById('quote_scene_13'));
      expect(guideTip, findsNothing);
    });

    testWidgets('the guide button also stops the tip', (tester) async {
      await pumpExercise(tester, sceneById('quote_scene_13'));
      final tip = tester.getRect(guideTip);
      final button = tester.getRect(find.byType(HdChartButton));
      expect(tip.bottom, lessThanOrEqualTo(button.top));

      await tester.tap(find.byType(HdChartButton));
      await tester.pumpAndSettle();
      expect(find.byType(QuotingGuide), findsOneWidget);
      expect(GuidanceFlags.quotingGuideOpened, isTrue);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(guideTip, findsNothing);
    });

    testWidgets('goes away on answering, and is back next session',
        (tester) async {
      await pumpExercise(tester, sceneById('quote_scene_13'));
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(guideTip, findsNothing);

      await tester.pumpWidget(const SizedBox());
      await pumpExercise(tester, sceneById('quote_scene_13'));
      expect(guideTip, findsOneWidget);
    });

    testWidgets('goes away on Next and stays away on Previous', (tester) async {
      await pumpExercise(tester, sceneById('quote_scene_13'));
      await tester.ensureVisible(find.byTooltip('Next'));
      await tester.tap(find.byTooltip('Next'));
      await tester.pumpAndSettle();
      expect(guideTip, findsNothing);

      await tester.ensureVisible(find.byIcon(Icons.skip_previous));
      await tester.tap(find.byIcon(Icons.skip_previous));
      await tester.pumpAndSettle();
      expect(find.text('1 / 10'), findsOneWidget);
      expect(guideTip, findsNothing);
    });
  });

  group('menu', () {
    testWidgets('lists every ending as new, and Start opens a session',
        (tester) async {
      final store = await QuotingStudyStore.load();
      await pumpHome(tester, QuotingMenu(store: store));

      for (final combo in quoteCombos) {
        await tester.scrollUntilVisible(
          find.byKey(ValueKey('quoting-combo-${quoteComboKey(combo)}')),
          100,
        );
        expect(find.text(quoteEndingPattern(combo)), findsOneWidget);
      }
      expect(find.text('Question · Past'), findsOneWidget);
      expect(find.text('New'), findsWidgets);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('quoting-start')),
        -100,
      );
      await tester.tap(find.byKey(const ValueKey('quoting-start')));
      await tester.pumpAndSettle();
      expect(find.byType(QuotingExercise), findsOneWidget);
    });

    testWidgets('shows % correct once a combination has enough answers',
        (tester) async {
      final store = await QuotingStudyStore.load();
      const combo = (type: QuoteType.command, tense: QuoteTense.present);
      for (var i = 0; i < 5; i++) {
        await store.recordResult(
            combo, i == 0 ? StudyResult.corrected : StudyResult.perfect);
      }
      await pumpHome(tester, QuotingMenu(store: store));

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('quoting-combo-command_present')),
        100,
      );
      expect(find.text('80% correct'), findsOneWidget);
    });
  });
}
