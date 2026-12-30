import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_view/src/render/convert.dart';
import 'package:board_view/src/render/view_transform.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('colours round-trip and opacity scales alpha', () {
    for (final argb in [0xFF000000, 0x80FF8040, 0x00000000, 0xFFFFFFFF]) {
      expect(fromUiColor(toUiColor(ColorValue(argb))).argb, argb);
    }
    expect(
      toUiColorWithOpacity(const ColorValue(0xFF102030), 0.5).toARGB32() >> 24,
      closeTo(128, 1),
    );
  });

  test('matrices round-trip and transform points like Affine2', () {
    const m = Affine2(0.5, -0.8, 0.8, 0.5, 12, -7);
    final back = fromMatrix4Storage(toMatrix4Storage(m));
    expect(
      [back.a, back.b, back.c, back.d, back.tx, back.ty],
      [m.a, m.b, m.c, m.d, m.tx, m.ty],
    );

    final s = toMatrix4Storage(m);
    const p = Vec2(3, 4);
    final x = s[0] * p.x + s[4] * p.y + s[12];
    final y = s[1] * p.x + s[5] * p.y + s[13];
    final q = m.apply(p);
    expect(x, closeTo(q.x, 1e-12));
    expect(y, closeTo(q.y, 1e-12));
  });

  test('rects and offsets round-trip', () {
    const r = Rect2.fromLTRB(-1, 2, 30.5, 40);
    expect(fromUiRect(toUiRect(r)), r);
    expect(fromUiOffset(toUiOffset(const Vec2(1.5, -2))), const Vec2(1.5, -2));
  });

  test('paths keep their geometry and fill rule', () {
    final data = PathData.build((b) {
      b
        ..moveTo(0, 0)
        ..lineTo(10, 0)
        ..cubicTo(15, 0, 15, 10, 10, 10)
        ..quadTo(5, 15, 0, 10)
        ..close();
    });
    final path = toUiPath(data, fillType: ui.PathFillType.evenOdd);
    expect(path.fillType, ui.PathFillType.evenOdd);
    expect(path.contains(const ui.Offset(5, 5)), isTrue);
    expect(path.contains(const ui.Offset(13.5, 5)), isTrue);
    expect(path.contains(const ui.Offset(14, 5)), isFalse);
    expect(path.contains(const ui.Offset(5, 12.25)), isTrue);
    expect(path.contains(const ui.Offset(5, 12.75)), isFalse);
    final length = path.computeMetrics().fold<double>(
      0,
      (s, m) => s + m.length,
    );
    expect(length, greaterThan(30));
  });

  test('view transform maps page and screen both ways', () {
    const v = ViewTransform(origin: Vec2(100, 50), zoom: 2);
    expect(v.toScreen(const Vec2(110, 60)), const ui.Offset(20, 20));
    expect(v.toPage(const ui.Offset(20, 20)), const Vec2(110, 60));
    expect(
      v.visibleRect(const ui.Size(200, 100)),
      const Rect2.fromLTRB(100, 50, 200, 100),
    );
    final z = v.zoomedAt(const Vec2(110, 60), 4);
    expect(z.zoom, 4);
    expect(z.toPage(const ui.Offset(20, 20)), const Vec2(110, 60));
    expect(v.pannedBy(const ui.Offset(10, 0)).origin, const Vec2(95, 50));
  });
}
