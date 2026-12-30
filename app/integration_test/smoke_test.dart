import 'dart:convert';
import 'package:board_app/app/app_services.dart';
import 'package:board_app/app/boards_app.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

Future<void> _settle(WidgetTester tester, [int frames = 10]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  await _settle(tester);
  // ignore: avoid_print
  print('SHOT $name');
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
  await _settle(tester, 2);
}

void _file(String name, Uint8List? bytes) {
  // ignore: avoid_print
  print('FILE $name ${bytes == null ? '-' : base64Encode(bytes)}');
}

Future<void> _chord(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
  await _settle(tester);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the M1 path on the real platform', (tester) async {
    BoardFonts.registerLicenses();
    await tester.runAsync(BoardFonts.load);
    final services = (await tester.runAsync(AppServices.platform))!;
    final shell = ShellController(services);
    await tester.pumpWidget(BoardsApp(services: services, shell: shell));
    await _shot(tester, 'home');

    await tester.tap(find.byKey(const ValueKey('home:new:diagram')));
    await _shot(tester, 'diagram_empty');

    final session = shell.active!;
    final c = session.controller;
    final a = c.insertShape('flow.process', center: const Vec2(-180, 0));
    final b = c.insertShape('flow.decision', center: const Vec2(140, 0));
    final d = c.insertShape('flow.database', center: const Vec2(140, 200));
    c.insertConnector(BoundEndpoint(a), BoundEndpoint(b));
    c.insertConnector(BoundEndpoint(b), BoundEndpoint(d));
    await _settle(tester);

    c.beginTextEdit(a, selectAll: true);
    await _settle(tester);
    final field = find.descendant(
      of: find.byType(BoardView),
      matching: find.byType(EditableText),
    );
    expect(field, findsOneWidget);
    await tester.enterText(field, 'Receive order');
    await _settle(tester);
    c.commitTextEdit();
    c.select([b]);
    await _shot(tester, 'diagram_shapes');

    final previous = (await tester.runAsync(
      () => Clipboard.getData(Clipboard.kTextPlain),
    ))?.text;
    await tester.runAsync(
      () => Clipboard.setData(
        const ClipboardData(
          text: 'Pasted from another app:\nit becomes a text box',
        ),
      ),
    );
    c.clearSelection();
    await _chord(tester, LogicalKeyboardKey.keyV);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await _settle(tester);
    expect(
      c.document.allNodes.whereType<ShapeNode>().any(
        (n) => n.text.plainText.contains('Pasted from another app'),
      ),
      isTrue,
      reason: 'the pasted text is on the page',
    );
    await _shot(tester, 'diagram_pasted');
    await tester.runAsync(
      () => Clipboard.setData(ClipboardData(text: previous ?? '')),
    );

    final renderer = services.env.renderer;
    _file(
      'page.png',
      await tester.runAsync<Uint8List?>(
        () => renderer.pagePng(c, session.images),
      ),
    );
    _file(
      'page.svg',
      await tester.runAsync(() => renderer.pageSvg(c, session.usedAssets())),
    );
    _file(
      'document.pdf',
      await tester.runAsync(
        () => renderer.documentPdf(c, session.usedAssets()),
      ),
    );

    await tester.tap(find.byKey(ValueKey('tab:close:${session.source.key}')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 1)),
    );
    await _shot(tester, 'home_recent');

    final entry = services.library.documents.first;
    final tile = find.byKey(ValueKey('entry:${entry.id}'));
    await tester.ensureVisible(tile);
    await _settle(tester);
    await tester.tap(tile);
    await _shot(tester, 'reopened');
    expect(
      shell.active!.controller.document.allNodes.whereType<ConnectorNode>(),
      hasLength(2),
    );
    expect(tester.takeException(), isNull);
  });
}
