import 'package:board_app/cloud/cloud_config.dart';
import 'package:flutter_test/flutter_test.dart';

final _fallback = CloudConfig(
  backend: Uri.parse('https://fallback-api.example.com'),
  publishableKey: 'fallback',
  site: Uri.parse('https://fallback.example.com'),
);

void main() {
  test('a release build without defines has no cloud', () {
    expect(CloudConfig.resolve(), isNull);
  });

  test('the three defines win over the fallback', () {
    final c = CloudConfig.resolve(
      backend: 'https://api.example.com',
      key: 'k',
      site: 'https://example.com',
      fallback: _fallback,
    );
    expect(c!.backend, Uri.parse('https://api.example.com'));
    expect(c.publishableKey, 'k');
    expect(c.site, Uri.parse('https://example.com'));
  });

  test('half a configuration, or plain http, is no cloud', () {
    expect(
      CloudConfig.resolve(
        backend: 'https://api.example.com',
        fallback: _fallback,
      ),
      isNull,
    );
    expect(
      CloudConfig.resolve(
        backend: 'http://api.example.com',
        key: 'k',
        site: 'https://example.com',
      ),
      isNull,
    );
  });

  test('FORMEA_CLOUD=off turns even a debug build off', () {
    expect(CloudConfig.resolve(switchedOff: true, fallback: _fallback), isNull);
  });

  test('without defines the environment gives no cloud', () {
    expect(CloudConfig.fromEnvironment(), isNull);
  });
}
