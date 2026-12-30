library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';

ui.Path toUiPath(
  PathData path, {
  ui.PathFillType fillType = ui.PathFillType.nonZero,
}) {
  final out = ui.Path()..fillType = fillType;
  for (final c in path.commands) {
    switch (c) {
      case MoveTo(:final p):
        out.moveTo(p.x, p.y);
      case LineTo(:final p):
        out.lineTo(p.x, p.y);
      case QuadTo(c: final k, :final p):
        out.quadraticBezierTo(k.x, k.y, p.x, p.y);
      case CubicTo(:final c1, :final c2, :final p):
        out.cubicTo(c1.x, c1.y, c2.x, c2.y, p.x, p.y);
      case ClosePath():
        out.close();
    }
  }
  return out;
}

ui.Color toUiColor(ColorValue color) => ui.Color(color.argb);

ui.Color toUiColorWithOpacity(ColorValue color, double opacity) {
  if (opacity >= 1) return ui.Color(color.argb);
  final o = opacity.isNaN ? 0.0 : opacity.clamp(0.0, 1.0);
  final a = ((color.argb >>> 24) * o).round();
  return ui.Color((a << 24) | (color.argb & 0x00FFFFFF));
}

ColorValue fromUiColor(ui.Color color) => ColorValue(color.toARGB32());

Float64List toMatrix4Storage(Affine2 m) {
  final s = Float64List(16);
  writeMatrix4Storage(m, s);
  return s;
}

void writeMatrix4Storage(Affine2 m, Float64List out) {
  out
    ..[0] = m.a
    ..[1] = m.b
    ..[2] = 0
    ..[3] = 0
    ..[4] = m.c
    ..[5] = m.d
    ..[6] = 0
    ..[7] = 0
    ..[8] = 0
    ..[9] = 0
    ..[10] = 1
    ..[11] = 0
    ..[12] = m.tx
    ..[13] = m.ty
    ..[14] = 0
    ..[15] = 1;
}

Affine2 fromMatrix4Storage(Float64List storage) => Affine2(
  storage[0],
  storage[1],
  storage[4],
  storage[5],
  storage[12],
  storage[13],
);

ui.Rect toUiRect(Rect2 r) => ui.Rect.fromLTRB(r.left, r.top, r.right, r.bottom);

Rect2 fromUiRect(ui.Rect r) => Rect2.fromLTRB(r.left, r.top, r.right, r.bottom);

ui.Offset toUiOffset(Vec2 v) => ui.Offset(v.x, v.y);

Vec2 fromUiOffset(ui.Offset o) => Vec2(o.dx, o.dy);
