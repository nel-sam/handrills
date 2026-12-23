import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/services/coach_result.dart';
import 'package:handrills/services/lang_coach_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('postResults sends Korean results and parses the feedback', () async {
    late Map<String, dynamic> sentBody;
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.toString(), 'http://x/api/coach/analyze');
      expect(request.headers['content-type'], startsWith('application/json'));
      sentBody = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response.bytes(
        utf8.encode(jsonEncode({'feedback': '을/를을 연습하세요.'})),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final service = LangCoachService(client: client, baseUrl: 'http://x/');
    final feedback = await service.postResults(
      [
        const CoachAnswer(
          question: '한국어를 공부해요.',
          correctAnswer: '를',
          givenAnswer: '를',
        ),
      ],
      nativeLanguage: 'ES',
    );

    expect(feedback.feedback, '을/를을 연습하세요.');
    expect(sentBody, {
      'App': 'handrills',
      'TargetLanguage': 'KR',
      'NativeLanguage': 'ES',
      'Results': [
        {
          'Question': '한국어를 공부해요.',
          'CorrectAnswer': '를',
          'GivenAnswer': '를',
        },
      ],
    });
  });

  test('a base URL without a trailing slash works too', () async {
    late Uri url;
    final client = MockClient((request) async {
      url = request.url;
      return http.Response('{"feedback":""}', 200);
    });
    await LangCoachService(client: client, baseUrl: 'http://localhost:5030')
        .postResults(const [], nativeLanguage: 'EN');
    expect(url.toString(), 'http://localhost:5030/api/coach/analyze');
  });

  test('a non-2xx status throws with the status code', () async {
    final client = MockClient((_) async => http.Response('nope', 500));
    final service = LangCoachService(client: client, baseUrl: 'http://x');

    await expectLater(
      service.postResults(const [], nativeLanguage: 'ES'),
      throwsA(
        isA<LangCoachException>().having((e) => e.statusCode, 'status', 500),
      ),
    );
  });

  test('429 is reported as rate limited', () async {
    final client = MockClient((_) async => http.Response('', 429));
    final service = LangCoachService(client: client, baseUrl: 'http://x');

    await expectLater(
      service.postResults(const [], nativeLanguage: 'EN'),
      throwsA(
        isA<LangCoachException>().having((e) => e.isRateLimited, 'rate', true),
      ),
    );
  });

  test('a connection failure throws LangCoachException', () async {
    final client = MockClient((_) async => throw http.ClientException('x'));
    final service = LangCoachService(client: client, baseUrl: 'http://x');

    await expectLater(
      service.postResults(const [], nativeLanguage: 'EN'),
      throwsA(isA<LangCoachException>()),
    );
  });
}
