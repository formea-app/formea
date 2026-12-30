import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_view/src/render/paint_context.dart';
import 'package:board_view/src/render/picture_cache.dart';
import 'package:board_view/src/render/scene_painter.dart';
import 'package:board_view/src/render/view_transform.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_support.dart';

const int red = 0xFFFF0000;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBoardFontsForTest);

  late TestBoard b;
  late NodePictureCache cache;
  late ValueNotifier<ViewTransform> view;
  late ValueNotifier<NodeId?> suppressed;
  late ScenePainter painter;

  setUp(() {
    b = TestBoard();
    cache = NodePictureCache(b.scene, context: PaintContext(text: b.measurer));
    view = ValueNotifier(ViewTransform.identity);
    suppressed = ValueNotifier(null);
    painter = ScenePainter(
      scene: b.scene,
      page: b.page,
      view: view,
      cache: cache,
      textSuppressed: suppressed,
    );
  });
  tearDown(() {
    cache.dispose();
    view.dispose();
    suppressed.dispose();
  });

  Future<Pixels> frame() async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder)
      ..drawRect(
        const ui.Rect.fromLTWH(0, 0, 100, 100),
        ui.Paint()..color = const ui.Color(0xFFFFFFFF),
      );
    painter.paint(canvas, const ui.Size(100, 100));
    final picture = recorder.endRecording();
    final image = await picture.toImage(100, 100);
    picture.dispose();
    final px = await Pixels.of(image);
    image.dispose();
    return px;
  }

  NodeId square(double side, {String text = ''}) => b.shape(
    ShapeNode.createProps(
      w: side,
      h: side,
      fill: const SolidFill(ColorValue(red)),
      stroke: StrokeSpec.none,
      text: RichText.plain(text),
      textStyle: const TextStyleSpec(fontSize: 12),
    ),
  );

  test('full detail draws the cached picture under the view', () async {
    square(40);
    view.value = const ViewTransform(origin: Vec2(-20, -20), zoom: 1.5);
    final px = await frame();
    expect(px.near(60, 60, red), isTrue);
    expect(px.near(25, 25, 0xFFFFFFFF), isTrue);
    expect(cache.length, 1);
    expect(cache.recordings, 1);
  });

  test(
    'a node a few pixels wide is a flat rectangle, with no picture',
    () async {
      square(40);
      view.value = const ViewTransform(zoom: 0.05);
      final px = await frame();
      expect(px.near(0, 0, red), isTrue, reason: hex(px.at(0, 0)));
      expect(cache.length, 0);
      expect(cache.recordings, 0);
    },
  );

  test('a node under half a pixel is skipped', () async {
    square(40);
    view.value = const ViewTransform(zoom: 0.01);
    final px = await frame();
    expect(px.count(0, 0, 4, 4, (c) => c != 0xFFFFFFFF), 0);
    expect(cache.length, 0);
  });

  test('text too small to read is left out', () async {
    final id = square(100, text: 'label');
    view.value = const ViewTransform(zoom: 0.15);
    await frame();
    expect(cache.recordings, 1);
    final e = cache.entryFor(b.node(id))!;
    e.picture(withText: false);
    expect(cache.recordings, 1);
    e.picture();
    expect(cache.recordings, 2);
  });

  test('the node being edited is drawn without its text', () async {
    final id = square(80, text: 'label');
    suppressed.value = id;
    await frame();
    final e = cache.entryFor(b.node(id))!;
    e.picture(withText: false);
    expect(cache.recordings, 1);
  });

  test('nodes outside the view are not recorded', () async {
    square(40);
    view.value = const ViewTransform(origin: Vec2(500, 500));
    await frame();
    expect(cache.length, 0);
  });

  test('repaints on view, document and suppression changes', () {
    final changes = SceneChanges(b.scene);
    final p = ScenePainter(
      scene: b.scene,
      page: b.page,
      view: view,
      cache: cache,
      changes: changes,
    );
    var count = 0;
    void listener() => count++;
    p.addListener(listener);
    view.value = const ViewTransform(zoom: 2);
    square(10);
    expect(count, 2);
    p.removeListener(listener);
    changes.dispose();

    var editing = 0;
    painter.addListener(() => editing++);
    suppressed.value = const NodeId('t1');
    expect(editing, 1);

    expect(painter.shouldRepaint(painter), isFalse);
    expect(p.shouldRepaint(painter), isTrue);
  });
}
