library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/foundation.dart';

import '../pdf/pdf_backdrops.dart';
import '../platform/image_normalizer.dart';
import '../platform/system_clipboard.dart';
import '../search/document_find.dart';
import '../storage/document_source.dart';
import '../storage/library_store.dart';
import 'autosave.dart';
import 'outside_paste.dart';
import 'renderer.dart';
import 'session_env.dart';

final class DocumentSession extends ChangeNotifier {
  DocumentSession({
    required Document document,
    required DocumentSource source,
    required this.env,
    Map<String, AssetBlob> assets = const {},
    FileManifest? manifest,
    bool needsSave = false,
    EditorSettings? settings,
    void Function(DocumentSession session)? configure,
  }) : _source = source,
       _manifest = manifest,
       _everSaved = manifest != null {
    final store = MemoryAssetStore([
      for (final a in assets.values)
        StoredAsset(id: a.id, bytes: a.bytes, mime: a.mime, name: a.name),
    ]);
    _learnCustomShapes(store, store.ids);
    controller = EditorController(
      document: document,
      shapes: env.shapes(),
      textMeasurer: env.measurer(),
      assets: store,
      shortcuts: env.shortcuts,
      settings: settings,
    );
    images = MemoryAssetImages({for (final a in assets.values) a.id: a.bytes});
    backdrops = PdfBackdrops(
      engine: env.pdfEngine,
      lookup: (id) {
        final a = store[id];
        return a == null ? null : (bytes: a.bytes, mime: a.mime);
      },
    );
    _unlisten
      ..add(
        store.changed.listen((id) {
          final a = store[id];
          if (a != null) images.put(id, a.bytes);
          _learnCustomShapes(store, [id]);
        }),
      )
      ..add(controller.requests.listen(_onRequest))
      ..add(controller.document.changes.listen(_carryCustomShapes));
    final shapes = controller.shapes;
    if (shapes is MapShapeRegistry) {
      _libraries = _librariesOf(shapes);
      _unlisten.add(shapes.changed.listen((_) => _onLibraries(shapes)));
    }
    if (needsSave) _changeSerial = 1;
    configure?.call(this);
    _autosave = Autosave(
      controller: controller,
      clock: env.clock,
      delay: env.autosaveDelay,
      onChange: _onChange,
      onDue: () => unawaited(save()),
    );
  }

  final SessionEnv env;

  late final EditorController controller;

  late final MemoryAssetImages images;

  late final PdfBackdrops backdrops;

  late final DocumentFind find = DocumentFind(
    controller: controller,
    backdrops: backdrops,
    clock: env.clock,
    handwriting: env.handwriting,
  );

  late final Autosave _autosave;
  final List<void Function()> _unlisten = [];
  final ValueNotifier<int> _shapesRevision = ValueNotifier(0);
  Map<String, ShapeLibrary> _libraries = const {};
  final PasteRepeat _pasteRepeat = PasteRepeat();
  final Set<String> _verified = {};

  DocumentSource _source;
  FileManifest? _manifest;
  bool _everSaved;
  int _changeSerial = 0;
  int _savedSerial = 0;
  int _saving = 0;
  Object? _saveError;
  DateTime? _lastPreviewAt;
  Uint8List? _lastPreview;
  bool _previewStale = false;
  Future<bool> _saveChain = Future<bool>.value(true);
  Future<void> _clipboardWrite = Future<void>.value();
  bool _closed = false;
  bool _disposed = false;

  Document get document => controller.document;

  AssetStore get assets => controller.assets;

  DocumentSource get source => _source;

  String get title => (document.root.title ?? '').trim();

  bool get isDirty => _changeSerial != _savedSerial;

  bool get isSaving => _saving > 0;

  Object? get saveError => _saveError;

  bool get everSaved => _everSaved;

  bool get isClosed => _closed;

  void _onChange() {
    _changeSerial++;
    notifyListeners();
  }

  void _onRequest(EditorRequest r) {
    if (r is ClipboardWriteRequest) {
      _clipboardWrite = _writeClipboard(r.payload);
    }
  }

  ValueListenable<int> get shapesRevision => _shapesRevision;

  static Map<String, ShapeLibrary> _librariesOf(MapShapeRegistry r) => {
    for (final l in r.libraries) l.id: l,
  };

  void _onLibraries(MapShapeRegistry shapes) {
    if (_disposed) return;
    final now = _librariesOf(shapes);
    final changed = <String>{
      for (final e in now.entries)
        if (!identical(_libraries[e.key], e.value)) e.key,
      for (final id in _libraries.keys)
        if (!now.containsKey(id)) id,
    };
    _libraries = now;
    if (changed.isEmpty || !_usesLibrary(changed)) return;
    controller.scene.invalidateAll();
    _shapesRevision.value++;
  }

  bool _usesLibrary(Set<String> libraries) {
    for (final n in document.allNodes) {
      if (n is! ShapeNode) continue;
      final id = n.shape;
      final dot = id.indexOf('.');
      if (dot > 0 && libraries.contains(id.substring(0, dot))) return true;
    }
    return false;
  }

  Future<bool> save({bool withPreview = false, bool evenUntouched = false}) {
    final run = _saveChain.then((_) => _save(withPreview, evenUntouched));
    _saveChain = run.catchError((Object _) => false);
    return run;
  }

  Future<bool> _save(bool withPreview, bool evenUntouched) async {
    if (_disposed) return false;
    if (!isDirty && _everSaved && !(withPreview && _previewStale)) return true;
    if (!isDirty && !_everSaved && _source.isLibrary && !evenUntouched) {
      return true;
    }
    _autosave.cancel();
    _saving++;
    notifyListeners();
    try {
      final now = env.clock.now();
      Uint8List? fresh;
      if (_source.wantsPreview) {
        final last = _lastPreviewAt;
        if (withPreview ||
            last == null ||
            now.difference(last) >= env.previewInterval) {
          fresh = await renderPreview(
            env.renderer,
            controller,
            images,
            backdrops,
          );
          _lastPreviewAt = now;
          if (fresh != null) _lastPreview = fresh;
        }
      }
      if (_disposed) return false;
      final serial = _changeSerial;
      final bytes = BoardCodec.encode(
        document,
        assets: usedAssets(),
        preview: _source.wantsPreview ? _lastPreview : null,
        modifiedAt: now,
        basedOn: _manifest,
        generator: LibraryStore.generatorName,
      );
      await _source.write(bytes, SaveInfo.of(document, preview: fresh));
      _manifest = BoardCodec.peekManifest(bytes);
      _savedSerial = serial;
      _everSaved = true;
      _previewStale = _source.wantsPreview && fresh == null;
      _saveError = null;
      return true;
    } on Object catch (e) {
      _saveError = e;
      return false;
    } finally {
      _saving--;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> saveAs(DocumentSource target) async {
    final previous = _source;
    final previousEverSaved = _everSaved;
    _source = target;
    _everSaved = false;
    _changeSerial++;
    notifyListeners();
    final ok = await save(withPreview: true);
    if (!ok) {
      _source = previous;
      _everSaved = previousEverSaved;
      notifyListeners();
    }
    return ok;
  }

  Future<bool> close() async {
    if (_closed) return true;
    if (controller.textEdit != null) controller.commitTextEdit();
    final ok = await save(withPreview: true);
    if (!ok) return false;
    _closed = true;
    _autosave.dispose();
    return true;
  }

  void noteOutsideChange() {
    if (_disposed || _closed) return;
    _autosave.schedule();
  }

  Future<bool> flush() => isDirty ? save() : Future<bool>.value(true);

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _autosave.dispose();
    for (final u in _unlisten) {
      u();
    }
    _shapesRevision.dispose();
    images.dispose();
    find.dispose();
    backdrops.dispose();
    controller.dispose();
    super.dispose();
  }

  void _learnCustomShapes(AssetStore store, Iterable<String> ids) {
    final mine = env.customShapes;
    if (mine == null) return;
    for (final id in ids) {
      final a = store[id];
      if (a != null && a.mime == customShapeMime) mine.learn(id, a.bytes);
    }
  }

  void _carryCustomShapes(DocumentChange change) {
    final mine = env.customShapes;
    if (mine == null) return;
    void carry(Node n) {
      if (n is! ShapeNode) return;
      final asset = customShapeAssetOf(n.shape);
      if (asset == null || assets.contains(asset)) return;
      final found = mine.assetFor(n.shape);
      if (found != null) assets.put(found);
    }

    change.changes.created.values.forEach(carry);
    for (final u in change.changes.updated.values) {
      if (u.keys.contains(K.shape)) carry(u.after);
    }
  }

  Map<String, AssetBlob> usedAssets() {
    final out = <String, AssetBlob>{};
    for (final id in referencedAssetIds(document)) {
      final a = assets[id];
      if (a == null) continue;
      if (!_verified.contains(id)) {
        if (assetIdOf(a.bytes) != id) continue;
        _verified.add(id);
      }
      out[id] = AssetBlob(id: id, mime: a.mime, bytes: a.bytes, name: a.name);
    }
    return out;
  }

  Map<String, AssetBlob> assetsFor(BoardFile file) => {
    for (final id in referencedAssetIds(file.document))
      if (file.assets[id] case final own?)
        id: own
      else if (assets[id] case final a?)
        id: AssetBlob(id: id, mime: a.mime, bytes: a.bytes, name: a.name),
  };

  void becomeAs(BoardFile file) {
    for (final a in assetsFor(file).values) {
      if (assets.contains(a.id)) continue;
      assets.put(
        StoredAsset(id: a.id, bytes: a.bytes, mime: a.mime, name: a.name),
      );
    }
    final ops = opsBetween(document, file.document, keep: const {K.title});
    if (ops.isEmpty) return;
    controller
      ..clearSelection()
      ..apply(ops, label: 'Restore version');
    notifyListeners();
  }

  void rename(String newTitle) {
    final t = newTitle.trim();
    if (t == title) return;
    controller.apply([
      UpdateOp(NodeId.root, {K.title: t.isEmpty ? null : t}),
    ], label: 'Rename');
    notifyListeners();
  }

  Future<OutsideResult> pasteOutside({
    OutsideContent? content,
    Vec2? at,
    bool plainTextOnly = false,
    AssetLookup? borrow,
    CaretInserter? insertAtCaret,
  }) async {
    final c = content ?? await env.clipboard.read();
    return _bringIn(
      c,
      drop: false,
      at: at,
      plainTextOnly: plainTextOnly,
      borrow: borrow,
      insertAtCaret: insertAtCaret,
    );
  }

  Future<OutsideResult> dropOutside(
    OutsideContent content, {
    required Vec2 at,
    AssetLookup? borrow,
  }) => _bringIn(content, drop: true, at: at, borrow: borrow);

  Future<OutsideResult> _bringIn(
    OutsideContent raw, {
    required bool drop,
    Vec2? at,
    bool plainTextOnly = false,
    AssetLookup? borrow,
    CaretInserter? insertAtCaret,
  }) async {
    if (raw.items.isEmpty || _disposed) return OutsideResult.none;
    final content = await normalizeOutside(raw, env.normalizer);
    if (_disposed) return OutsideResult.none;
    final plan = OutsideInterpreter(shapes: controller.shapes).interpret(
      content,
      outsideOptions(controller, plainTextOnly: plainTextOnly),
    );

    final inline = plan.inlineText;
    if (!drop &&
        inline != null &&
        controller.textEdit != null &&
        insertAtCaret != null &&
        insertAtCaret(inline.plainText)) {
      return OutsideResult(notices: plan.notices, insertedInline: true);
    }

    var pasted = const <NodeId>[];
    if (plan.nodes.isNotEmpty) {
      for (final a in plan.assets.values) {
        assets.put(
          StoredAsset(id: a.id, bytes: a.bytes, mime: a.mime, name: a.name),
        );
      }
      for (final id in plan.borrowedAssets) {
        if (assets.contains(id)) continue;
        final found = borrow?.call(id);
        if (found != null) assets.put(found);
      }
      var center = outsideLandingCenter(
        controller,
        plan.nodes,
        drop: drop,
        at: at,
      );
      if (!drop) center += _pasteRepeat.offsetFor(plan.nodes, center);
      controller.paste(
        ClipboardPayload(
          nodes: plan.nodes,
          assets: [...plan.assets.keys, ...plan.borrowedAssets],
        ),
        at: center,
        label: drop ? 'Drop' : 'Paste',
      );
      pasted = controller.selection.ids.toList();
    }
    return OutsideResult(
      pasted: pasted,
      notices: plan.notices,
      openAsDocuments: plan.openAsDocuments,
    );
  }

  Future<void> copySelection() {
    controller.copySelection();
    return _clipboardWrite;
  }

  static ClipboardPayload _leaving(ClipboardPayload payload) =>
      ClipboardPayload(
        nodes: [
          for (final n in withoutReplaced(
            payload.nodes.map(Node.tryFromJson).nonNulls,
          ))
            n.toJson(),
        ],
        assets: payload.assets,
      );

  Future<void> _writeClipboard(ClipboardPayload payload) {
    final roots = [
      for (final j in payload.nodes)
        if (Node.tryFromJson(j) case final Node n
            when controller.document.contains(n.id) &&
                !payload.nodes.any((o) => o['id'] == n.parent?.value))
          n.id,
    ];
    final clipboard = env.clipboard;
    return clipboard.write(
      ClipboardWrite(
        payload: _leaving(payload),
        plainText: selectionPlainText(controller, roots),
        png: clipboard.writesImages
            ? () => env.renderer.selectionPng(controller, roots, images)
            : null,
      ),
    );
  }
}
