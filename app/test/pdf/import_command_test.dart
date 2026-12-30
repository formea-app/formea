import 'dart:typed_data';
import 'dart:ui' show Locale;

import 'package:board_app/app/app_services.dart';
import 'package:board_app/l10n/generated/app_l10n.dart';
import 'package:board_app/pdf/backdrop_export.dart';
import 'package:board_app/pdf/backdrop_sources.dart';
import 'package:board_app/pdf/pdf_dialogs.dart';
import 'package:board_app/pdf/pdf_engine.dart';
import 'package:board_app/platform/file_dialogs.dart';
import 'package:board_app/session/renderer.dart';
import 'package:board_app/session/session_env.dart';
import 'package:board_app/shell/command_ids.dart';
import 'package:board_app/shell/notices.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import 'fake_pdf_engine.dart';

final class PdfTestDialogs implements FileDialogs, PdfDialogs {
  PdfTestDialogs(this.inner);

  final FakeDialogs inner;

  PickedFile? pdf;

  @override
  Future<PickedFile?> openPdf() async => pdf;

  @override
  Future<PickedFile?> openDocument() => inner.openDocument();

  @override
  Future<List<PickedFile>> openDrawios() => inner.openDrawios();

  @override
  Future<List<PickedFile>> openImages() => inner.openImages();

  @override
  Future<List<PickedFile>> openZips() => inner.openZips();

  @override
  bool get canChooseSaveLocation => inner.canChooseSaveLocation;

  @override
  Future<String?> chooseSaveLocation(String suggestedName) =>
      inner.chooseSaveLocation(suggestedName);

  @override
  Future<bool> saveExport(
    String suggestedName,
    Uint8List bytes,
    FileKind kind,
  ) => inner.saveExport(suggestedName, bytes, kind);

  @override
  void localize(String Function(FileKind kind) describe) =>
      inner.localize(describe);
}

final class BackdropRecorder implements DocumentRenderer, BackdropPdfRenderer {
  final FakeRenderer inner = FakeRenderer();
  Map<BackdropRef, Uint8List>? backdrops;

  Map<BackdropRef, List<BackdropWord>>? words;

  PageBackdrops? live;

  @override
  Future<Uint8List?> preview(EditorController c, AssetImages images) =>
      inner.preview(c, images);

  @override
  Future<Uint8List?> selectionPng(
    EditorController c,
    List<NodeId> ids,
    AssetImages images,
  ) => inner.selectionPng(c, ids, images);

  @override
  Future<Uint8List?> pagePng(
    EditorController c,
    AssetImages images, {
    PageBackdrops? backdrops,
  }) {
    live = backdrops;
    return inner.pagePng(c, images, backdrops: backdrops);
  }

  @override
  Future<Uint8List?> contentPng(EditorController c, AssetImages images) =>
      inner.contentPng(c, images);

  @override
  Future<Uint8List> pageSvg(
    EditorController c,
    Map<String, AssetBlob> a, {
    Map<BackdropRef, Uint8List> backdrops = const {},
    bool carry = false,
  }) => inner.pageSvg(c, a, backdrops: backdrops, carry: carry);

  @override
  Future<Uint8List> documentPdf(EditorController c, Map<String, AssetBlob> a) =>
      inner.documentPdf(c, a);

  @override
  Future<Uint8List> documentPdfWithBackdrops(
    EditorController c,
    Map<String, AssetBlob> assets,
    Map<BackdropRef, Uint8List> backdrops, {
    Map<BackdropRef, List<BackdropWord>> words = const {},
  }) async {
    this.backdrops = backdrops;
    this.words = words;
    return inner.documentPdf(c, assets);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakePdfEngine engine;
  late PdfTestDialogs dialogs;
  late BackdropRecorder renderer;
  late ShellController shell;
  late List<ShellNotice> notices;

  setUp(() async {
    engine = FakePdfEngine([
      (width: 595.28, height: 841.89, quarterTurns: 0),
      (width: 612, height: 792, quarterTurns: 1),
    ]);
    final inner = FakeDialogs();
    final base = await memoryServices(dialogs: inner);
    dialogs = PdfTestDialogs(inner);
    renderer = BackdropRecorder();
    shell = ShellController(
      AppServices(
        env: SessionEnv(
          clock: base.env.clock,
          clipboard: base.env.clipboard,
          normalizer: base.env.normalizer,
          renderer: renderer,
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

  test('Import PDF… makes a notebook in the library, opened on its first '
      'sheet at the reading zoom', () async {
    dialogs.pdf = PickedFile(name: 'Lecture 3.pdf', bytes: fakePdfBytes);
    final s = await shell.importPdf();
    expect(s, isNotNull);
    expect(shell.active, s);
    expect(s!.title, 'Lecture 3');
    final pages = s.document.pages;
    expect(pages.map((p) => p.paperSize), const [
      Vec2(595.28, 841.89),
      Vec2(792, 612),
    ]);
    expect(pages.map((p) => p.name), ['Page 1', 'Page 2']);
    final id = BoardCodec.assetId(fakePdfBytes);
    expect(pages.every((p) => p.paperAsset == id), isTrue);
    expect(s.assets[id]!.mime, pdfMimeType);

    final entry = shell.services.library.documents.single;
    expect(entry.title, 'Lecture 3');
    final file = BoardCodec.decode(
      (await shell.services.library.read(entry.id))!,
    );
    expect(file.assets[id]!.bytes, fakePdfBytes);

    final c = s.controller..viewportSize = const Vec2(390, 844);
    expect(c.pageId, pages.first.id);
    expect(c.camera.zoom, closeTo((390 - 32) / 595.28, 1e-9));
  });

  test('the command runs from the menu id', () async {
    dialogs.pdf = PickedFile(name: 'a.pdf', bytes: fakePdfBytes);
    expect(ShellCommand.all, contains(ShellCommand.importPdf));
    shell.run(ShellCommand.importPdf);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(shell.sessions, hasLength(1));
  });

  test('a PDF chosen with Open is imported the same way', () async {
    dialogs.inner.document = PickedFile(
      name: 'scan.PDF',
      bytes: fakePdfBytes,
      path: '/files/scan.PDF',
    );
    final s = await shell.openFile();
    expect(s, isNotNull);
    expect(s!.document.pages, hasLength(2));
    expect(shell.services.library.documents, hasLength(1));
  });

  test('a protected or broken PDF is told, and nothing opens', () async {
    final l = lookupAppL10n(const Locale('en'));
    engine.problem = PdfProblem.password;
    dialogs.pdf = PickedFile(name: 'secret.pdf', bytes: fakePdfBytes);
    expect(await shell.importPdf(), isNull);
    engine.problem = null;
    dialogs.pdf = PickedFile(
      name: 'junk.pdf',
      bytes: Uint8List.fromList([1, 2, 3]),
    );
    expect(await shell.importPdf(), isNull);
    await Future<void>.delayed(Duration.zero);
    expect(shell.sessions, isEmpty);
    expect(notices.map((n) => describeNotice(l, n)), [
      l.noticePdfPassword('secret.pdf'),
      l.noticePdfUnreadable('junk.pdf'),
    ]);
  });

  test('Export as PDF hands the sheets\' backdrops to the renderer', () async {
    dialogs.pdf = PickedFile(name: 'a.pdf', bytes: fakePdfBytes);
    engine.words = {0: 'Ohm law'};
    final s = (await shell.importPdf())!;
    await shell.export(s, FileKind.pdf);
    final id = BoardCodec.assetId(fakePdfBytes);
    expect(renderer.backdrops!.keys, [BackdropRef(id), BackdropRef(id, 1)]);
    for (final png in renderer.backdrops!.values) {
      expect(png.sublist(1, 4), 'PNG'.codeUnits);
    }
    expect(renderer.words!.keys, [BackdropRef(id)]);
    expect(renderer.words!.values.single.map((w) => w.text), ['Ohm ', 'law']);
    expect(engine.renders, [(0, 1653), (1, 2200)]);
    expect(dialogs.inner.exports.single.$3, FileKind.pdf);
  });

  for (final kind in [FileKind.png, FileKind.svg]) {
    test('Export as ${kind.name}, editable, shows the page of the PDF, and '
        'carries its picture, not the PDF', () async {
      dialogs.pdf = PickedFile(name: 'a.pdf', bytes: fakePdfBytes);
      final s = (await shell.importPdf())!;
      s.controller.pageId = s.document.pages.last.id;
      await shell.services.settings.update(
        (s) => s.copyWith(editablePictures: true),
      );
      await shell.export(s, kind);
      if (kind == FileKind.png) {
        expect(renderer.live, same(s.backdrops));
      }
      final (_, bytes, _) = dialogs.inner.exports.single;
      final file = documentInPicture(bytes)!;
      final page = file.document.pages.single;
      final picture = file.assets[page.paperAsset]!;
      expect(picture.mime, 'image/png');
      expect(file.assets, hasLength(1));
      expect(engine.renders, [(1, 2200)]);
    });
  }
}
