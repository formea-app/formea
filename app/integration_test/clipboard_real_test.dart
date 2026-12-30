import 'dart:convert';
import 'dart:typed_data';

import 'package:board_app/platform/native_bridges.dart';
import 'package:board_app/platform/system_clipboard.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final payload = ClipboardPayload(
    nodes: [
      {'id': 'e1', 'kind': 'shape', 'text': 'Señal → naïve'},
    ],
  );

  testWidgets('a copied figure comes back as the figure', (tester) async {
    await tester.runAsync(() async {
      final clipboard = NativeClipboard.create();
      expect(clipboard, isA<NativeClipboard>());
      await clipboard.write(
        ClipboardWrite(
          payload: payload,
          plainText: 'Señal → naïve',
          png: () async => _png,
        ),
      );
      final items = (await clipboard.read()).items;
      // ignore: avoid_print
      print('CLIPBOARD ${items.map((i) => i.forms.keys.toList()).toList()}');
      expect(items, hasLength(1));
      final own = items.single.form(OutsideContent.ownType);
      expect(own, isNotNull, reason: 'our own nodes were lost');
      expect(utf8.decode(own!), payload.toJsonString());
      expect(items.single.form('image/png'), isNotNull);
    });
  });
}
