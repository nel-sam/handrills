import 'dart:convert';

import 'package:handrills/constants.dart';
import 'package:handrills/services/coach_result.dart';
import 'package:http/http.dart' as http;

class LangCoachException implements Exception {
  LangCoachException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isRateLimited => statusCode == 429;

  @override
  String toString() => statusCode == null ? message : '$message ($statusCode)';
}

/// Talks to the language coach API.
class LangCoachService {
  LangCoachService({http.Client? client, String? baseUrl})
      : client = client ?? http.Client(),
        baseUrl = baseUrl ?? LANG_COACH_API_HOST;

  final http.Client client;
  final String baseUrl;

  void dispose() => client.close();

  /// Sends the user's answers and returns the coach's written feedback.
  /// [nativeLanguage] is the language the feedback should be written in,
  /// e.g. 'EN' or 'ES'. Results generation can take a while, so this uses a
  /// long timeout.
  Future<CoachFeedback> postResults(
    List<CoachAnswer> answers, {
    required String nativeLanguage,
    String targetLanguage = 'KR',
  }) async {
    final uri = Uri.parse(baseUrl).resolve('api/coach/analyze');
    final body = jsonEncode({
      'App': 'handrills',
      'TargetLanguage': targetLanguage,
      'NativeLanguage': nativeLanguage,
      'Results': [for (final answer in answers) answer.toJson()],
    });

    final decoded = await _send(
      () => client.post(uri, headers: _headers, body: body),
      timeout: const Duration(seconds: 60),
    );
    if (decoded is! Map<String, dynamic>) {
      throw LangCoachException('POST $uri: expected a JSON object');
    }
    return CoachFeedback.fromJson(decoded);
  }

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  /// Runs [request], enforces a timeout, checks for a 2xx status and decodes
  /// the UTF-8 JSON body, so connection errors and bad statuses all surface
  /// as a [LangCoachException].
  Future<dynamic> _send(
    Future<http.Response> Function() request, {
    required Duration timeout,
  }) async {
    final http.Response response;
    try {
      response = await request().timeout(timeout);
    } on Exception {
      throw LangCoachException('Could not reach the server');
    }

    if (response.statusCode == 429) {
      throw LangCoachException('Rate limited', statusCode: 429);
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw LangCoachException(
        'Request failed',
        statusCode: response.statusCode,
      );
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }
}
