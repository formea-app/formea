import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final manifest = File(
    'android/app/src/main/AndroidManifest.xml',
  ).readAsStringSync();

  test('Android answers for what the clipboard carries, to this app only', () {
    final provider = RegExp(r'<provider[^>]*>')
        .allMatches(manifest)
        .map((m) => m[0]!)
        .singleWhere((p) => p.contains('super_native_extensions.DataProvider'));
    expect(
      provider,
      contains(
        r'android:authorities="${applicationId}.SuperClipboardDataProvider"',
      ),
    );
    expect(provider, contains('android:exported="false"'));
    expect(provider, contains('android:grantUriPermissions="true"'));
  });
}
