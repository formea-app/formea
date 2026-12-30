import 'package:board_app/app/app_services.dart';
import 'package:board_app/platform/file_dialogs.dart';
import 'package:board_app/recognition/page_text_sheet.dart';
import 'package:board_app/recognition/text_recognizer.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/session/renderer.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('typed lines are read back, every word in order', (tester) async {
    BoardFonts.registerLicenses();
    await tester.runAsync(BoardFonts.load);
    await initializeDateFormatting();
    final reader = platformTextRecognizer();
    expect(reader.isAvailable, isTrue, reason: 'no reader on this platform');
    final services = await AppServices.memory(
      clock: const SystemClock(),
      renderer: FlutterDocumentRenderer(),
      dialogs: FileSelectorDialogs(null),
      recognizer: reader,
    );
    final shell = ShellController(services);
    addTearDown(shell.dispose);
    final s = shell.quickPage();
    final c = s.controller;
    final paper = (c.document.node(c.pageId)! as PageNode).paperRect!;

    const written = [
      'Chemistry class, 12 December',
      'The equation of state: PV = nRT',
      'Homework for Thursday: chapter 4',
    ];
    for (final (i, line) in written.indexed) {
      c
        ..createTextAt(Vec2(paper.left + 60, paper.top + 120 + i * 90))
        ..updateTextEdit(RichText.plain(line))
        ..commitTextEdit();
    }

    final png = await tester.runAsync(
      () => services.env.renderer.contentPng(c, s.images),
    );
    expect(png, isNotNull);

    final text = await tester.runAsync(
      () => readPageText(
        s,
        services.env.renderer,
        reader,
        languages: const ['es', 'en'],
      ),
    );
    // ignore: avoid_print
    print('TEXT ${text?.replaceAll('\n', ' | ')}');
    expect(text, isNotNull, reason: 'the reader failed');
    String plain(String v) => v
        .toLowerCase()
        .replaceAll(RegExp('[áà]'), 'a')
        .replaceAll(RegExp('[éè]'), 'e')
        .replaceAll(RegExp('[íì]'), 'i')
        .replaceAll(RegExp('[óò]'), 'o')
        .replaceAll(RegExp('[úù]'), 'u')
        .replaceAll(RegExp('[^a-z0-9 ]'), ' ');
    final got = plain(text!).split(' ').where((w) => w.length > 3).toList();
    final want = [
      for (final line in written)
        ...plain(line).split(' ').where((w) => w.length > 3),
    ];
    var at = 0;
    var found = 0;
    for (final word in want) {
      final next = got.indexOf(word, at);
      if (next < 0) continue;
      found++;
      at = next + 1;
    }
    expect(
      found / want.length,
      greaterThanOrEqualTo(0.9),
      reason: 'wrote "${written.join(' / ')}", read "$text"',
    );
  });
}
