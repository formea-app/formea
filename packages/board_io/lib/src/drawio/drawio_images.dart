library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:board_core/board_core.dart';

import '../container/board_file.dart';
import 'drawio_context.dart';
import 'drawio_labels.dart';
import 'drawio_model.dart';
import 'drawio_style.dart';
import 'drawio_vertices.dart';
import 'export/drawio_looks.dart';
import 'import_warning.dart';

({String kind, Map<String, Object?> props}) imageNode(
  PageContext ctx,
  RawCell c,
  DrawioStyle s,
  CellBox box,
  NodeId id, {
  required bool hidden,
}) {
  final src = s['image'] ?? '';
  final blob = src.startsWith('data:') ? _embedded(ctx, c, src) : null;
  if (blob == null) {
    final props = shapeProps(ctx, c, s, 'rectangle', box, id, hidden: hidden);
    if (src.startsWith('data:')) return (kind: NodeKind.shape, props: props);
    ctx.warn(ImportWarningKind.externalImage, detail: src, cellId: c.id);
    return (kind: NodeKind.shape, props: props);
  }
  final rotation = normalizeDegrees(s.number('rotation') ?? 0);
  final flipH = s.flag('flipH'), flipV = s.flag('flipV');
  final toPage = Affine2.forBox(
    x: box.x,
    y: box.y,
    w: box.w,
    h: box.h,
    rotationDegrees: rotation,
    flipH: flipH,
    flipV: flipV,
  );
  ctx.placed[c.id] = Placed(
    node: id,
    drawioToPage: toPage,
    drawioW: box.w,
    drawioH: box.h,
    ourToPage: toPage,
    ourW: box.w,
    ourH: box.h,
    bindable: true,
  );
  final label = cellText(ctx, c, s);
  if (!label.isEmpty) {
    final vis = visualOf(ctx, c, s, 'image');
    ctx.attach(
      id,
      labelProps(s, vis, label, box, rotation: rotation, hidden: hidden),
    );
  }
  final alt = label.plainText;
  final opacity = s.number('opacity');
  return (
    kind: NodeKind.image,
    props: ImageNode.createProps(
      hidden: hidden,
      locked: s.flag('locked'),
      link: ctx.linkOf(c),
      data: ctx.dataOf(c),
      x: box.x,
      y: box.y,
      w: box.w,
      h: box.h,
      rotation: rotation,
      flipH: flipH,
      flipV: flipV,
      opacity: opacity == null ? 1 : (opacity / 100).clamp(0.0, 1.0),
      asset: blob.id,
      alt: alt.isEmpty ? null : alt,
    ),
  );
}

List<Map<String, Object?>> inkIn(DrawioStyle s, CellBox box) {
  final raw = s[formeaInkKey];
  if (raw == null) return const [];
  final Object? list;
  try {
    list = jsonDecode(utf8.decode(base64.decode(base64.normalize(raw))));
  } on FormatException {
    return const [];
  }
  if (list is! List<Object?>) return const [];
  final size = ownMeasures(s[formeaInkSizeKey]);
  double scale(double now, double? before) =>
      before == null || before <= 0 || now <= 0 ? 1 : now / before;
  final sx = scale(box.w, size['w']), sy = scale(box.h, size['h']);
  final turn = s.number('rotation') ?? 0;
  final middle = Vec2(box.x + box.w / 2, box.y + box.h / 2);
  return [
    for (final e in list)
      if (e is Map<String, Object?>)
        if (Node.decode(NodeId.root, NodeKind.ink, Props(e))
            case final InkNode n when n.samples.isNotEmpty)
          () {
            final w = n.w * sx, h = n.h * sy;
            final straight =
                Vec2(box.x + n.x * sx + w / 2, box.y + n.y * sy + h / 2) -
                middle;
            final c = middle + straight.rotatedRadians(turn * math.pi / 180);
            return {
              ...n.props.toJson(),
              K.x: jsonNum(roundCoord(c.x - w / 2)),
              K.y: jsonNum(roundCoord(c.y - h / 2)),
              K.w: jsonNum(w),
              K.h: jsonNum(h),
              K.bw: jsonNum(n.bw),
              K.bh: jsonNum(n.bh),
              if (turn != 0) K.rot: normalizeDegrees(n.rotation + turn),
            };
          }(),
  ];
}

const Set<String> _imageMimes = {
  'image/png',
  'image/jpeg',
  'image/jpg',
  'image/gif',
  'image/webp',
  'image/bmp',
  'image/svg+xml',
};

AssetBlob? _embedded(PageContext ctx, RawCell c, String src) {
  void fail(String why) =>
      ctx.warn(ImportWarningKind.unreadableImage, detail: why, cellId: c.id);
  final comma = src.indexOf(',');
  if (comma < 0) {
    fail('malformed');
    return null;
  }
  final header = src.substring(5, comma).toLowerCase();
  var mime = header.split(';').first.trim();
  if (mime == 'image/jpg') mime = 'image/jpeg';
  if (!_imageMimes.contains(mime)) {
    fail(mime);
    return null;
  }
  final payload = src.substring(comma + 1);
  if (payload.length > DrawioImageLimits.maxImageBytes * 4 ~/ 3 + 4) {
    fail('too large');
    return null;
  }
  Uint8List? bytes;
  try {
    bytes = base64.decode(base64.normalize(payload.trim()));
  } on FormatException {
    bytes = null;
  }
  if (bytes == null && mime == 'image/svg+xml') {
    try {
      bytes = utf8.encode(Uri.decodeComponent(payload));
    } catch (_) {
      bytes = null;
    }
  }
  if (bytes == null) {
    fail('malformed');
    return null;
  }
  final state = ctx.state;
  final blob = AssetBlob.fromBytes(bytes, mime: mime);
  if (!state.assets.containsKey(blob.id)) {
    if (state.imageBytes + bytes.length > DrawioImageLimits.maxTotalBytes) {
      fail('too large');
      return null;
    }
    state.imageBytes += bytes.length;
    state.assets[blob.id] = blob;
  }
  return blob;
}
