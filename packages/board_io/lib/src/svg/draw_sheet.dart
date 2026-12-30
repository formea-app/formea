library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';

import '../container/board_file.dart';
import '../outside/sniff/sniff_image.dart';
import 'draw_ops.dart';
import 'draw_paint.dart';
import 'export_options.dart';

List<DrawOp> sheetPaperOps(
  PageNode page,
  Map<BackdropRef, Uint8List> backdrops, {
  Map<BackdropRef, (AssetBlob, int, int)?>? pictures,
  Map<BackdropRef, List<BackdropWord>> words = const {},
}) {
  final paper = page.paperRect;
  if (paper == null) return const [];
  final colour = page.background ?? ColorValue.white;
  final ops = <DrawOp>[FillOp(PathData.rect(paper), ArtColor(colour))];
  final asset = page.paperAsset;
  if (asset != null) {
    final ref = BackdropRef(asset, page.paperAssetPage);
    final memo = pictures ?? <BackdropRef, (AssetBlob, int, int)?>{};
    final picture = memo.putIfAbsent(ref, () => _picture(backdrops[ref]));
    if (picture != null) {
      final (blob, w, h) = picture;
      ops.add(
        ImageOp(
          dst: _contained(w.toDouble(), h.toDouble(), paper),
          crop: ImageNode.fullCrop,
          asset: blob,
          words: words[ref] ?? const [],
        ),
      );
    }
    return ops;
  }
  final template = PaperTemplates.resolve(page.paper);
  if (template == null) return ops;
  final details = template.build(
    PaperContext(paper.width, paper.height, background: colour),
  );
  for (final d in details) {
    ops.addAll(artDetailOps(d));
  }
  return ops;
}

(AssetBlob, int, int)? _picture(Uint8List? bytes) {
  if (bytes == null) return null;
  final sniffed = sniffImage(bytes);
  final w = sniffed?.width, h = sniffed?.height;
  if (sniffed == null || w == null || h == null || w <= 0 || h <= 0) {
    return null;
  }
  final mime = sniffed.type.mime;
  if (mime != 'image/png' && mime != 'image/jpeg') return null;
  final turned = sniffed.orientation >= 5 && sniffed.orientation <= 8;
  return (
    AssetBlob.fromBytes(bytes, mime: mime),
    turned ? h : w,
    turned ? w : h,
  );
}

Rect2 _contained(double w, double h, Rect2 box) {
  final s = math.min(box.width / w, box.height / h);
  final dw = w * s, dh = h * s;
  return Rect2.fromLTWH(
    box.left + (box.width - dw) / 2,
    box.top + (box.height - dh) / 2,
    dw,
    dh,
  );
}
