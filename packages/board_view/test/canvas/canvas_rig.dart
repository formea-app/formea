library;

import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart'
    hide kMiddleButton, kPrimaryButton, kSecondaryButton;
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const EditorSettings quietSettings = EditorSettings(
  showGrid: false,
  centerGuides: false,
  edgeGuides: false,
  spacingGuides: false,
  sizeGuides: false,
);

EditorController newController({
  ShapeRegistry? shapes,
  EditorSettings settings = quietSettings,
}) => EditorController(
  document: Document.blank(ids: SequentialIdGenerator()),
  shapes: shapes ?? StandardShapes.registry(),
  textMeasurer: FlutterTextMeasurer(),
  ids: SequentialIdGenerator(prefix: 'e'),
  settings: settings,
);

Future<void> pumpBoard(
  WidgetTester tester,
  EditorController c, {
  BoardViewTheme theme = BoardViewTheme.standard,
  BoardContextMenuCallback? onContextMenu,
  BoardQuickInsertCallback? onQuickInsert,
  double obscuredBottom = 0,
  AssetImages? assetImages,
  Widget Function(Widget board)? wrap,
}) async {
  tester.view
    ..physicalSize = const ui.Size(800, 600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final board = BoardView(
    controller: c,
    theme: theme,
    onContextMenu: onContextMenu,
    onQuickInsert: onQuickInsert,
    obscuredBottom: obscuredBottom,
    assetImages: assetImages,
  );
  await tester.pumpWidget(
    MaterialApp(home: wrap == null ? board : wrap(board)),
  );
  await tester.pump();
}

final class PointerScript {
  PointerScript(this.tester);

  final WidgetTester tester;

  int _ms = 1000;
  int _next = 1;

  void wait(int ms) => _ms += ms;

  Duration _tick() => Duration(milliseconds: _ms += 16);

  int newPointer() => _next++;

  Future<void> send(PointerEvent event) async {
    await tester.sendEventToBinding(event);
  }

  Future<void> down(
    int pointer,
    Offset at, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
    int buttons = kPrimaryButton,
    double pressure = 1,
    double pressureMin = 1,
    double pressureMax = 1,
  }) => send(
    PointerDownEvent(
      pointer: pointer,
      kind: kind,
      position: at,
      buttons: buttons,
      pressure: pressure,
      pressureMin: pressureMin,
      pressureMax: pressureMax,
      timeStamp: _tick(),
    ),
  );

  Future<void> move(
    int pointer,
    Offset at, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
    int buttons = kPrimaryButton,
    double pressure = 1,
    double pressureMin = 1,
    double pressureMax = 1,
  }) => send(
    PointerMoveEvent(
      pointer: pointer,
      kind: kind,
      position: at,
      buttons: buttons,
      pressure: pressure,
      pressureMin: pressureMin,
      pressureMax: pressureMax,
      timeStamp: _tick(),
    ),
  );

  Future<void> up(
    int pointer,
    Offset at, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
  }) => send(
    PointerUpEvent(
      pointer: pointer,
      kind: kind,
      position: at,
      timeStamp: _tick(),
    ),
  );

  Future<void> hover(Offset at) => send(
    PointerHoverEvent(
      kind: PointerDeviceKind.mouse,
      position: at,
      timeStamp: _tick(),
    ),
  );

  Future<void> click(Offset at) async {
    final p = newPointer();
    await down(p, at);
    await up(p, at);
  }

  Future<void> doubleClick(Offset at) async {
    await click(at);
    wait(60);
    await click(at);
  }

  Future<void> drag(Offset from, Offset to, {int steps = 6}) async {
    final p = newPointer();
    await down(p, from);
    for (var i = 1; i <= steps; i++) {
      await move(p, Offset.lerp(from, to, i / steps)!);
    }
    await up(p, to);
  }
}

Offset screenOf(EditorController c, Vec2 p) {
  final s = c.camera.toScreen(p);
  return Offset(s.x, s.y);
}

int paintsOf(WidgetTester tester, BoardLayer layer) {
  final paint = tester.renderObject<RenderCustomPaint>(
    find.descendant(
      of: find.byKey(ValueKey(layer)),
      matching: find.byType(CustomPaint),
    ),
  );
  return (paint.painter! as LayerPainter).paints;
}
