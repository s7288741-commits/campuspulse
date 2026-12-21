import 'package:campuspulse_frontend/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppConfig.apiUrlFromConfig', () {
    test('reads the API address the server publishes', () {
      expect(
        AppConfig.apiUrlFromConfig(
          '{"apiUrl":"https://campuspulse.api.serverpod.space:443"}',
        ),
        'https://campuspulse.api.serverpod.space/',
      );
      expect(
        AppConfig.apiUrlFromConfig('{"apiUrl":"http://localhost:8080"}'),
        'http://localhost:8080/',
      );
    });

    test('keeps an address that already ends in a slash', () {
      expect(
        AppConfig.apiUrlFromConfig('{"apiUrl":"https://api.example.org/"}'),
        'https://api.example.org/',
      );
    });

    test('rejects anything that is not an http(s) URL with a host', () {
      for (final raw in [
        '',
        'not json',
        '[]',
        '{}',
        '{"apiUrl":null}',
        '{"apiUrl":42}',
        '{"apiUrl":""}',
        '{"apiUrl":"javascript:alert(1)"}',
        '{"apiUrl":"ftp://example.org/"}',
        '{"apiUrl":"/relative/path"}',
        '{"apiUrl":"https://"}',
      ]) {
        expect(AppConfig.apiUrlFromConfig(raw), isNull, reason: raw);
      }
    });
  });

  test('withSlash adds exactly one trailing slash', () {
    expect(AppConfig.withSlash('http://a:8080'), 'http://a:8080/');
    expect(AppConfig.withSlash('http://a:8080/'), 'http://a:8080/');
    expect(AppConfig.withSlash(''), '');
  });

  test('a build without CAMPUSPULSE_SERVER stays on sample data', () async {
    // The test run sets no define, so this is the demo build.
    expect(AppConfig.isLive, isFalse);
    expect(AppConfig.followsHost, isFalse);
    await AppConfig.resolveServerUrl();
    expect(AppConfig.serverUrl, '');
  });
}
