import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

const double _rule = 25.5;

EditorController _notebook(Vec2 viewport) {
  final c = EditorController(
    document: notebookDocument(ids: SequentialIdGenerator()),
    shapes: StandardShapes.registry(),
    textMeasurer: FlutterTextMeasurer(),
    ids: SequentialIdGenerator(prefix: 'e'),
  )..viewportSize = viewport;
  final first = c.document.pages.first.id;
  c
    ..run('page.add')
    ..showPage(first);
  return c;
}

final class _Pen {
  _Pen(this.c);

  final EditorController c;
  int _time = 0;

  PointerInput _event(PointerPhase phase, Vec2 p, double pressure) =>
      PointerInput(
        pointer: 7,
        phase: phase,
        position: p,
        kind: PointerKind.stylus,
        buttons: kPrimaryButton,
        modifiers: Modifiers.none,
        clickCount: 1,
        pressure: pressure,
        hasPressure: true,
        timeMs: _time += 8,
      );

  void stroke(NodeId sheet, List<Vec2> points) {
    final offset = c.stripOffsetOf(sheet)!;
    final screen = [for (final p in points) c.camera.toScreen(offset + p)];
    c.pointer(_event(PointerPhase.down, screen.first, 0.45));
    for (var i = 1; i < screen.length; i++) {
      final t = i / screen.length;
      final pressure = 0.45 + 0.2 * math.sin(t * math.pi);
      c.pointer(_event(PointerPhase.move, screen[i], pressure));
    }
    c.pointer(_event(PointerPhase.up, screen.last, 0.4));
  }

  double word(
    NodeId sheet,
    double x,
    double baseline,
    int letters,
    math.Random rnd, {
    double scale = 1,
  }) {
    const steps = 12;
    final width = 8.5 * scale;
    final a = width / (2 * math.pi);
    final b = a * 1.35;
    final heights = [
      for (var i = 0; i < letters; i++)
        (rnd.nextDouble() < 0.22 ? 1.9 : 1.0) * 10 * scale,
    ];
    final points = <Vec2>[];
    for (var i = 0; i <= letters * steps; i++) {
      final t = i / steps * 2 * math.pi;
      final h = heights[math.min(i ~/ steps, letters - 1)];
      points.add(
        Vec2(
          x + a * t - b * math.sin(t),
          baseline - 2 - h * (1 - math.cos(t)) / 2,
        ),
      );
    }
    stroke(sheet, points);
    return x + letters * width;
  }

  void paragraph(
    NodeId sheet,
    double sheetWidth,
    int from,
    int to,
    math.Random rnd, {
    double headroom = 75.77,
  }) {
    for (var line = from; line <= to; line++) {
      final baseline = headroom + line * _rule;
      var x = line == from ? 64.0 : 40.0;
      final end = line == to ? sheetWidth * 0.55 : sheetWidth - 48;
      while (true) {
        final letters = 2 + rnd.nextInt(6);
        if (x + letters * 8.5 > end) break;
        x = word(sheet, x, baseline, letters, rnd) + 10;
      }
    }
  }

  void heading(NodeId sheet, double baseline, math.Random rnd) {
    var x = 40.0;
    for (final letters in const [5, 3, 6]) {
      x = word(sheet, x, baseline, letters, rnd, scale: 1.5) + 14;
    }
    stroke(sheet, [
      for (var i = 0; i <= 10; i++)
        Vec2(38 + (x - 38) * i / 10, baseline + 5 + math.sin(i * 0.7)),
    ]);
  }

  void sketch(NodeId sheet, Vec2 centre, double r) {
    stroke(sheet, [
      for (var i = 0; i <= 40; i++)
        centre +
            Vec2(
              r * math.cos(i / 40 * 2.1 * math.pi),
              r * 0.8 * math.sin(i / 40 * 2.1 * math.pi),
            ),
    ]);
    final tail = centre + Vec2(-r * 3, r * 0.2);
    final tip = centre + Vec2(-r * 1.1, 0);
    stroke(sheet, [tail, tip]);
    stroke(sheet, [tip + const Vec2(-8, -6), tip, tip + const Vec2(-8, 6)]);
  }
}

Future<void> _shoot(EditorController c, String file) async {
  final size = c.viewportSize;
  final view = ValueNotifier(
    ViewTransform(origin: c.camera.origin, zoom: c.camera.zoom),
  );
  final sheets = ValueNotifier(SheetStrip.of(c));
  final cache = NodePictureCache(c.scene);
  final art = PaperArtCache();
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final screen = ui.Size(size.x, size.y);
  const theme = BoardViewTheme.standard;
  PaperPainter(
    document: c.document,
    sheets: sheets,
    view: view,
    art: art,
    desk: theme.desk,
    shadow: theme.sheetShadow,
    deskInk: theme.deskInk,
  ).paint(canvas, screen);
  ScenePainter(
    scene: c.scene,
    page: c.pageId,
    view: view,
    cache: cache,
    sheets: sheets,
  ).paint(canvas, screen);
  final image = await recorder.endRecording().toImage(
    size.x.round(),
    size.y.round(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  cache.dispose();
  art.dispose();
  view.dispose();
  sheets.dispose();
  File('build/previews/$file')
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('phone: two ruled sheets at the reading zoom', () async {
    final c = _notebook(const Vec2(390, 844));
    final [s1, s2] = [for (final p in c.document.pages) p.id];
    final w = defaultNotebookPaperSize.x;
    final rnd = math.Random(4);
    final pen = _Pen(c)
      ..heading(s1, 75.77 - 10, rnd)
      ..paragraph(s1, w, 1, 9, rnd)
      ..sketch(s1, Vec2(w * 0.62, 75.77 + 13 * _rule), 34)
      ..paragraph(s1, w, 16, 24, rnd);
    expect(c.pageId, s1);
    final before = c.camera.toScreen(c.stripOffsetOf(s2)!);
    pen
      ..heading(s2, 75.77 - 10, rnd)
      ..paragraph(s2, w, 1, 4, rnd);
    expect(c.pageId, s2);
    expect(c.camera.toScreen(Vec2.zero), before);
    expect(
      c.camera.toScreen(Vec2(0, defaultNotebookPaperSize.y)).y,
      greaterThan(844),
      reason: 'the second sheet is cut by the bottom edge',
    );
    await _shoot(c, 'strip_phone.png');
    expect(File('build/previews/strip_phone.png').existsSync(), isTrue);
  });

  test('tablet: the end of sheet 1 and the start of sheet 2', () async {
    final c = _notebook(const Vec2(1024, 768));
    final [s1, s2] = [for (final p in c.document.pages) p.id];
    final paper = defaultNotebookPaperSize;
    c.camera = Camera(
      origin: Vec2(c.camera.origin.x, paper.y - 560 / c.camera.zoom),
      zoom: c.camera.zoom,
    );
    final rnd = math.Random(9);
    _Pen(c)
      ..paragraph(s1, paper.x, 17, 22, rnd)
      ..sketch(s1, Vec2(paper.x * 0.62, 75.77 + 25 * _rule), 26)
      ..heading(s2, 75.77 - 10, rnd)
      ..paragraph(s2, paper.x, 1, 2, rnd);
    expect(c.pageId, s2);
    await _shoot(c, 'strip_tablet.png');
    expect(File('build/previews/strip_tablet.png').existsSync(), isTrue);
  });
}
