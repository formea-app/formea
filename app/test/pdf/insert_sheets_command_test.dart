import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:board_app/app/app_services.dart';
import 'package:board_app/l10n/generated/app_l10n.dart';
import 'package:board_app/pdf/backdrop_sources.dart';
import 'package:board_app/pdf/pdf_engine.dart';
import 'package:board_app/platform/file_dialogs.dart';
import 'package:board_app/session/document_session.dart';
import 'package:board_app/session/renderer.dart';
import 'package:board_app/session/session_env.dart';
import 'package:board_app/shell/command_ids.dart';
import 'package:board_app/shell/notices.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../support/fakes.dart';
import 'fake_pdf_engine.dart';
import 'import_command_test.dart' show PdfTestDialogs;

Future<Uint8List> picture(int w, int h) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
    ui.Paint()..color = const ui.Color(0xFF336699),
  );
  final image = await recorder.endRecording().toImage(w, h);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

Uint8List turnedPhoto(int w, int h) => Uint8List.fromList([
  0xFF,
  0xD8,
  0xFF,
  0xE1,
  0,
  34,
  ...'Exif'.codeUnits,
  0,
  0,
  ...'MM'.codeUnits,
  0,
  42,
  0,
  0,
  0,
  8,
  0,
  1,
  0x01,
  0x12,
  0,
  3,
  0,
  0,
  0,
  1,
  0,
  6,
  0,
  0,
  0,
  0,
  0,
  0,
  0xFF,
  0xC0,
  0,
  11,
  8,
  h >> 8,
  h & 255,
  w >> 8,
  w & 255,
  1,
  1,
  0x11,
  0,
  0xFF,
  0xDA,
  0,
  8,
  1,
  1,
  0,
  0,
  63,
  0,
  0,
  0xFF,
  0xD9,
]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakePdfEngine engine;
  late PdfTestDialogs dialogs;
  late ShellController shell;
  late List<ShellNotice> notices;

  setUpAll(initializeDateFormatting);
  setUp(() async {
    engine = FakePdfEngine([
      for (var i = 0; i < 30; i++) (width: 612, height: 792, quarterTurns: 0),
    ]);
    final inner = FakeDialogs();
    final base = await memoryServices(dialogs: inner);
    dialogs = PdfTestDialogs(inner);
    shell = ShellController(
      AppServices(
        env: SessionEnv(
          clock: base.env.clock,
          clipboard: base.env.clipboard,
          normalizer: base.env.normalizer,
          renderer: FlutterDocumentRenderer(),
          shapes: base.env.shapes,
          measurer: base.env.measurer,
          shortcuts: base.env.shortcuts,
          pdfEngine: engine,
        ),
        fs: base.fs,
        library: base.library,
        settings: base.settings,
        dialogs: dialogs,
        packs: base.packs,
      ),
    );
    notices = [];
    shell.notices.listen(notices.add);
  });
  tearDown(() => shell.dispose());

  DocumentSession notebook(int pages, {required int at}) {
    final s = shell.quickPage();
    final c = s.controller..viewportSize = const Vec2(390, 844);
    for (var i = 1; i < pages; i++) {
      c.run('page.add');
    }
    c.run('page.goTo', at);
    return s;
  }

  void write(EditorController c) =>
      c.insertShape('note.sticky', center: const Vec2(200, 200));

  test('a PDF of thirty pages after page 4, written on, exported whole and '
      'saved', () async {
    final s = notebook(6, at: 3);
    final c = s.controller;
    final before = [for (final p in s.document.pages) p.id];
    dialogs.pdf = PickedFile(name: 'Lecture 3.pdf', bytes: fakePdfBytes);
    await shell.insertPdfPages(s);

    final pages = s.document.pages;
    expect(shell.sessions, [s], reason: 'no other document was opened');
    expect(pages, hasLength(36));
    expect([for (final p in pages.take(4)) p.id], before.take(4));
    expect([for (final p in pages.skip(34)) p.id], before.skip(4));
    final id = BoardCodec.assetId(fakePdfBytes);
    final sheets = pages.sublist(4, 34);
    for (var i = 0; i < 30; i++) {
      expect((sheets[i].paperAsset, sheets[i].paperAssetPage), (id, i));
      expect(sheets[i].paperSize, const Vec2(612, 792));
    }
    expect(c.pageId, sheets.first.id, reason: 'the first page of the PDF');
    expect(s.assets[id]!.mime, pdfMimeType);

    write(c);
    final page = c.document
        .descendantsOf(sheets.first.id)
        .whereType<ShapeNode>();
    expect(page, hasLength(1), reason: 'written on the page of the PDF');

    await shell.export(s, FileKind.pdf);
    final (_, pdf, kind) = dialogs.inner.exports.single;
    expect(kind, FileKind.pdf);
    final count = RegExp(r'/Count\s+(\d+)').firstMatch(latin1.decode(pdf));
    expect(count?.group(1), '36');
    expect({for (final (p, _) in engine.renders) p}, hasLength(30));

    await shell.save(s);
    final entry = shell.services.library.documents.single;
    final file = BoardCodec.decode(
      (await shell.services.library.read(entry.id))!,
    );
    expect(file.document.pages, hasLength(36));
    expect(file.assets[id]!.bytes, fakePdfBytes);

    c
      ..undo()
      ..undo();
    expect([for (final p in s.document.pages) p.id], before);
    expect(c.canUndo, isTrue, reason: 'the pages added before are still there');
  });

  test(
    'photos become sheets as wide as the page, in the order chosen',
    () async {
      final s = notebook(2, at: 0);
      final width = s.document.pages.first.paperSize!.x;
      dialogs.inner.images = [
        PickedFile(name: 'a.png', bytes: await picture(400, 200)),
        PickedFile(name: 'b.jpg', bytes: turnedPhoto(400, 300)),
      ];
      await shell.insertPicturePages(s);
      final pages = s.document.pages;
      expect(pages, hasLength(4));
      expect(pages[1].paperSize, Vec2(width, width / 2));
      expect(pages[2].paperSize!.x, width);
      expect(pages[2].paperSize!.y, closeTo(width * 4 / 3, 0.01));
      expect(s.controller.pageId, pages[1].id);
      expect(s.assets[pages[1].paperAsset!]!.mime, 'image/png');
      expect(s.assets[pages[2].paperAsset!]!.mime, 'image/jpeg');
      s.controller.undo();
      expect(s.document.pages, hasLength(2));
    },
  );

  test('what cannot be read is told, and nothing changes', () async {
    final l = lookupAppL10n(const ui.Locale('en'));
    final s = notebook(2, at: 0);
    final revision = s.document.revision;
    engine.problem = PdfProblem.password;
    dialogs.pdf = PickedFile(name: 'exam.pdf', bytes: fakePdfBytes);
    await shell.insertPdfPages(s);
    dialogs.inner.images = [
      PickedFile(name: 'x.png', bytes: Uint8List.fromList([1, 2, 3])),
    ];
    await shell.insertPicturePages(s);
    dialogs.pdf = null;
    dialogs.inner.images = const [];
    await shell.insertPdfPages(s);
    await shell.insertPicturePages(s);
    await Future<void>.delayed(Duration.zero);
    expect(s.document.revision, revision);
    expect(notices, hasLength(2));
    expect(describeNotice(l, notices.first), l.noticePdfPassword('exam.pdf'));
    expect(notices.last, isA<OutsideNoticesNotice>());
  });

  test('offered in notebooks, not on a board of canvas pages', () async {
    final s = notebook(1, at: 0);
    for (final id in [
      ShellCommand.insertPdfPages,
      ShellCommand.insertPicturePages,
    ]) {
      expect(s.controller.canRun(id), isTrue, reason: id);
    }
    final board = (await shell.createDocument(profile: BoardProfile.board))!;
    for (final id in [
      ShellCommand.insertPdfPages,
      ShellCommand.insertPicturePages,
    ]) {
      expect(board.controller.canRun(id), isFalse, reason: id);
    }
  });

  test('a notebook closed while the file was read is left alone', () async {
    final s = notebook(2, at: 0);
    dialogs.pdf = PickedFile(name: 'a.pdf', bytes: fakePdfBytes);
    final running = shell.insertPdfPages(s);
    await shell.close(s);
    await running;
    expect(notices, isEmpty);
  });
}
