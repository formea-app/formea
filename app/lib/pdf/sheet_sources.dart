library;

import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';

import '../platform/image_normalizer.dart';
import 'backdrop_sources.dart';
import 'pdf_engine.dart';
import 'pdf_import.dart';

typedef FileSheets = ({List<SheetToInsert> sheets, StoredAsset asset});

Future<FileSheets> pdfFileSheets(
  Uint8List bytes, {
  required PdfEngine engine,
  String? name,
}) async {
  final pages = await pdfSheets(bytes, engine: engine);
  final id = assetIdOf(bytes);
  return (
    sheets: [
      for (final (i, p) in pages.indexed)
        SheetToInsert(
          size: p.size,
          asset: id,
          assetPage: i,
          data: outlineData(p.outline),
        ),
    ],
    asset: StoredAsset(id: id, bytes: bytes, mime: pdfMimeType, name: name),
  );
}

Future<FileSheets?> pictureFileSheets(
  Uint8List bytes, {
  required ImageNormalizer normalizer,
  required double width,
  String? name,
}) async {
  var data = bytes;
  if (needsNormalizing(data)) {
    final n = await normalizer.normalize(data);
    if (n == null) return null;
    data = n.bytes;
  }
  final sniffed = sniffImage(data);
  final w = sniffed?.width ?? 0, h = sniffed?.height ?? 0;
  if (sniffed == null || !sniffed.isStorable || w <= 0 || h <= 0) return null;
  final ratio = sniffed.swapsSides ? w / h : h / w;
  final id = assetIdOf(data);
  return (
    sheets: [
      SheetToInsert(
        size: Vec2(width, (width * ratio).clamp(1.0, maxSheetSide)),
        asset: id,
      ),
    ],
    asset: StoredAsset(
      id: id,
      bytes: data,
      mime: sniffed.type.mime,
      name: name,
    ),
  );
}
