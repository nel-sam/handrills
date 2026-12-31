import 'dart:convert';

import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_themes.dart';
import 'package:nrs_flutter_lib/coach/n_coach_service.dart';
import 'package:handrills/widgets/coach/coach.dart';
import 'package:nrs_flutter_lib/coach/n_coach_question_page.dart';
import 'package:handrills/widgets/shared/hd_page_header.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

/// Every question has the same choices, as the coach shuffles the questions.
final _questions = jsonEncode([
  for (final noun in ['커피', '물', '주스'])
    {
      'id': noun,
      'question': '${noun}___ 마셔요.',
      'tested-abilities': ['particle_eul_reul_object'],
      'correct-answer-index': 0,
      'choices': ['를', '가', '에'],
    },
]);

const _reul = 0;
const _ga = 1;
const _e = 2;
const _unknown = 3;

void main() {
  late List<Map<String, dynamic>> posted;

  Future<void> openQuestions(
    WidgetTester tester, {
    http.Response Function()? response,
    ThemeData? theme,
  }) async {
    posted = [];
    final service = NCoachService(
      app: 'handrills',
      baseUrl: 'http://x',
      client: MockClient((request) async {
        posted.add(jsonDecode(request.body) as Map<String, dynamic>);
        return response?.call() ??
            http.Response.bytes(
              utf8.encode(jsonEncode({'feedback': '조사를 더 연습하세요.'})),
              200,
            );
      }),
    );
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
        home: Coach(questionJsonStr: _questions, service: service),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("Let's find your level"), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
  }

  Future<void> pick(WidgetTester tester, int choice) async {
    await tester.tap(find.byType(ListTile).at(choice));
    await tester.pumpAndSettle();
  }

  Future<void> next(WidgetTester tester) async {
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
  }

  Future<void> previous(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Previous'));
    await tester.pumpAndSettle();
  }

  /// The sentence on screen.
  String sentence(WidgetTester tester) => tester
      .widget<RichText>(
        find.descendant(
          of: find.byKey(const ValueKey('coach-sentence')),
          matching: find.byType(RichText),
        ),
      )
      .text
      .toPlainText();

  testWidgets('changing the answer replaces all of the old one',
      (tester) async {
    await openQuestions(tester);
    expect(sentence(tester), endsWith('___ 마셔요.'));

    for (final (choice, text) in [
      (_e, '에'),
      (_reul, '를'),
      (_ga, '가'),
      (_unknown, '___'),
      (_reul, '를'),
    ]) {
      await pick(tester, choice);
      expect(sentence(tester), endsWith('$text 마셔요.'));
    }
    expect(find.text("I don't know"), findsOneWidget);
  });

  testWidgets('Next waits for an answer; answers survive going back',
      (tester) async {
    await openQuestions(tester);
    final next0 = find.widgetWithText(FilledButton, 'Next');
    expect(tester.widget<FilledButton>(next0).onPressed, isNull);

    await pick(tester, _e);
    await next(tester);
    expect(sentence(tester), endsWith('___ 마셔요.'));
    await pick(tester, _reul);
    await previous(tester);
    expect(sentence(tester), endsWith('에 마셔요.'));

    await previous(tester);
    expect(find.byType(NCoachQuestionPage), findsNothing);
    await next(tester);
    expect(sentence(tester), endsWith('에 마셔요.'));
  });

  testWidgets('uses the same header as the other screens', (tester) async {
    await openQuestions(tester);
    expect(find.byType(AppBar), findsNothing);
    expect(find.widgetWithText(HdPageHeader, 'Coach'), findsOneWidget);
  });

  testWidgets('the last answer sends the results and shows the feedback',
      (tester) async {
    await openQuestions(tester);
    for (final choice in [_reul, _ga, _unknown]) {
      await pick(tester, choice);
      await next(tester);
    }

    expect(posted, hasLength(1));
    expect(posted.single['TargetLanguage'], 'KR');
    expect(posted.single['NativeLanguage'], 'EN');
    final results = posted.single['Results'] as List<dynamic>;
    expect(
      [for (final r in results) (r as Map<String, dynamic>)['GivenAnswer']],
      ['를', '가', 'unknown'],
    );
    expect(
      [for (final r in results) (r as Map<String, dynamic>)['TestedAbilities']],
      List.filled(3, ['particle_eul_reul_object']),
    );
    expect(find.text('조사를 더 연습하세요.'), findsOneWidget);
    expect(find.text('Your coach says'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('OUT OF 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed request offers Retry, which sends again',
      (tester) async {
    var status = 500;
    await openQuestions(
      tester,
      response: () => http.Response.bytes(
        utf8.encode(jsonEncode({'feedback': '좋아요!'})),
        status,
      ),
    );
    for (var i = 0; i < 3; i++) {
      await pick(tester, _reul);
      await next(tester);
    }
    expect(find.text("We couldn't get your results"), findsOneWidget);

    status = 200;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(posted, hasLength(2));
    expect(find.text('좋아요!'), findsOneWidget);
  });

  testWidgets('rate limiting explains itself and hides Retry', (tester) async {
    await openQuestions(tester, response: () => http.Response('', 429));
    for (var i = 0; i < 3; i++) {
      await pick(tester, _reul);
      await next(tester);
    }
    expect(
      find.text("You've been busy! Please retry in a few minutes."),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('dark mode lays out', (tester) async {
    await openQuestions(tester, theme: handrillsDarkTheme);
    await pick(tester, _reul);
    expect(tester.takeException(), isNull);
  });
}
