library;

import 'dart:async';
import 'dart:convert' show utf8;
import 'dart:ui' show Locale;

import 'package:board_ai/board_ai.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:board_ui/board_ui.dart' show NotebookSetup;
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as paths;

import '../ai/ai_client.dart';
import '../ai/ai_complete.dart';
import '../ai/ai_drawing.dart';
import '../ai/ai_organize.dart';
import '../ai/ai_shape.dart';
import '../app/app_services.dart';
import '../l10n/generated/app_l10n.dart';
import '../packs/my_shapes_store.dart' show MyShape;
import '../pdf/backdrop_export.dart';
import '../pdf/pdf_dialogs.dart';
import '../pdf/pdf_engine.dart';
import '../pdf/pdf_import.dart' as pdf;
import '../pdf/sheet_sources.dart';
import '../plan/plan.dart';
import '../platform/file_dialogs.dart';
import '../platform/primary_input.dart';
import '../platform/touch_dialogs.dart' show TouchFileDialogs, safeFileName;
import '../recognition/page_text_sheet.dart'
    show readPageLines, readingLanguages;
import '../recognition/text_recognizer.dart' show RecognizedLine;
import '../session/document_session.dart';
import '../session/outside_paste.dart';
import '../session/page_picture.dart';
import '../storage/document_source.dart';
import '../storage/library_store.dart';
import '../sync/cloud_sync.dart' show CloudNotice;
import '../templates/templates.dart';
import '../video/video_export.dart';
import 'command_ids.dart';
import 'notices.dart';
import 'shell_commands.dart';

part 'shell_ai.dart';
part 'shell_drawio.dart';
part 'shell_mermaid.dart';
part 'shell_notebooks.dart';
part 'shell_plan.dart';
part 'shell_plus.dart';
part 'shell_present.dart';
part 'shell_shapes.dart';
part 'shell_sheets.dart';
part 'shell_versions.dart';
part 'shell_video.dart';

abstract interface class ShellPrompts {
  AppL10n get strings;

  Future<String?> askTitle(String current);

  Future<bool> confirmImport(String fileName);

  Future<bool> confirmDeleteForever(String title);

  Future<void> showImportWarnings(List<ImportWarning> warnings);

  Future<void> showImportSummary(ImportSummary summary);

  Future<void> showSettings();

  void showAbout();

  bool insertAtCaret(String text);
}

final class ShellController extends ChangeNotifier {
  ShellController(this.services) {
    services.settings.addListener(_onSettings);
    final sync = services.sync;
    if (sync != null) {
      addListener(_showToSync);
      _cloudNotices = sync.notices.listen((n) => notify(CloudCopyNotice(n)));
    }
  }

  final AppServices services;

  ShellPrompts? prompts;

  Future<bool> Function(PlusFeature feature)? offerPlus;

  AiPrompts? aiPrompts;

  Future<MermaidDiagram?> Function()? askMermaid;

  Future<bool?> Function({required bool versions})? askKeepPresented;

  Future<void> Function(DocumentSession session)? showVersions;

  ShapePrompts? shapePrompts;

  final ValueNotifier<String?> homeSubject = ValueNotifier(null);

  final ValueNotifier<String> homeSearch = ValueNotifier('');

  final ValueNotifier<bool> aiPreparing = ValueNotifier(false);

  final List<DocumentSession> _sessions = [];
  DocumentSession? _active;
  final StreamController<ShellNotice> _notices =
      StreamController<ShellNotice>.broadcast();

  void Function(DocumentSession session) disposeLater = _disposeNow;

  static void _disposeNow(DocumentSession s) => s.dispose();

  _Presentation? _presenting;

  void Function(void Function() action) afterLayout = _doNow;

  static void _doNow(void Function() action) => action();

  void _changed() => notifyListeners();

  StreamSubscription<CloudNotice>? _cloudNotices;

  void _showToSync() {
    final source = _active?.source;
    services.sync?.show(source is LibrarySource ? source.id : null);
  }

  Stream<ShellNotice> get notices => _notices.stream;

  List<DocumentSession> get sessions => List.unmodifiable(_sessions);

  DocumentSession? get active => _active;

  AppL10n get _l => prompts?.strings ?? lookupAppL10n(const Locale('en'));

  void activate(DocumentSession? session) {
    if (session != null && !_sessions.contains(session)) return;
    if (_active == session) return;
    stopPresenting();
    final left = _active;
    _active = session;
    notifyListeners();
    if (session == null && left != null && !left.isClosed) {
      unawaited(left.save(withPreview: true));
    }
  }

  bool canRun(String id) {
    final a = _active;
    if (a != null) return a.controller.canRun(id);
    return globalShellCommands.contains(id);
  }

  bool? isChecked(String id) {
    final c = _active?.controller;
    if (c == null) return null;
    return c.commands[id]?.isChecked?.call(c);
  }

  void run(String id, [Object? argument]) {
    final c = _active?.controller;
    if (c != null && c.commands[id] != null) {
      c.run(id, argument);
      return;
    }
    runGlobalShellCommand(this, id, argument);
  }

  void notify(ShellNotice notice) {
    if (!_notices.isClosed) _notices.add(notice);
  }

  StoredAsset? findAsset(String id) {
    for (final s in _sessions) {
      final a = s.assets[id];
      if (a != null) return a;
    }
    return null;
  }

  DocumentSession _add(
    Document document,
    DocumentSource source, {
    Map<String, AssetBlob> assets = const {},
    FileManifest? manifest,
    bool needsSave = false,
    DocumentTemplate? template,
  }) {
    if (source is LibrarySource && services.library.entry(source.id) == null) {
      source = source.filedUnder(homeSubject.value);
    }
    final s = DocumentSession(
      document: document,
      source: source,
      env: services.env,
      assets: assets,
      manifest: manifest,
      needsSave: needsSave,
      configure: (s) {
        registerShellCommands(s, this);
        s.controller.updateSettings(_personal);
        template?.buildInto(s.controller, _l);
        if (touchIsPrimaryInput &&
            s.controller.profile.id == BoardProfile.board) {
          s.controller.setTool('pen');
        }
      },
    );
    s.controller.changes.listen((ch) {
      if (ch.has(EditorChange.settings)) _rememberTools(s.controller);
    });
    s.controller.requests.listen((r) {
      if (r is HistoryNoticeRequest) notify(HistoryNotice(isUndo: r.isUndo));
      if (r is RestHandRequest) _offerRestHand();
    });
    stopPresenting();
    _sessions.add(s);
    _active = s;
    if (source is LibrarySource) services.sync?.attach(s, source.id);
    notifyListeners();
    return s;
  }

  DocumentSession newDocument({
    BoardProfile? profile,
    DocumentTemplate? template,
  }) {
    final p =
        template?.profile ?? profile ?? services.settings.value.defaultProfile;
    final library = services.library;
    return _add(
      _blank(p, paper: template?.paper),
      LibrarySource(library, library.newId()),
      template: template,
    );
  }

  DocumentSession? _openAlready(String key) {
    for (final s in _sessions) {
      if (s.source.key == key) {
        activate(s);
        return s;
      }
    }
    return null;
  }

  Future<DocumentSession?> openLibraryDocument(String id) async {
    final source = LibrarySource(services.library, id);
    final open = _openAlready(source.key);
    if (open != null) return open;
    final name = services.library.entry(id)?.title ?? '';
    await services.sync?.beforeOpen(id);
    final Uint8List bytes;
    try {
      bytes = await source.read();
    } on Object {
      services.sync?.cancelOpen(id);
      notify(OpenFailedNotice(OpenProblem.unreadable, name));
      return null;
    }
    final s = _openDecoded(bytes, name, source);
    if (s == null) services.sync?.cancelOpen(id);
    return s;
  }

  DocumentSession? _openDecoded(
    Uint8List bytes,
    String name,
    DocumentSource source, {
    bool asCopy = false,
  }) {
    try {
      final file = BoardCodec.decode(bytes);
      return _add(
        file.document,
        source,
        assets: file.assets,
        manifest: asCopy ? null : file.manifest,
        needsSave: asCopy,
      );
    } on BoardFormatException catch (e) {
      notify(OpenFailedNotice(_problemOf(e), name));
      return null;
    }
  }

  Future<DocumentSession?> openFile() async {
    final picked = await services.dialogs.openDocument();
    if (picked == null) return null;
    return openPicked(picked);
  }

  Future<DocumentSession?> openPicked(PickedFile picked) async {
    final ext = picked.extension;
    if (ext == 'pdf' || looksLikePdf(picked.bytes)) {
      return importPdfFile(picked);
    }
    if (_pictures.contains(ext) || !_looksLikeBoard(picked.bytes)) {
      final reopened = await _openPicture(picked);
      if (reopened != null) return reopened.session;
    }
    if (ext == 'drawio' || ext == 'xml' || !_looksLikeBoard(picked.bytes)) {
      if (DrawioImporter.textIn(picked.bytes) != null) {
        final yes = await prompts?.confirmImport(picked.name) ?? false;
        return yes ? importDrawioFile(picked) : null;
      }
      if (_pictures.contains(ext)) {
        notify(ImportFailedNotice(DrawioImportError.notDrawio, picked.name));
        return null;
      }
    }
    final path = picked.path;
    if (path == null) {
      final library = services.library;
      final s = _openDecoded(
        picked.bytes,
        picked.name,
        LibrarySource(library, library.newId()),
        asCopy: true,
      );
      if (s != null) await save(s);
      return s;
    }
    final source = FileSource(services.fs, path);
    final open = _openAlready(source.key);
    if (open != null) return open;
    final s = _openDecoded(picked.bytes, picked.name, source);
    if (s != null) {
      unawaited(services.settings.update((x) => x.withRecentFile(path)));
    }
    return s;
  }

  Future<DocumentSession?> openPath(String path) async {
    final source = FileSource(services.fs, path);
    final open = _openAlready(source.key);
    if (open != null) return open;
    final bytes = await services.fs.read(path);
    if (bytes == null) {
      notify(OpenFailedNotice(OpenProblem.unreadable, source.fileName ?? path));
      return null;
    }
    return openPicked(
      PickedFile(
        name: path.split(RegExp(r'[/\\]')).last,
        bytes: bytes,
        path: path,
      ),
    );
  }

  static bool _looksLikeBoard(Uint8List b) =>
      b.length >= 4 && b[0] == 0x50 && b[1] == 0x4B && b[2] == 3 && b[3] == 4;

  static const Set<String> _pictures = {'svg', 'png'};

  Future<({DocumentSession? session})?> _openPicture(PickedFile picked) async {
    final BoardFile? file;
    try {
      file = documentInPicture(picked.bytes);
    } on BoardFormatException catch (e) {
      notify(OpenFailedNotice(_problemOf(e), picked.name));
      return (session: null);
    }
    if (file == null) return null;
    _nameAfter(file.document, picked.name);
    final library = services.library;
    final s = _add(
      file.document,
      LibrarySource(library, library.newId()),
      assets: file.assets,
      needsSave: true,
    );
    await save(s);
    return (session: s);
  }

  static void _nameAfter(Document doc, String fileName) {
    if ((doc.root.title ?? '').trim().isNotEmpty) return;
    final base = fileName.replaceFirst(
      RegExp(r'(\.drawio)?\.[^.]*$', caseSensitive: false),
      '',
    );
    doc.apply(
      Transaction([
        UpdateOp(NodeId.root, {K.title: base}),
      ], origin: TxOrigin.load),
    );
  }

  static OpenProblem _problemOf(BoardFormatException e) => switch (e.error) {
    BoardFormatError.notABoardFile => OpenProblem.notABoardFile,
    BoardFormatError.corrupt => OpenProblem.corrupt,
    BoardFormatError.needsNewerApp => OpenProblem.needsNewerApp,
  };

  Future<DocumentSession?> importPdf() async {
    final dialogs = services.dialogs;
    if (dialogs is! PdfDialogs) return null;
    final picked = await (dialogs as PdfDialogs).openPdf();
    return picked == null ? null : importPdfFile(picked);
  }

  Future<DocumentSession?> importPdfFile(PickedFile picked) async {
    final pdf.PdfImport result;
    try {
      result = await pdf.importPdf(
        picked.bytes,
        engine: services.env.pdfEngine,
        title: picked.name.replaceFirst(RegExp(r'\.[^.]*$'), ''),
        fileName: picked.name,
        pageName: _l.importedPageName,
        layerName: _l.defaultLayerName,
      );
    } on PdfOpenException catch (e) {
      notify(PdfImportFailedNotice(e.problem, picked.name));
      return null;
    }
    final library = services.library;
    final s = _add(
      result.document,
      LibrarySource(library, library.newId()),
      assets: {result.asset.id: result.asset},
      needsSave: true,
    );
    await save(s);
    return s;
  }

  Future<void> openDropped(List<OutsideItem> items) async {
    final files = [
      for (final item in items)
        if (item.forms.values.firstOrNull case final bytes?)
          PickedFile(name: item.fileName ?? '', bytes: bytes),
    ];
    final drawio = [
      for (final f in files)
        if (f.extension == 'drawio') f,
    ];
    final together = drawio.length > 1;
    for (final f in files) {
      if (!together || f.extension != 'drawio') await openPicked(f);
    }
    if (together) await importDrawioFiles(drawio);
  }

  Future<bool> save(
    DocumentSession session, {
    bool evenUntouched = false,
  }) async {
    final ok = await session.save(evenUntouched: evenUntouched);
    if (!ok) notify(SaveFailedNotice(displayTitle(session)));
    return ok;
  }

  bool get sendsCopies => !kIsWeb && !services.dialogs.canChooseSaveLocation;

  Future<void> sendEntry(String id) async {
    final open = _sessionOf(id);
    if (open != null) {
      await saveAs(open);
      return;
    }
    final bytes = await services.library.read(id);
    if (bytes == null) return;
    final title = (services.library.entry(id)?.title ?? '').trim();
    await services.dialogs.saveExport(
      title.isEmpty ? _l.untitled : title,
      bytes,
      FileKind.board,
    );
  }

  Future<void> sendEntryPdf(String id) async {
    final open = _sessionOf(id);
    if (open != null) return export(open, FileKind.pdf);
    final title = services.library.entry(id)?.title ?? '';
    final source = LibrarySource(services.library, id);
    final DocumentSession read;
    try {
      final file = BoardCodec.decode(await source.read());
      read = DocumentSession(
        document: file.document,
        source: source,
        env: services.env,
        assets: file.assets,
        manifest: file.manifest,
      );
    } on BoardFormatException catch (e) {
      notify(OpenFailedNotice(_problemOf(e), title));
      return;
    } on Object {
      notify(OpenFailedNotice(OpenProblem.unreadable, title));
      return;
    }
    try {
      await export(read, FileKind.pdf);
    } finally {
      read.dispose();
    }
  }

  Future<bool> saveAs(DocumentSession session) async {
    final dialogs = services.dialogs;
    final name = displayTitle(session);
    if (!dialogs.canChooseSaveLocation) {
      final bytes = BoardCodec.encode(
        session.document,
        assets: session.usedAssets(),
        modifiedAt: services.env.clock.now(),
      );
      return dialogs.saveExport(name, bytes, FileKind.board);
    }
    final path = await dialogs.chooseSaveLocation(name);
    if (path == null) return false;
    final ok = await session.saveAs(FileSource(services.fs, path));
    if (ok) {
      unawaited(services.sync?.detach(session));
      unawaited(services.settings.update((x) => x.withRecentFile(path)));
    } else {
      notify(SaveFailedNotice(name));
    }
    return ok;
  }

  Future<bool> close(DocumentSession session) async {
    if (!_sessions.contains(session)) return true;
    if (_presenting?.session == session) stopPresenting();
    await services.audio.finishFor(session);
    final ok = await session.close();
    if (!ok) {
      notify(SaveFailedNotice(displayTitle(session)));
      return false;
    }
    final i = _sessions.indexOf(session);
    _sessions.removeAt(i);
    if (_active == session) {
      _active = _sessions.isEmpty
          ? null
          : _sessions[i.clamp(0, _sessions.length - 1)];
    }
    notifyListeners();
    unawaited(services.sync?.detach(session));
    disposeLater(session);
    return true;
  }

  Future<void> flushAll() async {
    for (final s in [..._sessions]) {
      await s.flush();
    }
  }

  String displayTitle(DocumentSession session) {
    final t = session.title;
    if (t.isNotEmpty) return t;
    return session.source.fileName ?? _l.untitled;
  }

  Future<void> rename(DocumentSession session) async {
    final t = await prompts?.askTitle(session.title);
    if (t != null) session.rename(t);
  }

  Future<void> paste(DocumentSession session, {Vec2? at}) async {
    final r = await session.pasteOutside(
      at: at,
      borrow: findAsset,
      insertAtCaret: prompts?.insertAtCaret,
    );
    await _afterOutside(r);
  }

  Future<void> drop(
    DocumentSession session,
    OutsideContent content,
    Vec2 at,
  ) async {
    final r = await session.dropOutside(content, at: at, borrow: findAsset);
    await _afterOutside(r);
  }

  Future<void> _afterOutside(OutsideResult r) async {
    if (r.notices.isNotEmpty) notify(OutsideNoticesNotice(r.notices));
    if (r.openAsDocuments.isNotEmpty) await openDropped(r.openAsDocuments);
  }

  Future<void> insertImages(DocumentSession session) async {
    final files = await services.dialogs.openImages();
    if (files.isEmpty) return;
    final content = OutsideContent(
      items: [
        for (final f in files)
          OutsideItem(
            forms: {'application/octet-stream': f.bytes},
            fileName: f.name,
          ),
      ],
      origin: OutsideOrigin.drop,
    );
    final r = await session.pasteOutside(
      content: content,
      at: session.controller.visibleCenter,
    );
    await _afterOutside(r);
  }

  Future<void> export(DocumentSession session, FileKind kind) async {
    final r = services.env.renderer;
    final c = session.controller;
    try {
      final Uint8List? bytes = switch (kind) {
        FileKind.png || FileKind.svg => await pagePicture(
          r,
          session,
          kind,
          carry: services.settings.value.editablePictures,
        ),
        FileKind.pdf => await documentPdfWithSheets(
          r,
          c,
          session.usedAssets(),
          session.backdrops,
        ),
        FileKind.drawio => utf8.encode(
          DrawioExporter.export(
            c.scene,
            assets: session.usedAssets(),
            backdrops: await exportBackdrops(c.document, session.backdrops),
          ),
        ),
        _ => null,
      };
      if (bytes == null) {
        notify(ExportFailedNotice(kind));
        return;
      }
      final saved = await services.dialogs.saveExport(
        displayTitle(session),
        bytes,
        kind,
      );
      if (saved) notify(ExportedNotice(kind));
    } on Object {
      notify(ExportFailedNotice(kind));
    }
  }

  DocumentSession? _sessionOf(String id) {
    final key = LibrarySource(services.library, id).key;
    for (final s in _sessions) {
      if (s.source.key == key) return s;
    }
    return null;
  }

  Future<void> renameEntry(String id) async {
    final open = _sessionOf(id);
    if (open != null) {
      await rename(open);
      await open.save();
      return;
    }
    final e = services.library.entry(id);
    final t = await prompts?.askTitle(e?.title ?? '');
    if (t != null) await services.library.rename(id, t);
  }

  Future<void> duplicateEntry(String id) async {
    final open = _sessionOf(id);
    if (open != null) await open.save();
    final e = services.library.entry(id);
    final base = (e?.title ?? '').trim().isEmpty ? _l.untitled : e!.title!;
    await services.library.duplicate(id, _l.copyOf(base));
  }

  Future<void> trashEntry(String id) async {
    final open = _sessionOf(id);
    if (open != null && !await close(open)) return;
    await services.library.moveToTrash(id);
  }

  Future<void> deleteEntryForever(String id) async {
    final e = services.library.entry(id);
    final title = (e?.title ?? '').trim().isEmpty ? _l.untitled : e!.title!;
    if (!(await prompts?.confirmDeleteForever(title) ?? false)) return;
    await services.library.deleteForever(id);
  }

  void _onSettings() {
    for (final s in _sessions) {
      s.controller.updateSettings(_personal);
    }
    notifyListeners();
  }

  EditorSettings _personal(EditorSettings s) {
    final mine = services.settings.value;
    return s.copyWith(
      penOnlyDrawing: mine.penOnlyDrawing,
      restHand: mine.restHand,
      ink: mine.ink,
      eraser: mine.eraser,
      drawAndHold: mine.drawAndHold,
      scribbleErases: mine.scribbleErases,
    );
  }

  void _offerRestHand() {
    if (services.settings.value.restHandOffered || isPresenting) return;
    unawaited(
      services.settings.update((x) => x.copyWith(restHandOffered: true)),
    );
    notify(const RestHandNotice());
  }

  void _rememberTools(EditorController c) {
    final EditorSettings(:ink, :eraser, :restHand) = c.settings;
    final mine = services.settings.value;
    if (ink == mine.ink && eraser == mine.eraser && restHand == mine.restHand) {
      return;
    }
    unawaited(
      services.settings.update(
        (x) => x.copyWith(ink: ink, eraser: eraser, restHand: restHand),
      ),
    );
  }

  @override
  void dispose() {
    services.settings.removeListener(_onSettings);
    unawaited(_cloudNotices?.cancel());
    homeSubject.dispose();
    homeSearch.dispose();
    aiPreparing.dispose();
    for (final s in _sessions) {
      s.dispose();
    }
    _sessions.clear();
    unawaited(_notices.close());
    super.dispose();
  }
}
