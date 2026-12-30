import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart' hide RichText;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../render/test_support.dart';
import 'canvas_rig.dart';

void main() {
  setUpAll(loadBoardFontsForTest);

  late EditorController c;
  setUp(() => c = newController());
  tearDown(() => c.dispose());

  NodeId rect(Vec2 center, {double w = 100, double h = 60}) =>
      c.insertShape('basic.rect', center: center, w: w, h: h, select: false);

  ShapeNode shape(NodeId id) => c.document.node(id)! as ShapeNode;

  testWidgets('the canvas reports its size to the editor', (tester) async {
    await pumpBoard(tester, c);
    expect(c.viewportSize, const Vec2(800, 600));
  });

  testWidgets('a canvas closed before it ever moved closes cleanly', (
    tester,
  ) async {
    await pumpBoard(tester, c);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('a mouse drag moves a shape, as one undo step', (tester) async {
    await pumpBoard(tester, c);
    final id = rect(const Vec2(200, 200));
    final before = shape(id);
    final label = c.history.undoLabel;
    await PointerScript(
      tester,
    ).drag(const Offset(200, 200), const Offset(300, 250));
    await tester.pump();
    final after = shape(id);
    expect(after.x - before.x, closeTo(100, 1e-9));
    expect(after.y - before.y, closeTo(50, 1e-9));
    expect(c.selection.ids, [id]);
    expect(c.history.undoLabel, isNot(label));
    c.undo();
    expect(shape(id).x, before.x);
  });

  testWidgets('the wheel pans; Shift + wheel pans sideways', (tester) async {
    await pumpBoard(tester, c);
    final p = PointerScript(tester);
    await p.send(
      const PointerScrollEvent(
        position: Offset(400, 300),
        scrollDelta: Offset(0, 120),
      ),
    );
    expect(c.camera.origin, const Vec2(0, 120));
    expect(c.camera.zoom, 1);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await p.send(
      const PointerScrollEvent(
        position: Offset(400, 300),
        scrollDelta: Offset(0, 50),
      ),
    );
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(c.camera.origin, const Vec2(50, 120));
  });

  testWidgets('primary + wheel zooms about the cursor', (tester) async {
    await pumpBoard(tester, c);
    const cursor = Offset(300, 200);
    final under = c.camera.toPage(const Vec2(300, 200));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await PointerScript(tester).send(
      const PointerScrollEvent(position: cursor, scrollDelta: Offset(0, -120)),
    );
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    expect(c.camera.zoom, closeTo(math.exp(120 / 300), 1e-9));
    final after = c.camera.toPage(const Vec2(300, 200));
    expect(after.x, closeTo(under.x, 1e-9));
    expect(after.y, closeTo(under.y, 1e-9));
  });

  testWidgets('a trackpad pinch zooms about its focus and a trackpad pan '
      'pans', (tester) async {
    await pumpBoard(tester, c);
    const focus = Offset(400, 300);
    final under = c.camera.toPage(const Vec2(400, 300));
    final p = PointerScript(tester);
    const id = 7;
    await p.send(const PointerPanZoomStartEvent(pointer: id, position: focus));
    await p.send(
      const PointerPanZoomUpdateEvent(pointer: id, position: focus, scale: 1.5),
    );
    await p.send(
      const PointerPanZoomUpdateEvent(pointer: id, position: focus, scale: 2),
    );
    await p.send(const PointerPanZoomEndEvent(pointer: id, position: focus));
    expect(c.camera.zoom, closeTo(2, 1e-9));
    final after = c.camera.toPage(const Vec2(400, 300));
    expect(after.x, closeTo(under.x, 1e-9));
    expect(after.y, closeTo(under.y, 1e-9));

    final origin = c.camera.origin;
    await p.send(const PointerPanZoomStartEvent(pointer: 8, position: focus));
    await p.send(
      const PointerPanZoomUpdateEvent(
        pointer: 8,
        position: focus,
        pan: Offset(40, -20),
      ),
    );
    await p.send(const PointerPanZoomEndEvent(pointer: 8, position: focus));
    expect(c.camera.origin.x, closeTo(origin.x - 20, 1e-9));
    expect(c.camera.origin.y, closeTo(origin.y + 10, 1e-9));
  });

  testWidgets('a trackpad pan does not jump when the canvas is not at the '
      "window's corner", (tester) async {
    await pumpBoard(
      tester,
      c,
      wrap: (board) => Padding(
        padding: const EdgeInsets.only(left: 233, top: 82),
        child: board,
      ),
    );
    final origin = c.camera.origin;
    final p = PointerScript(tester);
    const at = Offset(500, 400);
    await p.send(const PointerPanZoomStartEvent(pointer: 9, position: at));
    await p.send(
      const PointerPanZoomUpdateEvent(
        pointer: 9,
        position: at,
        pan: Offset(3, -4),
      ),
    );
    expect(c.camera.origin.x, closeTo(origin.x - 3, 1e-9));
    expect(c.camera.origin.y, closeTo(origin.y + 4, 1e-9));
    await p.send(
      const PointerPanZoomUpdateEvent(
        pointer: 9,
        position: at,
        pan: Offset(10, -20),
      ),
    );
    await p.send(const PointerPanZoomEndEvent(pointer: 9, position: at));
    expect(c.camera.origin.x, closeTo(origin.x - 10, 1e-9));
    expect(c.camera.origin.y, closeTo(origin.y + 20, 1e-9));
  });

  testWidgets('two fingers pinch-zoom the canvas', (tester) async {
    await pumpBoard(tester, c);
    final p = PointerScript(tester);
    const touch = PointerDeviceKind.touch;
    final a = p.newPointer(), b = p.newPointer();
    await p.down(a, const Offset(300, 300), kind: touch);
    await p.down(b, const Offset(500, 300), kind: touch);
    await p.move(a, const Offset(200, 300), kind: touch);
    await p.move(b, const Offset(600, 300), kind: touch);
    await p.up(a, const Offset(200, 300), kind: touch);
    await p.up(b, const Offset(600, 300), kind: touch);
    expect(c.camera.zoom, greaterThan(1.5));
    expect(c.document.allNodes.whereType<ShapeNode>(), isEmpty);
  });

  testWidgets('a stylus draws with pressure while a hand rests (pen-only '
      'drawing)', (tester) async {
    await pumpBoard(tester, c);
    c.setTool('pen');
    final p = PointerScript(tester);
    const stylus = PointerDeviceKind.stylus, touch = PointerDeviceKind.touch;
    final pen = p.newPointer(), finger = p.newPointer();

    await p.down(
      pen,
      const Offset(100, 100),
      kind: stylus,
      pressure: 0.2,
      pressureMin: 0,
      pressureMax: 1,
    );
    await p.down(finger, const Offset(600, 400), kind: touch);
    await p.move(
      pen,
      const Offset(140, 110),
      kind: stylus,
      pressure: 0.5,
      pressureMin: 0,
      pressureMax: 1,
    );
    await p.move(finger, const Offset(630, 400), kind: touch);
    await p.move(
      pen,
      const Offset(180, 130),
      kind: stylus,
      pressure: 0.9,
      pressureMin: 0,
      pressureMax: 1,
    );
    final live = c.toolOverlay.liveStroke;
    expect(live, isNotNull);
    expect(live!.samples.map((s) => s.pressure), [0.2, 0.5, 0.9]);
    await tester.pump();
    expect(paintsOf(tester, BoardLayer.ink), greaterThan(0));

    await p.up(finger, const Offset(630, 400), kind: touch);
    await p.up(pen, const Offset(180, 130), kind: stylus);
    expect(c.camera.origin, Vec2.zero);
    final ink = c.document.allNodes.whereType<InkNode>().toList();
    expect(ink, hasLength(1));
    expect(ink.single.samples.map((s) => s.pressure), [0.2, 0.5, 0.9]);
    expect(c.toolOverlay.liveStroke, isNull);
  });

  testWidgets('a secondary click asks for a context menu at the pointer', (
    tester,
  ) async {
    final requests = <(ContextMenuRequest, Offset)>[];
    await pumpBoard(tester, c, onContextMenu: (r, at) => requests.add((r, at)));
    final id = rect(const Vec2(200, 200));
    final p = PointerScript(tester);
    final right = p.newPointer();
    await p.down(right, const Offset(210, 205), buttons: kSecondaryMouseButton);
    await p.up(right, const Offset(210, 205));
    await tester.pump();
    expect(requests, hasLength(1));
    expect(requests.single.$1.target, id);
    expect(requests.single.$2, const Offset(210, 205));
    expect(c.selection.ids, [id]);
  });

  testWidgets('a press on the canvas takes the keyboard focus back', (
    tester,
  ) async {
    final panel = FocusNode();
    addTearDown(panel.dispose);
    await pumpBoard(
      tester,
      c,
      wrap: (board) => Column(
        children: [
          Focus(focusNode: panel, child: const SizedBox(height: 10)),
          Expanded(child: board),
        ],
      ),
    );
    panel.requestFocus();
    await tester.pump();
    expect(panel.hasFocus, isTrue);
    await PointerScript(tester).click(const Offset(400, 300));
    await tester.pump();
    expect(panel.hasFocus, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
    expect(c.toolId, 'pen');
  });

  testWidgets('the scene layer does not repaint while only the overlay '
      'changes', (tester) async {
    await pumpBoard(tester, c);
    final id = rect(const Vec2(200, 200));
    await tester.pump();
    final scene0 = paintsOf(tester, BoardLayer.scene);
    final overlay0 = paintsOf(tester, BoardLayer.overlay);
    final grid0 = paintsOf(tester, BoardLayer.grid);
    expect(scene0, greaterThan(0));

    final p = PointerScript(tester);
    await p.hover(const Offset(500, 500));
    await tester.pump();
    await p.hover(const Offset(200, 200));
    await tester.pump();
    expect(c.hovered, id);
    c.select([id]);
    await tester.pump();
    c.clearSelection();
    await tester.pump();

    expect(paintsOf(tester, BoardLayer.scene), scene0);
    expect(paintsOf(tester, BoardLayer.grid), grid0);
    expect(paintsOf(tester, BoardLayer.overlay), greaterThan(overlay0 + 2));

    c.select([id]);
    c.moveSelectionBy(const Vec2(5, 0));
    await tester.pump();
    expect(paintsOf(tester, BoardLayer.scene), scene0 + 1);
  });

  testWidgets('a picture shows as soon as it is decoded, with nothing else '
      'moving', (tester) async {
    final png = (await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      ui.Canvas(
        recorder,
      ).drawColor(const ui.Color(0xFF2050F0), ui.BlendMode.src);
      final image = await recorder.endRecording().toImage(8, 8);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return data!.buffer.asUint8List();
    }))!;
    final images = MemoryAssetImages({'pic': png});
    addTearDown(images.dispose);
    c.insertImage('pic', center: const Vec2(200, 200), width: 80, height: 80);
    await pumpBoard(tester, c, assetImages: images);
    expect(images.stateOf('pic'), isA<AssetImageLoading>());
    final waiting = paintsOf(tester, BoardLayer.scene);

    await tester.runAsync(() => images.preload(['pic']));
    await tester.pump();
    expect(images.stateOf('pic'), isA<AssetImageReady>());
    expect(paintsOf(tester, BoardLayer.scene), waiting + 1);

    await tester.pump();
    expect(paintsOf(tester, BoardLayer.scene), waiting + 1);
  });

  testWidgets('the camera repaints grid, scene and overlay but builds no '
      'widget', (tester) async {
    await pumpBoard(tester, c);
    rect(const Vec2(200, 200));
    await tester.pump();
    final scene0 = paintsOf(tester, BoardLayer.scene);
    final element = tester.element(
      find.byKey(const ValueKey(BoardLayer.scene)),
    );
    final widgetBefore = element.widget;
    c.camera = c.camera.panBy(const Vec2(10, 0));
    await tester.pump();
    expect(paintsOf(tester, BoardLayer.scene), scene0 + 1);
    expect(identical(element.widget, widgetBefore), isTrue);
  });

  testWidgets('handles keep their screen size at every zoom', (tester) async {
    const marker = ui.Color(0xFF00FF00);
    await pumpBoard(tester, c, theme: const BoardViewTheme(handleFill: marker));
    final id = rect(const Vec2(200, 150));
    c.select([id]);

    Future<int> markerPixelsAround(Offset at) async {
      await tester.pump();
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey(BoardLayer.overlay)),
      );
      final px = (await tester.runAsync(() async {
        final image = await boundary.toImage();
        final pixels = await Pixels.of(image);
        image.dispose();
        return pixels;
      }))!;
      final x = at.dx.round(), y = at.dy.round();
      return px.count(x - 7, y - 7, x + 8, y + 8, (argb) => argb == 0xFF00FF00);
    }

    final counts = <int>[];
    for (final zoom in [0.5, 1.0, 3.0]) {
      c.camera = Camera(origin: const Vec2(100, 100), zoom: zoom);
      final se = c.overlay.handles.firstWhere(
        (h) => h.kind == HandleKind.resizeSE,
      );
      counts.add(await markerPixelsAround(screenOf(c, se.position)));
    }
    for (final n in counts) {
      expect(n, inInclusiveRange(40, 100));
    }
    expect(
      counts.reduce(math.max) - counts.reduce(math.min),
      lessThanOrEqualTo(4),
      reason: '$counts',
    );
  });

  testWidgets('letters that arrive late are measured and drawn again', (
    tester,
  ) async {
    final c = newController();
    addTearDown(c.dispose);
    await pumpBoard(tester, c);
    final id = c.insertShape(
      'basic.rect',
      props: {K.text: RichText.plain('Hi').toJson()},
    );
    await tester.pump();
    final before = c.scene.textLayout(c.document.node(id)! as ShapeNode);
    await PaintingBinding.instance.handleSystemMessage(const {
      'type': 'fontsChange',
    });
    await tester.pump();
    final after = c.scene.textLayout(c.document.node(id)! as ShapeNode);
    expect(after, isNot(same(before)));
    expect(tester.takeException(), isNull);
  });
}
