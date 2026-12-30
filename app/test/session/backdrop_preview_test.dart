import 'dart:typed_data';

import 'package:board_app/platform/image_normalizer.dart';
import 'package:board_app/platform/system_clipboard.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/session/document_session.dart';
import 'package:board_app/session/renderer.dart';
import 'package:board_app/session/session_env.dart';
import 'package:board_app/shell/shortcuts.dart';
import 'package:board_app/storage/document_source.dart';
import 'package:board_app/storage/library_store.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart' show AssetBlob, BackdropRef;
import 'package:board_view/board_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

final class _BackdropRenderer
    implements DocumentRenderer, BackdropPreviewRenderer {
  final FakeRenderer _plain = FakeRenderer();

  final List<PageBackdrops?> given = [];

  int get plainPreviews => _plain.previews;

  @override
  Future<Uint8List?> previewWithBackdrops(
    EditorController c,
    AssetImages images,
    PageBackdrops? backdrops,
  ) async {
    given.add(backdrops);
    return tinyPng;
  }

  @override
  Future<Uint8List?> preview(EditorController c, AssetImages images) =>
      _plain.preview(c, images);

  @override
  Future<Uint8List?> selectionPng(
    EditorController c,
    List<NodeId> ids,
    AssetImages images,
  ) => _plain.selectionPng(c, ids, images);

  @override
  Future<Uint8List?> pagePng(
    EditorController c,
    AssetImages images, {
    PageBackdrops? backdrops,
  }) => _plain.pagePng(c, images, backdrops: backdrops);

  @override
  Future<Uint8List?> contentPng(EditorController c, AssetImages images) =>
      _plain.contentPng(c, images);

  @override
  Future<Uint8List> pageSvg(
    EditorController c,
    Map<String, AssetBlob> assets, {
    Map<BackdropRef, Uint8List> backdrops = const {},
    bool carry = false,
  }) => _plain.pageSvg(c, assets, backdrops: backdrops, carry: carry);

  @override
  Future<Uint8List> documentPdf(
    EditorController c,
    Map<String, AssetBlob> assets,
  ) => _plain.documentPdf(c, assets);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(DocumentSession, LibraryStore, String)> open(
    DocumentRenderer renderer,
  ) async {
    final clock = ManualClock();
    final store = await LibraryStore.open(
      MemoryStorageFs(),
      '/lib',
      now: clock.now,
    );
    final id = store.newId();
    final s = DocumentSession(
      document: Document.blank(profile: BoardProfile.notebook),
      source: LibrarySource(store, id),
      env: SessionEnv(
        clock: clock,
        clipboard: MemoryClipboard(),
        normalizer: const CodecImageNormalizer(),
        renderer: renderer,
        shortcuts: appShortcutTable,
      ),
    );
    addTearDown(s.dispose);
    return (s, store, id);
  }

  test('the preview on save is drawn with the session backdrops', () async {
    final renderer = _BackdropRenderer();
    final (s, store, id) = await open(renderer);
    s.controller.insertShape('basic.rect');
    expect(await s.close(), isTrue);
    expect(renderer.given, isNotEmpty);
    expect(renderer.given.every((b) => identical(b, s.backdrops)), isTrue);
    expect(renderer.plainPreviews, 0);
    expect(await store.preview(id), tinyPng);
  });

  test('a renderer without backdrops still makes the preview', () async {
    final renderer = FakeRenderer();
    final (s, store, id) = await open(renderer);
    s.controller.insertShape('basic.rect');
    expect(await s.close(), isTrue);
    expect(renderer.previews, greaterThan(0));
    expect(await store.preview(id), tinyPng);
  });
}
