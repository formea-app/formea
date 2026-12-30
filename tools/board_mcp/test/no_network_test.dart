import 'dart:io';

import 'package:test/test.dart';

void main() {
  final sources = [
    ...Directory('lib').listSync(recursive: true),
    ...Directory('bin').listSync(recursive: true),
  ].whereType<File>().where((f) => f.path.endsWith('.dart')).toList();

  test('there are sources to read', () {
    expect(sources.length, greaterThan(10));
  });

  test('no source uses a network API', () {
    const forbidden = [
      'Socket',
      'HttpClient',
      'HttpServer',
      'InternetAddress',
      'NetworkInterface',
      'RawDatagramSocket',
      'WebSocket',
      "'dart:html'",
      "'dart:js",
      'package:http',
      'package:web_socket',
      'Process.',
    ];
    for (final file in sources) {
      final code = file
          .readAsLinesSync()
          .where((l) => !l.trimLeft().startsWith('//'))
          .join('\n');
      for (final word in forbidden) {
        expect(code.contains(word), isFalse, reason: '${file.path}: $word');
      }
    }
  });

  test('no dependency is a network package', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final name in ['http', 'dio', 'web_socket', 'grpc', 'shelf']) {
      expect(
        RegExp('^\\s+$name[a-z_]*:', multiLine: true).hasMatch(pubspec),
        isFalse,
        reason: name,
      );
    }
  });
}
