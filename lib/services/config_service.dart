import 'dart:async';
import 'dart:convert';

import 'package:handrills/constants.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:http/http.dart' as http;
import 'package:nrs_flutter_lib/study/study_mix.dart';

/// Feature switches from the API.
class Config {
  const Config({this.enableAuth = false, this.studyMix});

  factory Config.fromJson(Map<String, dynamic> json) {
    final enableAuth = json['enableAuth'];
    if (enableAuth is! bool) {
      throw const FormatException('"enableAuth" must be a boolean');
    }
    return Config(
      enableAuth: enableAuth,
      studyMix: _studyMixFrom(json['studyMix']),
    );
  }

  final bool enableAuth;

  /// This app's study tuning, or null to keep the local tuning file's.
  final StudyMix? studyMix;
}

/// Bad tuning is dropped on its own, so it never costs the rest of the
/// config, such as enableAuth.
StudyMix? _studyMixFrom(Object? json) {
  if (json == null) return null;
  final mix = StudyMix.tryParse(json);
  if (mix == null) debugPrint('Ignoring invalid studyMix from config: $json');
  return mix;
}

class ConfigServiceException implements Exception {
  const ConfigServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ConfigService {
  ConfigService({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? LANG_COACH_API_HOST;

  final http.Client _client;
  final String _baseUrl;

  void dispose() => _client.close();

  // TODO: Send the user's access token once handrills has login, so the API
  // can return that user's config (see nalelu's ConfigService).
  Future<Config> getConfig() async {
    final baseUri = Uri.parse(_baseUrl.endsWith('/') ? _baseUrl : '$_baseUrl/');
    // The app's name gets its study tuning; without it the API sends the
    // config released apps know.
    final uri = baseUri
        .resolve('api/config')
        .replace(queryParameters: {'app': CONFIG_APP_ID});

    final http.Response response;
    try {
      response = await _client.get(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw ConfigServiceException('GET $uri timed out');
    } on Exception catch (error) {
      throw ConfigServiceException('GET $uri failed: $error');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ConfigServiceException(
        'GET $uri failed with status ${response.statusCode}',
      );
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (error) {
      throw ConfigServiceException('GET $uri returned invalid JSON: $error');
    }

    if (decoded is! Map<String, dynamic>) {
      throw ConfigServiceException('GET $uri expected a JSON object');
    }

    return Config.fromJson(decoded);
  }
}
