library;

import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';

import 'backdrop_sources.dart';
import 'pdf_engine.dart';

const int maxImportPdfBytes = 256 << 20;

const int maxImportPdfPages = 2000;

const double maxSheetSide = 14400;

final class PdfImport {
  const PdfImport(this.document, this.asset);

  final Document document;

  final AssetBlob asset;
}

Future<PdfImport> importPdf(
  Uint8List bytes, {
  required PdfEngine engine,
  String? title,
  String? fileName,
  String Function(int number)? pageName,
  String layerName = 'Layer 1',
  IdGenerator? ids,
}) async {
  final sheets = await pdfSheets(bytes, engine: engine);
  final asset = AssetBlob.fromBytes(bytes, mime: pdfMimeType, name: fileName);
  final gen = ids ?? RandomIdGenerator();
  final used = <NodeId>{NodeId.root};
  NodeId fresh() {
    var id = gen.next();
    while (!used.add(id)) {
      id = gen.next();
    }
    return id;
  }

  final grid = GridKind.fromId(ProfileSpec.notebook.pageDefaults[K.grid]);
  final nodes = <Node>[
    DocNode(
      NodeId.root,
      Props(DocNode.createProps(title: title, profile: BoardProfile.notebook)),
    ),
  ];
  String? order;
  for (var i = 0; i < sheets.length; i++) {
    order = FractionalIndex.between(order, null);
    final pageId = fresh();
    nodes
      ..add(
        PageNode(
          pageId,
          Props(
            PageNode.createProps(
              order: order,
              name: pageName?.call(i + 1) ?? 'Page ${i + 1}',
              grid: grid,
              paperSize: sheets[i].size,
              paperAsset: asset.id,
              paperAssetPage: i,
              data: outlineData(sheets[i].outline),
            ),
          ),
        ),
      )
      ..add(
        LayerNode(
          fresh(),
          Props(
            LayerNode.createProps(
              parent: pageId,
              order: FractionalIndex.between(null, null),
              name: layerName,
            ),
          ),
        ),
      );
  }
  return PdfImport(Document.fromNodes(nodes, ids: gen), asset);
}

typedef PdfSheet = ({Vec2 size, String? outline});

Map<String, String>? outlineData(String? outline) =>
    outline == null ? null : {pageOutlineKey: outline};

Future<List<PdfSheet>> pdfSheets(
  Uint8List bytes, {
  required PdfEngine engine,
}) async {
  if (bytes.length > maxImportPdfBytes) {
    throw PdfOpenException(PdfProblem.tooLarge, '${bytes.length} bytes');
  }
  if (!looksLikePdf(bytes)) {
    throw const PdfOpenException(PdfProblem.broken, 'no %PDF- header');
  }
  final file = await engine.open(bytes);
  try {
    final n = file.pageCount;
    if (n <= 0) throw const PdfOpenException(PdfProblem.broken, 'no pages');
    if (n > maxImportPdfPages) {
      throw PdfOpenException(PdfProblem.tooLarge, '$n pages');
    }
    final entries = <int, List<OutlineEntry>>{};
    for (final e in await file.outline()) {
      (entries[e.page] ??= []).add((title: e.title, depth: e.depth));
    }
    return [
      for (var i = 0; i < n; i++)
        (
          size: _sheetSize(file.pageSize(i)),
          outline: encodePageOutline(entries[i] ?? const []),
        ),
    ];
  } on PdfOpenException {
    rethrow;
  } on Object catch (e) {
    throw PdfOpenException(PdfProblem.broken, '$e');
  } finally {
    try {
      await file.close();
    } on Object {}
  }
}

Vec2 _sheetSize(PdfPageSize s) {
  double side(double v) => v.clamp(1.0, maxSheetSide);
  final ok =
      s.width.isFinite && s.height.isFinite && s.width > 0 && s.height > 0;
  return ok ? Vec2(side(s.width), side(s.height)) : defaultNotebookPaperSize;
}
