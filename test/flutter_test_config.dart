import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:handrills/constants.dart';
import 'package:nrs_flutter_lib/auth/n_api_client.dart';
import 'package:nrs_flutter_lib/auth/n_auth_service.dart';

/// Runs around every test file in this folder.
///
/// [LocalJsonLocalization] loads the translation files as assets, which the
/// fake clock of `testWidgets` doesn't reliably wait for. Widget tests use
/// [MapLocalization], filled here, instead.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  MapLocalization.delegate.translations = {
    for (final locale in const [Locale('en', 'US'), Locale('es', 'MX')])
      locale: jsonDecode(
        File('lib/i18n/$locale.json').readAsStringSync(),
      ) as Map<String, dynamic>,
  };

  // The app's sign-in and API address as in main(), with Clerk's endpoints
  // fixed so no test fetches the real discovery document.
  NAuthService.config = AUTH_CONFIG;
  NApiClient.defaultBaseUrl = LANG_COACH_API_HOST;
  NAuthService.debugConfiguration = const AuthorizationServiceConfiguration(
    authorizationEndpoint: 'https://login.test/authorize',
    tokenEndpoint: 'https://login.test/token',
  );

  // No one logged in: an empty secure storage, which a test may replace.
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
    (_) async => null,
  );

  await testMain();
}
