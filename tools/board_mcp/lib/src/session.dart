library;

import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:board_shapes/board_shapes.dart';

import 'brand.dart';
import 'failure.dart';

final class DocSession {
  DocSession._(this.path, this.bytes, this.file, this.editor);

  factory DocSession.decode(String path, Uint8List bytes) {
    final BoardFile file;
    try {
      file = BoardCodec.decode(bytes);
    } on BoardFormatException catch (e) {
      throw ToolFailure(switch (e.error) {
        BoardFormatError.needsNewerApp =>
          '"$path" was saved by a newer ${McpBrand.product}; update '
              '${McpBrand.executable} to open it.',
        _ => '"$path" is not a readable ${McpBrand.product} document.',
      });
    }
    return DocSession._(path, bytes, file, _editorFor(file.document));
  }

  factory DocSession.fresh(String path, Document document) => DocSession._(
    path,
    null,
    BoardFile(
      document: document,
      manifest: FileManifest(
        formatVersion: BoardCodec.formatVersion,
        minReaderVersion: BoardCodec.minReaderVersion,
        generator: McpBrand.generator,
        profile: document.root.profile,
        pageCount: document.pages.length,
        nodeCount: 0,
      ),
    ),
    _editorFor(document),
  );

  static EditorController _editorFor(Document document) =>
      EditorController(document: document, shapes: StandardShapes.registry())
        ..viewportSize = const Vec2(1280, 800);

  final String path;

  final Uint8List? bytes;

  final BoardFile file;

  final EditorController editor;

  Document get document => file.document;

  SceneGeometry get scene => editor.scene;

  void requireWritable() {
    if (file.manifest.formatVersion > BoardCodec.formatVersion) {
      throw ToolFailure(
        '"$path" uses a newer file format than this server writes. It can '
        'be read, but not changed, until ${McpBrand.executable} is updated.',
      );
    }
    if (file.skippedNodes > 0 || file.droppedAssets.isNotEmpty) {
      throw ToolFailure(
        '"$path" has parts this server could not read. Open and save it in '
        '${McpBrand.product} first; changing it here would drop them.',
      );
    }
  }

  PageNode usePage(Object? selector) {
    final pages = document.pages;
    final PageNode? page = switch (selector) {
      null => pages.first,
      final int i when i >= 1 && i <= pages.length => pages[i - 1],
      final String id => pages.where((p) => p.id.value == id).firstOrNull,
      _ => null,
    };
    if (page == null) {
      throw ToolFailure(
        'There is no page $selector. The document has ${pages.length} '
        'page(s), numbered from 1.',
      );
    }
    editor.pageId = page.id;
    return page;
  }

  int numberOf(NodeId page) =>
      document.pages.indexWhere((p) => p.id == page) + 1;

  Uint8List encode(DateTime now) {
    try {
      return BoardCodec.encode(
        document,
        assets: usedAssetBlobs(document, file.assets),
        modifiedAt: now.toUtc(),
        generator: McpBrand.generator,
        basedOn: bytes == null ? null : file.manifest,
      );
    } on BoardSizeLimitException {
      throw ToolFailure('"$path" would become too large to save.');
    }
  }

  void dispose() => editor.dispose();
}
