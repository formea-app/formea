library;

import 'dart:typed_data';

import 'package:board_core/board_core.dart';

import '../carry/carried_page.dart';
import '../container/board_file.dart';
import '../drawio/drawio_replaced.dart';
import 'draw_page.dart';
import 'draw_style.dart';
import 'export_options.dart';
import 'svg_writer.dart';

abstract final class SvgExporter {
  static String export(
    SceneGeometry scene,
    NodeId page, {
    Rect2? area,
    Iterable<NodeId>? only,
    bool background = true,
    Map<String, AssetBlob> assets = const {},
    Map<BackdropRef, Uint8List> backdrops = const {},
    List<ExportFont> fonts = const [],
    ExportMetadata metadata = ExportMetadata.none,
    double margin = exportContentMargin,
    bool carry = false,
    String idPrefix = 'board',
  }) {
    if (carry && (area != null || only != null)) {
      throw ArgumentError('only a whole page carries its document');
    }
    if (metadata.data || metadata.names) scene = sceneWithoutReplaced(scene);
    final drawn = buildDrawPage(
      scene,
      ExportRegion(page, area: area, only: only),
      margin: margin,
      background: background,
      assets: assets,
      backdrops: backdrops,
    );
    return SvgWriter(
      metadata: metadata,
      fonts: fonts,
      idPrefix: idPrefix,
    ).write(
      drawn,
      document: carry
          ? carriedPage(
              scene,
              page,
              assets: assets,
              backdrops: backdrops,
              without: drawn.embeddedAssets,
            )
          : null,
    );
  }
}
