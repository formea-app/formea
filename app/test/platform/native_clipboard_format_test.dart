library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:board_app/platform/native_bridges.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:super_clipboard/super_clipboard.dart' as sc;

final class _Platform implements sc.PlatformDataProvider {
  _Platform(this.value);

  final Object? value;

  @override
  Future<Object?> getData(String format) async => value;

  @override
  List<String> getAllFormats() => const [];
}

void main() {
  const payload = '{"nodes":[{"text":"Señal → naïve"}]}';

  Future<String?> read(Object? value) {
    final codec = ownClipboardFormat.codec;
    return codec.decode(_Platform(value), codec.decodingFormats.first);
  }

  test('the payload is read from text (Mac)', () async {
    expect(await read(payload), payload);
  });

  test(
    'the payload is read from bytes (iPhone, Android, Windows, Linux)',
    () async {
      expect(await read(Uint8List.fromList(utf8.encode(payload))), payload);
      expect(await read(utf8.encode(payload)), payload);
    },
  );

  test('an empty clipboard gives nothing', () async {
    expect(await read(null), isNull);
  });
}
