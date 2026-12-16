import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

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

  await testMain();
}
