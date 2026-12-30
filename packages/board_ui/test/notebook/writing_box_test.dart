import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart'
    hide kPrimaryButton, kSecondaryButton;
import 'package:board_ui/board_ui.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';
import 'notebook_rig.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

Future<EditorController> _open(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  String paper = 'ruled.wide',
}) async {
  setSurface(tester, size);
  final c = notebookController(paper: paper);
  await tester.pumpWidget(
    host(
      BoardWorkspace(
        controller: c,
        canvas: BoardView(controller: c),
        initialDensity: BoardDensity.touch,
        phoneCornerAbove: const SizedBox(
          key: ValueKey('feedback'),
          width: 44,
          height: 44,
        ),
      ),
    ),
  );
  c
    ..zoomTo(0.6)
    ..run('tool.pen');
  await tester.pumpAndSettle();
  toggleWritingBox(c);
  await tester.pumpAndSettle();
  return c;
}

WritingTarget _target(WidgetTester tester) =>
    tester.widget<WritingBox>(find.byType(WritingBox)).target;

List<InkNode> _ink(EditorController c) => c.document
    .childrenOf(c.pageId)
    .expand((l) {
      return c.document.childrenOf(l.id);
    })
    .whereType<InkNode>()
    .toList();

Future<void> _draw(WidgetTester tester, Offset from, Offset to) async {
  final area = tester.getRect(_key('writing:area'));
  Offset at(Offset f) =>
      area.topLeft + Offset(f.dx * area.width, f.dy * area.height);
  final g = await tester.startGesture(at(from));
  for (var i = 1; i <= 8; i++) {
    await g.moveTo(at(Offset.lerp(from, to, i / 8)!));
  }
  await g.up();
  await tester.pump();
}

void main() {
  testWidgets('what is written in the box lands in the strip of the page it '
      'shows', (tester) async {
    final c = await _open(tester);
    final strip = _target(tester).strip;
    expect(_target(tester).value.zoom, greaterThan(2 * c.camera.zoom));

    await _draw(tester, const Offset(0.1, 0.3), const Offset(0.5, 0.7));
    final ink = _ink(c).single;
    final box = c.scene.boundsOf(ink.id);
    expect(box.left, closeTo(strip.left + 0.1 * strip.width, 2));
    expect(box.right, closeTo(strip.left + 0.5 * strip.width, 2));
    expect(box.top, closeTo(strip.top + 0.3 * strip.height, 2));
    expect(box.bottom, closeTo(strip.top + 0.7 * strip.height, 2));

    c.undo();
    expect(_ink(c), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the box is there with the pen or the eraser only, and leaves '
      'when it is closed', (tester) async {
    final c = await _open(tester);
    c.setTool('eraser');
    await tester.pumpAndSettle();
    expect(find.byType(WritingBox), findsOneWidget);
    c.setTool('select');
    await tester.pumpAndSettle();
    expect(find.byType(WritingBox), findsNothing);
    c.setTool('pen');
    await tester.pumpAndSettle();
    await tester.tap(_key('writing:close'));
    await tester.pumpAndSettle();
    expect(find.byType(WritingBox), findsNothing);
    expect(find.byType(WritingFrame), findsNothing);
    expect(c.settings.writingBox, isFalse);
  });

  testWidgets('it sits on the lines of the paper and goes from one to the '
      'next', (tester) async {
    final c = await _open(tester);
    final target = _target(tester);
    const rule = 25.5;
    final first = target.strip;
    expect(first.height, closeTo(rule * WritingTarget.linesTall, 0.01));
    await tester.tap(_key('writing:forward'));
    await tester.pumpAndSettle();
    expect(target.strip.left, greaterThan(first.left));
    await tester.tap(_key('writing:nextLine'));
    await tester.pumpAndSettle();
    expect(target.strip.left, first.left);
    expect(target.strip.top, closeTo(first.top + rule, 0.01));
    await tester.tap(_key('writing:previousLine'));
    await tester.pumpAndSettle();
    expect(target.strip.top, closeTo(first.top, 0.01));
    for (var i = 0; i < 60; i++) {
      target.nextLine();
    }
    await tester.pumpAndSettle();
    final sheet = currentPage(c).paperSize!;
    expect(target.strip.bottom, lessThanOrEqualTo(sheet.y + 0.01));
    expect(c.pageId, c.document.pages.first.id);
  });

  testWidgets('lifting near the end takes the strip ahead, after a rest', (
    tester,
  ) async {
    await _open(tester);
    final target = _target(tester);
    final before = target.strip;
    await _draw(tester, const Offset(0.1, 0.5), const Offset(0.4, 0.5));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(target.strip, before);

    await _draw(tester, const Offset(0.6, 0.5), const Offset(0.9, 0.5));
    expect(target.strip, before);
    await tester.pump(const Duration(milliseconds: 300));
    await _draw(tester, const Offset(0.5, 0.2), const Offset(0.52, 0.2));
    await tester.pump(const Duration(milliseconds: 300));
    expect(target.strip, before);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(
      target.strip.left,
      closeTo(before.left + before.width * WritingTarget.aheadBy, 0.01),
    );
    expect(target.strip.top, before.top);
  });

  testWidgets('dragging the frame takes the box elsewhere without drawing', (
    tester,
  ) async {
    final c = await _open(tester);
    final target = _target(tester);
    final before = target.strip;
    await tester.drag(_key('writing:grip'), const Offset(60, -90));
    await tester.pumpAndSettle();
    expect(target.strip.left, greaterThan(before.left + 20));
    expect(target.strip.top, lessThan(before.top - 60));
    expect((before.top - target.strip.top) / 25.5 % 1, closeTo(0, 0.01));
    expect(_ink(c), isEmpty);
  });

  testWidgets('a second contact is the hand that rests', (tester) async {
    final c = await _open(tester);
    final area = tester.getRect(_key('writing:area'));
    final pen = await tester.startGesture(
      area.centerLeft + const Offset(40, 0),
    );
    final palm = await tester.startGesture(
      area.bottomRight - const Offset(20, 5),
    );
    await pen.moveBy(const Offset(60, 10));
    await palm.moveBy(const Offset(-30, 0));
    await palm.up();
    await pen.moveBy(const Offset(20, -10));
    await pen.up();
    await tester.pumpAndSettle();
    expect(_ink(c), hasLength(1));
  });

  testWidgets('with a stylus around, a finger in the box draws nothing', (
    tester,
  ) async {
    final c = await _open(tester);
    c.updateSettings(
      (s) => s.copyWith(penOnlyDrawing: true, fingerDraws: false),
    );
    await tester.pumpAndSettle();
    await _draw(tester, const Offset(0.2, 0.5), const Offset(0.5, 0.5));
    expect(_ink(c), isEmpty);
  });

  for (final size in const [Size(320, 568), Size(390, 844)]) {
    testWidgets('on ${size.width.toInt()} px the strip stays in sight and '
        'nothing is covered', (tester) async {
      final c = await _open(tester, size: size);
      final target = _target(tester);
      for (var i = 0; i < 12; i++) {
        target.nextLine();
        await tester.pumpAndSettle();
        final top = c.camera.toScreen(target.strip.topLeft).y;
        final bottom = c.camera.toScreen(target.strip.bottomRight).y;
        expect(top, greaterThanOrEqualTo(c.stripInsets.top - 0.5));
        expect(
          bottom,
          lessThanOrEqualTo(size.height - c.stripInsets.bottom + 0.5),
        );
      }
      final box = tester.getRect(_key('writing:box'));
      expect(box.left, greaterThanOrEqualTo(0));
      expect(box.right, lessThanOrEqualTo(size.width));
      expect(
        box.bottom,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(ToolDock)).dy),
      );
      final feedback = tester.getRect(_key('feedback'));
      expect(feedback.bottom, lessThanOrEqualTo(box.top));
      expect(feedback.top, greaterThan(44));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the menu of the pen offers it on a phone, on a sheet', (
    tester,
  ) async {
    final c = await _open(tester);
    toggleWritingBox(c);
    await tester.pumpAndSettle();
    await tester.tap(_key('pen:brush'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(_key('pen:writingBox'));
    await tester.pumpAndSettle();
    await tester.tap(_key('pen:writingBox'));
    await tester.pumpAndSettle();
    expect(find.byType(WritingBox), findsOneWidget);
  });

  testWidgets('a paper without lines has a strip all the same', (tester) async {
    await _open(tester, paper: 'blank');
    final target = _target(tester);
    final before = target.strip;
    target.nextLine();
    await tester.pumpAndSettle();
    expect(
      target.strip.top,
      closeTo(before.top + WritingTarget.plainLine, 0.01),
    );
  });
}
