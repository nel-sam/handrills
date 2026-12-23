import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/services/config_service.dart';
import 'package:handrills/state/config/config_notifier.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  ConfigNotifier notifierFor(MockClient client) {
    final notifier = ConfigNotifier(
      configService: ConfigService(client: client, baseUrl: 'https://api.test'),
    );
    addTearDown(notifier.dispose);
    return notifier;
  }

  test('starts unloaded with auth off', () {
    final notifier =
        notifierFor(MockClient((_) async => http.Response('', 500)));
    expect(notifier.state.isLoaded, isFalse);
    expect(notifier.state.config.enableAuth, isFalse);
  });

  test('returns typed config values from the endpoint', () async {
    final notifier = notifierFor(MockClient((request) async {
      expect(request.method, 'GET');
      expect(
          request.url.toString(), 'https://api.test/api/config?app=handrills');
      expect(request.headers.containsKey('Authorization'), isFalse);
      return http.Response(
        jsonEncode({'enableAuth': true, 'anotherSetting': 'value'}),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }));

    await notifier.load();

    expect(notifier.state.isLoaded, isTrue);
    expect(notifier.state.config.enableAuth, isTrue);
    expect(notifier.state.loadError, isNull);
  });

  test('a failed reload keeps auth as it was', () async {
    final responses = [
      http.Response(jsonEncode({'enableAuth': true}), 200),
      http.Response('', 503),
    ];
    final notifier =
        notifierFor(MockClient((_) async => responses.removeAt(0)));

    await notifier.load();
    await notifier.load();

    expect(notifier.state.config.enableAuth, isTrue);
    expect(notifier.state.loadError, isNotNull);
  });

  test('falls back when enableAuth has an invalid value', () async {
    final notifier = notifierFor(MockClient(
      (_) async => http.Response(jsonEncode({'enableAuth': 'true'}), 200),
    ));

    await notifier.load();

    expect(notifier.state.isLoaded, isTrue);
    expect(notifier.state.config.enableAuth, isFalse);
    expect(notifier.state.loadError, isNotNull);
  });

  test('falls back to disabled auth when the endpoint fails', () async {
    final notifier =
        notifierFor(MockClient((_) async => http.Response('', 503)));

    await notifier.load();

    expect(notifier.state.isLoaded, isTrue);
    expect(notifier.state.config.enableAuth, isFalse);
    expect(notifier.state.loadError, isNotNull);
  });

  test('falls back when the server cannot be reached', () async {
    final notifier = notifierFor(
      MockClient((_) async => throw http.ClientException('offline')),
    );

    await notifier.load();

    expect(notifier.state.isLoaded, isTrue);
    expect(notifier.state.loadError, contains('offline'));
  });
}
