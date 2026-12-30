library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:pdf/pdf.dart';

import '../container/board_file.dart';
import '../svg/draw_ops.dart';
import '../svg/draw_page.dart';
import '../svg/draw_style.dart';
import '../svg/export_options.dart';
import 'pdf_fonts.dart';
import 'pdf_output.dart';
import 'pdf_painter.dart';

final class PdfPaper {
  const PdfPaper(this.width, this.height, {this.margin = 36});

  static const PdfPaper a4 = PdfPaper(595.28, 841.89);

  static const PdfPaper a3 = PdfPaper(841.89, 1190.55);

  static const PdfPaper letter = PdfPaper(612, 792);

  static const PdfPaper legal = PdfPaper(612, 1008);

  final double width;

  final double height;

  final double margin;

  PdfPaper get landscape => PdfPaper(height, width, margin: margin);
}

abstract final class PdfExporter {
  static Future<Uint8List> export(
    SceneGeometry scene, {
    Iterable<ExportRegion>? regions,
    PdfPaper? paper,
    bool background = true,
    double margin = exportContentMargin,
    List<ExportFont> fonts = const [],
    Map<String, AssetBlob> assets = const {},
    Map<BackdropRef, Uint8List> backdrops = const {},
    Map<BackdropRef, List<BackdropWord>> backdropWords = const {},
    ExportMetadata metadata = ExportMetadata.none,
  }) {
    final doc = scene.document;
    final chosen =
        regions?.toList() ??
        [
          for (final p in doc.pages)
            if (!doc.isHidden(p.id)) ExportRegion(p.id),
        ];
    final pdf = ReproduciblePdfDocument();
    final book = PdfFontBook(pdf, fonts);
    final images = <String, PdfImage?>{};
    final pictures = <BackdropRef, (AssetBlob, int, int)?>{};
    final sheets = <NodeId, PdfPage>{};
    for (final region in chosen) {
      final drawn = buildDrawPage(
        scene,
        region,
        margin: margin,
        background: background,
        assets: assets,
        backdrops: backdrops,
        pictures: pictures,
        backdropWords: backdropWords,
      );
      final sheet = _page(pdf, book, images, drawn, paper, metadata);
      sheets.putIfAbsent(region.page, () => sheet);
    }
    if (chosen.isEmpty) {
      PdfPage(pdf, pageFormat: const PdfPageFormat(1, 1));
    }
    _outline(pdf, doc, sheets);
    return finishPdf(pdf);
  }

  static void _outline(
    PdfDocument pdf,
    Document doc,
    Map<NodeId, PdfPage> sheets,
  ) {
    if (sheets.length < 2) return;
    final under = [pdf.outline];
    for (final e in documentOutline(doc, names: true)) {
      final sheet = sheets[e.page];
      if (sheet == null) continue;
      final depth = math.min(e.depth, under.length - 1);
      final entry = PdfOutline(pdf, title: e.title, dest: sheet);
      under[depth].add(entry);
      under
        ..length = depth + 1
        ..add(entry);
    }
  }

  static PdfPage _page(
    PdfDocument pdf,
    PdfFontBook fonts,
    Map<String, PdfImage?> images,
    DrawPage drawn,
    PdfPaper? paper,
    ExportMetadata metadata,
  ) {
    final area = drawn.area;
    final double sheetW, sheetH, scale, ox, oy;
    if (paper == null) {
      sheetW = area.width;
      sheetH = area.height;
      scale = 1;
      ox = 0;
      oy = 0;
    } else {
      sheetW = paper.width;
      sheetH = paper.height;
      final m = paper.margin.isFinite && paper.margin > 0 ? paper.margin : 0.0;
      final availW = math.max(1.0, sheetW - 2 * m);
      final availH = math.max(1.0, sheetH - 2 * m);
      scale = math.min(availW / area.width, availH / area.height);
      ox = (sheetW - area.width * scale) / 2;
      oy = (sheetH - area.height * scale) / 2;
    }
    final base = Affine2(
      scale,
      0,
      0,
      -scale,
      ox - scale * area.left,
      sheetH - oy + scale * area.top,
    );
    final page = PdfPage(pdf, pageFormat: PdfPageFormat(sheetW, sheetH));
    final g = page.getGraphics();
    final matrix = g.getTransform()
      ..setValues(
        base.a,
        base.b,
        0,
        0,
        base.c,
        base.d,
        0,
        0,
        0,
        0,
        1,
        0,
        base.tx,
        base.ty,
        0,
        1,
      );
    g
      ..saveContext()
      ..setTransform(matrix);
    g
      ..drawRect(area.left, area.top, area.width, area.height)
      ..clipPath();
    PdfPagePainter(
      document: pdf,
      graphics: g,
      fonts: fonts,
      images: images,
      base: base,
    ).paint(drawn);
    g.restoreContext();
    if (metadata.links) _links(pdf, page, drawn, base);
    return page;
  }

  static void _links(
    PdfDocument pdf,
    PdfPage page,
    DrawPage drawn,
    Affine2 base,
  ) {
    for (final n in drawn.nodes) {
      final link = n.node.link;
      if (link == null) continue;
      final b = n.bounds.intersection(drawn.area);
      if (b == null || b.isEmpty) continue;
      final r = base.applyToRect(b);
      PdfAnnot(
        page,
        PdfAnnotUrlLink(
          rect: PdfRect.fromLBRT(r.left, r.top, r.right, r.bottom),
          url: link,
          border: PdfBorder(pdf, 0),
        ),
      );
    }
  }
}
