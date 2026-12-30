library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:image/image.dart' as img;

const Map<String, List<List<(double, double)>>> _letters = {
  'a': [
    [
      (0.9, 0.8),
      (0.6, 1.0),
      (0.25, 0.9),
      (0.1, 0.5),
      (0.25, 0.1),
      (0.6, 0.0),
      (0.9, 0.3),
      (0.9, 1.0),
      (0.9, 0.2),
      (1.05, 0.0),
    ],
  ],
  'c': [
    [
      (0.9, 0.8),
      (0.6, 1.0),
      (0.25, 0.9),
      (0.1, 0.5),
      (0.25, 0.1),
      (0.6, 0.0),
      (0.95, 0.2),
    ],
  ],
  'd': [
    [
      (0.9, 0.8),
      (0.6, 1.0),
      (0.25, 0.9),
      (0.1, 0.5),
      (0.25, 0.1),
      (0.6, 0.0),
      (0.9, 0.3),
    ],
    [(0.9, 2.0), (0.9, 0.0)],
  ],
  'e': [
    [
      (0.15, 0.5),
      (0.9, 0.55),
      (0.8, 0.9),
      (0.5, 1.0),
      (0.2, 0.85),
      (0.1, 0.5),
      (0.25, 0.1),
      (0.6, 0.0),
      (0.95, 0.2),
    ],
  ],
  'h': [
    [(0.15, 2.0), (0.15, 0.0)],
    [(0.15, 0.7), (0.45, 1.0), (0.8, 0.9), (0.9, 0.5), (0.9, 0.0)],
  ],
  'i': [
    [(0.45, 1.0), (0.45, 0.0)],
    [(0.45, 1.45), (0.48, 1.52)],
  ],
  'l': [
    [(0.4, 2.0), (0.4, 0.2), (0.6, 0.0)],
  ],
  'm': [
    [(0.1, 1.0), (0.1, 0.0)],
    [(0.1, 0.7), (0.35, 1.0), (0.6, 0.8), (0.6, 0.0)],
    [(0.6, 0.7), (0.85, 1.0), (1.1, 0.8), (1.1, 0.0)],
  ],
  'n': [
    [(0.15, 1.0), (0.15, 0.0)],
    [(0.15, 0.7), (0.45, 1.0), (0.8, 0.9), (0.9, 0.5), (0.9, 0.0)],
  ],
  'o': [
    [
      (0.5, 1.0),
      (0.2, 0.85),
      (0.1, 0.5),
      (0.25, 0.1),
      (0.5, 0.0),
      (0.8, 0.15),
      (0.9, 0.5),
      (0.8, 0.85),
      (0.5, 1.0),
    ],
  ],
  'p': [
    [(0.15, 1.0), (0.15, -0.9)],
    [
      (0.15, 0.8),
      (0.5, 1.0),
      (0.85, 0.8),
      (0.9, 0.5),
      (0.8, 0.15),
      (0.5, 0.0),
      (0.15, 0.2),
    ],
  ],
  'r': [
    [(0.2, 1.0), (0.2, 0.0)],
    [(0.2, 0.6), (0.45, 0.95), (0.8, 0.95)],
  ],
  's': [
    [
      (0.85, 0.85),
      (0.5, 1.0),
      (0.2, 0.8),
      (0.5, 0.5),
      (0.8, 0.25),
      (0.5, 0.0),
      (0.15, 0.15),
    ],
  ],
  't': [
    [(0.4, 1.7), (0.4, 0.2), (0.6, 0.0)],
    [(0.1, 1.0), (0.8, 1.0)],
  ],
  'u': [
    [
      (0.15, 1.0),
      (0.15, 0.3),
      (0.35, 0.0),
      (0.65, 0.1),
      (0.85, 0.5),
      (0.85, 1.0),
      (0.85, 0.0),
    ],
  ],
};

List<Vec2> _smooth(List<Vec2> p) {
  if (p.length < 3) return p;
  final out = <Vec2>[p.first];
  for (var i = 0; i + 1 < p.length; i++) {
    final a = p[i], b = p[i + 1];
    out
      ..add(Vec2(a.x * 0.75 + b.x * 0.25, a.y * 0.75 + b.y * 0.25))
      ..add(Vec2(a.x * 0.25 + b.x * 0.75, a.y * 0.25 + b.y * 0.75));
  }
  return out..add(p.last);
}

List<List<Vec2>> handwritingStrokes(
  String text, {
  required double x,
  required double baseline,
  required double xHeight,
  int seed = 7,
}) {
  final random = math.Random(seed);
  final width = xHeight * 0.95;
  final strokes = <List<Vec2>>[];
  var pen = x;
  for (final ch in text.split('')) {
    final letter = _letters[ch];
    if (letter == null) {
      pen += width * 0.8;
      continue;
    }
    final lift = (random.nextDouble() - 0.5) * xHeight * 0.12;
    for (final stroke in letter) {
      var points = [
        for (final (u, v) in stroke)
          Vec2(
            pen + u * width + v * xHeight * 0.18,
            baseline - v * xHeight + lift,
          ),
      ];
      points = _smooth(_smooth(points));
      strokes.add([
        for (final p in points)
          Vec2(
            p.x + (random.nextDouble() - 0.5) * xHeight * 0.05,
            p.y + (random.nextDouble() - 0.5) * xHeight * 0.05,
          ),
      ]);
    }
    pen += width * (ch == 'm' ? 1.45 : 1.2);
  }
  return strokes;
}

Op inkOp(
  EditorController c,
  NodeId layer,
  NodeId id,
  String order,
  List<Vec2> points, {
  InkBrush brush = InkBrush.pen,
  ColorValue color = ColorValue.ink,
  double size = 2.2,
}) {
  final r = Rect2.fromPoints(points);
  final w = math.max(r.width, 1.0), h = math.max(r.height, 1.0);
  final left = r.center.x - w / 2, top = r.center.y - h / 2;
  return CreateOp(
    id,
    NodeKind.ink,
    Props(
      InkNode.createProps(
        parent: layer,
        order: order,
        x: left,
        y: top,
        w: w,
        h: h,
        brush: brush,
        color: color,
        size: size,
        samples: [for (final p in points) InkSample(p.x - left, p.y - top)],
      ),
    ),
  );
}

Uint8List photoJpeg({String caption = 'TOTAL 42.50'}) {
  const w = 640, h = 420;
  final image = img.Image(width: w, height: h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final t = y / h;
      image.setPixelRgb(
        x,
        y,
        (90 + 120 * t).round(),
        (150 + 70 * t).round(),
        (230 - 40 * t).round(),
      );
    }
  }
  img.fillCircle(
    image,
    x: 520,
    y: 90,
    radius: 46,
    color: img.ColorRgb8(250, 214, 80),
  );
  img.fillRect(
    image,
    x1: 0,
    y1: 300,
    x2: w,
    y2: h,
    color: img.ColorRgb8(70, 140, 80),
  );
  img.fillRect(
    image,
    x1: 60,
    y1: 150,
    x2: 440,
    y2: 260,
    color: img.ColorRgb8(250, 250, 245),
  );
  img.drawString(
    image,
    caption,
    font: img.arial48,
    x: 80,
    y: 180,
    color: img.ColorRgb8(20, 20, 20),
  );
  return img.encodeJpg(image, quality: 88);
}

typedef HandwrittenPage = ({
  Uint8List bytes,
  List<String> lines,
  Rect2 photo,
  List<NodeId> ink,
  NodeId image,
});

HandwrittenPage handwrittenNotebook({String title = 'Notas a mano'}) {
  final document = notebookDocument(title: title, paper: 'ruled.wide');
  final c = EditorController(
    document: document,
    shapes: StandardShapes.registry(),
  )..viewportSize = const Vec2(1280, 800);
  final ops = <Op>[];
  final layer = c.ensureLayer(ops);
  final taken = <NodeId>{};
  NodeId fresh() {
    final id = c.newId(exclude: taken);
    taken.add(id);
    return id;
  }

  var order = document.orderAtEnd(layer);
  String next() {
    final o = order;
    order = FractionalIndex.between(order, null);
    return o;
  }

  const lines = ['comprar leche', 'reunion el lunes', 'pedir cita al medico'];
  final ink = <NodeId>[];
  for (final (i, line) in lines.indexed) {
    final strokes = handwritingStrokes(
      line,
      x: 70,
      baseline: 130.0 + i * 62,
      xHeight: 17,
      seed: 11 + i,
    );
    for (final stroke in strokes) {
      final id = fresh();
      ink.add(id);
      ops.add(inkOp(c, layer, id, next(), stroke));
    }
  }
  final marker = fresh();
  ink.add(marker);
  ops.add(
    inkOp(
      c,
      layer,
      marker,
      next(),
      const [Vec2(64, 122), Vec2(180, 120), Vec2(300, 123)],
      brush: InkBrush.highlighter,
      color: const ColorValue(0xFFFFE066),
      size: 22,
    ),
  );
  final jpeg = photoJpeg();
  final blob = AssetBlob.fromBytes(jpeg, mime: 'image/jpeg', name: 'foto.jpg');
  const photo = Rect2.fromLTWH(70, 330, 320, 210);
  final image = fresh();
  ops.add(
    CreateOp(
      image,
      NodeKind.image,
      Props(
        ImageNode.createProps(
          parent: layer,
          order: next(),
          x: photo.left,
          y: photo.top,
          w: photo.width,
          h: photo.height,
          asset: blob.id,
          alt: 'photo of the receipt',
        ),
      ),
    ),
  );
  c.apply(ops, label: 'Write by hand');
  final bytes = BoardCodec.encode(
    document,
    assets: {blob.id: blob},
    modifiedAt: DateTime.utc(2026, 1, 1),
    generator: 'test',
  );
  c.dispose();
  return (bytes: bytes, lines: lines, photo: photo, ink: ink, image: image);
}
