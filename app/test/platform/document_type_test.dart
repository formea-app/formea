import 'dart:io';

import 'package:board_io/board_io.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final host in ['ios', 'macos']) {
    test('$host knows our files and gives them to the app', () {
      final plist = File('$host/Runner/Info.plist').readAsStringSync();
      final type = RegExp(
        r'<key>UTTypeIdentifier</key>\s*<string>([^<]+)</string>',
      ).firstMatch(plist)![1]!;
      expect(plist, contains('<string>${BoardCodec.fileExtension}</string>'));
      expect(
        plist,
        matches(
          RegExp(
            '<key>LSItemContentTypes</key>\\s*<array>\\s*'
            '<string>${RegExp.escape(type)}</string>',
          ),
        ),
      );
    });
  }

  final manifest = File(
    'android/app/src/main/AndroidManifest.xml',
  ).readAsStringSync();

  test('Android offers the app for them, by name and by lack of a type', () {
    final filters = RegExp(r'<intent-filter[\s\S]*?</intent-filter>')
        .allMatches(manifest)
        .map((m) => m[0]!)
        .where((f) => f.contains('android:scheme="content"'))
        .toList();
    expect(filters, hasLength(2));
    for (final f in filters) {
      expect(f, contains('android.intent.action.VIEW'));
      expect(f, isNot(contains('BROWSABLE')), reason: 'not from a web page');
    }
    expect(filters.first, contains(r'.*\\.formea'));
    expect(filters.last, contains('application/octet-stream'));
  });

  test('and asks for no permission to read them', () {
    final asked = RegExp(
      r'<uses-permission android:name="([^"]+)"',
    ).allMatches(manifest).map((m) => m[1]);
    expect(asked, [
      'android.permission.RECORD_AUDIO',
      'android.permission.INTERNET',
    ]);
  });
}
