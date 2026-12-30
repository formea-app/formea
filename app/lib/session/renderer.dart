library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/services.dart';

import '../pdf/backdrop_export.dart';

const int previewMaxSide = 640;

const int copyMaxSide = 4096;

abstract interface class DocumentRenderer {
  Future<Uint8List?> preview(EditorController c, AssetImages images);

  Future<Uint8List?> selectionPng(
    EditorController c,
    List<NodeId> ids,
    AssetImages images,
  );

  Future<Uint8List?> pagePng(
    EditorController c,
    AssetImages images, {
    PageBackdrops? backdrops,
  });

  Future<Uint8List?> contentPng(EditorController c, AssetImages images);

  Future<Uint8List> pageSvg(
    EditorController c,
    Map<String, AssetBlob> assets, {
    Map<BackdropRef, Uint8List> backdrops = const {},
    bool carry = false,
  });

  Future<Uint8List> documentPdf(
    EditorController c,
    Map<String, AssetBlob> assets,
  );
}

abstract interface class BackdropPreviewRenderer {
  Future<Uint8List?> previewWithBackdrops(
    EditorController c,
    AssetImages images,
    PageBackdrops? backdrops,
  );
}

Future<Uint8List?> renderPreview(
  DocumentRenderer renderer,
  EditorController c,
  AssetImages images,
  PageBackdrops? backdrops,
) => renderer is BackdropPreviewRenderer
    ? (renderer as BackdropPreviewRenderer).previewWithBackdrops(
        c,
        images,
        backdrops,
      )
    : renderer.preview(c, images);

final class FlutterDocumentRenderer
    implements DocumentRenderer, BackdropPdfRenderer, BackdropPreviewRenderer {
  FlutterDocumentRenderer({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  List<ExportFont>? _fonts;

  Future<List<ExportFont>> fonts() async {
    final cached = _fonts;
    if (cached != null) return cached;
    final out = <ExportFont>[];
    for (final e in BoardFonts.files.entries) {
      for (final f in e.value) {
        final data = await _bundle.load(
          'packages/${BoardFonts.package}/${f.asset}',
        );
        out.add(
          ExportFont(
            family: e.key,
            bytes: data.buffer.asUint8List(
              data.offsetInBytes,
              data.lengthInBytes,
            ),
            bold: f.weight >= 700,
            italic: f.italic,
          ),
        );
      }
    }
    return _fonts = out;
  }

  FlutterTextMeasurer? _measurer(EditorController c) {
    final m = c.scene.textMeasurer;
    return m is FlutterTextMeasurer ? m : null;
  }

  static Future<Uint8List?> _png(ui.Image image) async {
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data?.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } finally {
      image.dispose();
    }
  }

  @override
  Future<Uint8List?> preview(EditorController c, AssetImages images) =>
      previewWithBackdrops(c, images, null);

  @override
  Future<Uint8List?> previewWithBackdrops(
    EditorController c,
    AssetImages images,
    PageBackdrops? backdrops,
  ) async {
    final sheet = _firstSheet(c.document);
    if (sheet != null) return _sheetPreview(c, sheet, images, backdrops);
    final bounds = c.scene.boundsOf(c.pageId);
    if (bounds.isEmpty) return null;
    final framed = bounds.inflate(rasterContentMargin);
    final longest = framed.width > framed.height ? framed.width : framed.height;
    final ratio = longest <= 0
        ? 1.0
        : (previewMaxSide / longest).clamp(0.05, 2.0);
    try {
      final page = c.document.node(c.pageId);
      return await _png(
        await renderPageToImage(
          c.scene,
          c.pageId,
          area: framed,
          pixelRatio: ratio,
          background: page is PageNode
              ? page.background ?? ColorValue.white
              : ColorValue.white,
          images: images,
          text: _measurer(c),
        ),
      );
    } on Object {
      return null;
    }
  }

  static PageNode? _firstSheet(Document doc) {
    for (final page in doc.pages) {
      if (doc.isHidden(page.id)) continue;
      return page.paperSize == null ? null : page;
    }
    return null;
  }

  Future<Uint8List?> _sheetPreview(
    EditorController c,
    PageNode sheet,
    AssetImages images,
    PageBackdrops? backdrops,
  ) async {
    final size = sheet.paperSize!;
    final longest = math.max(size.x, size.y);
    final ratio = longest <= 0
        ? 1.0
        : (previewMaxSide / longest).clamp(0.05, 2.0);
    try {
      return await _png(
        await renderPageToImage(
          c.scene,
          sheet.id,
          pixelRatio: ratio,
          images: images,
          text: _measurer(c),
          backdrops: backdrops,
        ),
      );
    } on Object {
      return null;
    }
  }

  @override
  Future<Uint8List?> selectionPng(
    EditorController c,
    List<NodeId> ids,
    AssetImages images,
  ) async {
    if (ids.isEmpty) return null;
    final area = c.scene.boundsOfAll(ids)?.inflate(16);
    if (area == null || area.isEmpty) return null;
    final longest = (area.width > area.height ? area.width : area.height) * 2;
    final ratio = longest > copyMaxSide ? 2 * copyMaxSide / longest : 2.0;
    try {
      return await _png(
        await renderPageToImage(
          c.scene,
          c.pageId,
          area: area,
          pixelRatio: ratio,
          only: ids,
          images: images,
          text: _measurer(c),
        ),
      );
    } on Object {
      return null;
    }
  }

  @override
  Future<Uint8List?> pagePng(
    EditorController c,
    AssetImages images, {
    PageBackdrops? backdrops,
  }) async {
    final page = c.document.node(c.pageId);
    return _png(
      await renderPageToImage(
        c.scene,
        c.pageId,
        background: page is PageNode
            ? page.background ?? ColorValue.white
            : ColorValue.white,
        images: images,
        text: _measurer(c),
        backdrops: backdrops,
      ),
    );
  }

  @override
  Future<Uint8List?> contentPng(EditorController c, AssetImages images) async {
    final doc = c.document;
    final page = doc.node(c.pageId);
    final ids = [for (final n in doc.childrenOf(c.pageId)) n.id];
    if (ids.isEmpty || c.scene.boundsOfAll(ids) == null) return null;
    try {
      return await _png(
        await renderPageToImage(
          c.scene,
          c.pageId,
          area: page is PageNode ? page.paperRect : null,
          background: page is PageNode
              ? page.background ?? ColorValue.white
              : ColorValue.white,
          only: ids,
          images: images,
          text: _measurer(c),
        ),
      );
    } on Object {
      return null;
    }
  }

  @override
  Future<Uint8List> pageSvg(
    EditorController c,
    Map<String, AssetBlob> assets, {
    Map<BackdropRef, Uint8List> backdrops = const {},
    bool carry = false,
  }) async {
    final svg = SvgExporter.export(
      c.scene,
      c.pageId,
      assets: assets,
      backdrops: backdrops,
      fonts: await fonts(),
      carry: carry,
    );
    return Uint8List.fromList(utf8.encode(svg));
  }

  @override
  Future<Uint8List> documentPdf(
    EditorController c,
    Map<String, AssetBlob> assets,
  ) async => PdfExporter.export(c.scene, assets: assets, fonts: await fonts());

  @override
  Future<Uint8List> documentPdfWithBackdrops(
    EditorController c,
    Map<String, AssetBlob> assets,
    Map<BackdropRef, Uint8List> backdrops, {
    Map<BackdropRef, List<BackdropWord>> words = const {},
  }) async => PdfExporter.export(
    c.scene,
    assets: assets,
    backdrops: backdrops,
    backdropWords: words,
    fonts: await fonts(),
  );
}
