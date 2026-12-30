import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart'
    hide kMiddleButton, kPrimaryButton, kSecondaryButton;
import 'package:board_shapes/board_shapes.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'canvas_rig.dart';

CustomPainter? bottomLayer(WidgetTester tester) {
  final boundary = find.byKey(const ValueKey(BoardLayer.grid));
  final paint = tester.widget<CustomPaint>(
    find.descendant(of: boundary, matching: find.byType(CustomPaint)).first,
  );
  final p = paint.painter;
  return p is LayerPainter ? p.inner : p;
}

void main() {
  testWidgets('a notebook shows paper in place of the grid', (tester) async {
    final c = EditorController(
      document: notebookDocument(ids: SequentialIdGenerator()),
      shapes: StandardShapes.registry(),
      textMeasurer: FlutterTextMeasurer(),
      ids: SequentialIdGenerator(prefix: 'e'),
      settings: quietSettings,
    );
    await pumpBoard(tester, c);
    expect(bottomLayer(tester), isA<PaperPainter>());
    expect(c.camera.zoom, closeTo((800 - 32) / 595.28, 1e-9));
    expect(c.camera.toScreen(Vec2.zero).y, closeTo(16, 1e-9));
  });

  testWidgets('a board keeps its grid layer', (tester) async {
    final c = newController();
    await pumpBoard(tester, c);
    expect(bottomLayer(tester), isA<GridPainter>());
    expect(c.strip, isNull);
  });

  testWidgets('a stroke drawn on the second sheet lands on it', (tester) async {
    final c = EditorController(
      document: notebookDocument(
        size: const Vec2(400, 300),
        ids: SequentialIdGenerator(),
      ),
      shapes: StandardShapes.registry(),
      textMeasurer: FlutterTextMeasurer(),
      ids: SequentialIdGenerator(prefix: 'e'),
      settings: quietSettings,
    );
    await pumpBoard(tester, c);
    c
      ..run('page.add')
      ..showPage(c.document.pages.first.id)
      ..camera = Camera(origin: const Vec2(-200, 100), zoom: c.camera.zoom);
    await tester.pump();
    final second = c.document.pages[1].id;
    final at = c.camera.toScreen(c.stripOffsetOf(second)! + const Vec2(50, 40));
    final script = PointerScript(tester);
    await script.drag(Offset(at.x, at.y), Offset(at.x + 60, at.y + 20));
    await tester.pump();
    expect(c.pageId, second);
    final ink = c.document.allNodes.whereType<InkNode>().single;
    expect(c.document.pageOf(ink.id)!.id, second);
    final b = c.scene.boundsOf(ink.id);
    expect(b.left, closeTo(50, 4));
    expect(b.top, closeTo(40, 4));
  });
}
