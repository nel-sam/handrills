import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' show ListTile;
import 'package:handrills/lang_data/particles/particle_course.dart';
import 'package:handrills/main.dart';
import 'package:handrills/services/config_service.dart';
import 'package:handrills/state/quoting/quoting_study_store.dart';
import 'package:handrills/widgets/quoting_exercise/quoting_exercise.dart';
import 'package:handrills/widgets/quoting_guide/quoting_guide.dart';
import 'package:nrs_flutter_lib/coach/n_coach_service.dart';
import 'package:handrills/widgets/coach/coach.dart';
import 'package:nrs_flutter_lib/spotlight/n_spotlight_patterns_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/app.dart';
import 'support/local_config_service.dart';
import 'support/store_screenshots.dart';

const _feedback = '''
Great work on the numbers! Focus on these next:

1. The object particle 을/를
It marks what the action is done to. After a vowel it is 를, after a consonant 을.
한국어를 공부해요. 책을 읽어요.

2. The place particle 에서
Use it for where something happens.
학교에서 공부해요.''';

/// Feedback like the API's, without calling it.
final _coachApi = MockClient(
  (_) async => http.Response.bytes(
    utf8.encode(jsonEncode({'feedback': _feedback})),
    200,
  ),
);

Map<String, dynamic>? _question;

/// The same question every time, so the level check has seven of them.
Future<Coach> _coach() async {
  final bank =
      jsonDecode(await rootBundle.loadString(Coach.questionAsset)) as List;
  final question = _question = bank
      .cast<Map<String, dynamic>>()
      .firstWhere((question) => question['id'] == 'q004');
  return Coach(
    questionJsonStr: jsonEncode(List.filled(7, question)),
    service: NCoachService(app: 'handrills', client: _coachApi),
  );
}

/// The images for the App Store and Google Play. Run it with
/// store_screenshots.sh in the langapps folder. Every new feature gets a
/// screen here, with a new name.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.clear();
    await preferences.setBool('isFirstTime', false);
  });

  void screenshot(
    String name,
    Future<void> Function(WidgetTester tester) show,
  ) =>
      storeScreenshot(
        name,
        app: () => HandrillsApp(
            showAds: false,
            configService: LocalConfigService(const Config(enableAuth: false))),
        show: show,
      );

  int right() => _question?['correct-answer-index'] as int;

  screenshot('main_menu', (tester) async {});

  screenshot('coach_question', (tester) async {
    await openPage(tester, await _coach());
    await tapAndSettle(tester, find.text('Next'));
    await tapAndSettle(tester, find.byType(ListTile).at(right()));
  });

  screenshot('coach_feedback', (tester) async {
    await openPage(tester, await _coach());
    await tapAndSettle(tester, find.text('Next'));
    await finishCoach(tester, right: right(), next: 'Next');
    await pumpUntilFound(tester, find.text('Your coach says'));
    expect(find.text('OUT OF 7'), findsOneWidget);
  });

  screenshot('particles_path', (tester) async {
    await openPage(tester, NSpotlightPatternsPage(course: particleCourse));
    await pumpUntilFound(tester, find.text('Start'));
  });

  screenshot('particles_lesson', (tester) async {
    await openPage(tester, NSpotlightPatternsPage(course: particleCourse));
    await pumpUntilFound(tester, find.text('Start'));
    await tapAndSettle(tester, find.text('Start'));
  });

  screenshot('quoting', (tester) async {
    final store = await QuotingStudyStore.load();
    await openPage(tester, QuotingExercise(store: store));
  });

  screenshot('quoting_guide', (tester) async {
    await openPage(tester, const QuotingGuide());
  });
}
