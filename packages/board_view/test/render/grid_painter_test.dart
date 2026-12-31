import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_view/src/render/grid_painter.dart';
import 'package:board_view/src/render/view_transform.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_support.dart';

const int black = 0xFF000000;

Future<Pixels> paintGrid(GridPainter grid, {double size = 100}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawRect(
      ui.Rect.fromLTWH(0, 0, size, size),
      ui.Paint()..color = const ui.Color(0xFFFFFFFF),
    );
  grid.paint(canvas, ui.Size(size, size));
  final picture = recorder.endRecording();
  final image = await picture.toImage(size.toInt(), size.toInt());
  picture.dispose();
  final px = await Pixels.of(image);
  image.dispose();
  return px;
}

bool inked(int c) => ((c >> 16) & 0xFF) < 250;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('lines fall on whole pixels at the page spacing', () async {
    final px = await paintGrid(
      GridPainter(
        view: ValueNotifier(ViewTransform.identity),
        kind: GridKind.lines,
        color: const ui.Color(black),
        majorColor: const ui.Color(black),
      ),
    );
    expect(px.at(20, 50), black, reason: hex(px.at(20, 50)));
    expect(px.at(19, 50), 0xFFFFFFFF);
    expect(px.at(21, 50), 0xFFFFFFFF);
    expect(px.at(50, 40), black);
    expect(px.at(50, 50), 0xFFFFFFFF);
  });

  test('every fifth line is a major line', () async {
    final px = await paintGrid(
      GridPainter(
        view: ValueNotifier(ViewTransform.identity),
        kind: GridKind.lines,
        spacing: 10,
        color: const ui.Color(0x40000000),
        majorColor: const ui.Color(black),
      ),
    );
    expect(px.at(50, 3), black);
    expect(px.at(30, 3), isNot(black));
    expect(inked(px.at(30, 3)), isTrue);
  });

  test('the grid moves with the view', () async {
    final px = await paintGrid(
      GridPainter(
        view: ValueNotifier(const ViewTransform(origin: Vec2(5, 0))),
        kind: GridKind.lines,
        color: const ui.Color(black),
        majorColor: const ui.Color(black),
      ),
    );
    expect(px.at(15, 50), black);
    expect(px.at(20, 50), 0xFFFFFFFF);
  });

  test('dots sit on the crossings', () async {
    final px = await paintGrid(
      GridPainter(
        view: ValueNotifier(ViewTransform.identity),
        color: const ui.Color(black),
        majorColor: const ui.Color(black),
      ),
    );
    expect(inked(px.at(20, 20)), isTrue);
    expect(inked(px.at(30, 30)), isFalse);
    expect(inked(px.at(20, 30)), isFalse);
  });

  test('zooming out doubles the spacing and fades the finest level', () async {
    Future<int> columns(double zoom) async {
      final px = await paintGrid(
        GridPainter(
          view: ValueNotifier(ViewTransform(zoom: zoom)),
          kind: GridKind.lines,
          color: const ui.Color(black),
          majorColor: const ui.Color(black),
        ),
      );
      return px.count(0, 50, 100, 51, inked);
    }

    expect(await columns(1), 5);
    final far = await columns(0.15);
    expect(far, lessThanOrEqualTo(100 ~/ 6 + 1));
    expect(far, greaterThan(5));
  });

  test('none draws nothing', () async {
    final px = await paintGrid(
      GridPainter(
        view: ValueNotifier(ViewTransform.identity),
        kind: GridKind.none,
      ),
    );
    expect(px.count(0, 0, 100, 100, inked), 0);
  });

  test('repaints when the view changes', () {
    final view = ValueNotifier(ViewTransform.identity);
    final grid = GridPainter(view: view);
    var n = 0;
    grid.addListener(() => n++);
    view.value = const ViewTransform(zoom: 2);
    expect(n, 1);
    expect(grid.shouldRepaint(GridPainter(view: view)), isFalse);
    expect(grid.shouldRepaint(GridPainter(view: view, spacing: 10)), isTrue);
  });

  test('a zoomed-out page draws its dots in small batches, none missing', () {
    final canvas = _DotCanvas();
    GridPainter(
      view: ValueNotifier(const ViewTransform(zoom: 0.4)),
    ).paint(canvas, const ui.Size(1920, 1080));
    expect(canvas.dots.length, 241 * 136);
    expect(canvas.dots.toSet().length, canvas.dots.length);
    expect(canvas.largest, lessThanOrEqualTo(GridPainter.maxDotsPerCall));
  });
}

final class _DotCanvas implements ui.Canvas {
  final List<(double, double)> dots = [];
  int largest = 0;

  @override
  void drawRawPoints(
    ui.PointMode pointMode,
    Float32List points,
    ui.Paint paint,
  ) {
    largest = math.max(largest, points.length ~/ 2);
    for (var i = 0; i < points.length; i += 2) {
      dots.add((points[i], points[i + 1]));
    }
  }

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}
