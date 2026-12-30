import 'package:board_app/app/app_services.dart';
import 'package:board_app/app/boards_app.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

Future<void> _wait(WidgetTester tester, int ms) async {
  final end = DateTime.now().add(Duration(milliseconds: ms));
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 16));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 16)),
    );
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  await _wait(tester, 400);
  // ignore: avoid_print
  print('SHOT $name');
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
  await _wait(tester, 50);
}

Finder _key(String k) => find.byKey(ValueKey(k));

Future<void> _tapKey(WidgetTester tester, String k) async {
  expect(_key(k), findsWidgets, reason: 'looking for $k');
  await tester.tap(_key(k).first);
  await _wait(tester, 400);
}

Offset _screen(WidgetTester tester, EditorController c, Vec2 page) {
  final origin = tester.getTopLeft(find.byType(BoardView));
  final s = c.camera.toScreen(page);
  return origin + Offset(s.x, s.y);
}

Future<void> _tapAt(WidgetTester tester, Offset at) async {
  final g = await tester.startGesture(at, kind: PointerDeviceKind.touch);
  await _wait(tester, 60);
  await g.up();
  await _wait(tester, 60);
}

Future<void> _doubleTapAt(WidgetTester tester, Offset at) async {
  await _tapAt(tester, at);
  await _tapAt(tester, at);
  await _wait(tester, 300);
}

Future<void> _longPressAt(WidgetTester tester, Offset at) async {
  final g = await tester.startGesture(at, kind: PointerDeviceKind.touch);
  await _wait(tester, 750);
  await g.up();
  await _wait(tester, 400);
}

Future<void> _drag(WidgetTester tester, Offset from, Offset to) async {
  final g = await tester.startGesture(from, kind: PointerDeviceKind.touch);
  await _wait(tester, 60);
  const steps = 20;
  for (var i = 1; i <= steps; i++) {
    await g.moveTo(Offset.lerp(from, to, i / steps)!);
    await _wait(tester, 20);
  }
  await _wait(tester, 100);
  await g.up();
  await _wait(tester, 400);
}

Future<void> _fingerTap(WidgetTester tester, Offset at, int fingers) async {
  final gestures = <TestGesture>[
    for (var i = 0; i < fingers; i++)
      await tester.startGesture(
        at + Offset(i * 40.0, 0),
        pointer: 20 + i,
        kind: PointerDeviceKind.touch,
      ),
  ];
  await _wait(tester, 60);
  for (final g in gestures) {
    await g.up();
  }
  await _wait(tester, 400);
}

Future<void> _pinch(
  WidgetTester tester,
  Offset centre,
  double from,
  double to,
) async {
  final a = await tester.startGesture(
    centre - Offset(from, 0),
    pointer: 40,
    kind: PointerDeviceKind.touch,
  );
  final b = await tester.startGesture(
    centre + Offset(from, 0),
    pointer: 41,
    kind: PointerDeviceKind.touch,
  );
  const steps = 15;
  for (var i = 1; i <= steps; i++) {
    final d = from + (to - from) * i / steps;
    await a.moveTo(centre - Offset(d, 0));
    await b.moveTo(centre + Offset(d, 0));
    await _wait(tester, 20);
  }
  await a.up();
  await b.up();
  await _wait(tester, 600);
}

Future<void> _pickShape(WidgetTester tester, String preferred) async {
  final wanted = _key('quick:$preferred');
  if (wanted.evaluate().isNotEmpty) {
    await tester.tap(wanted.first);
  } else {
    final any = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('quick:') &&
          !{
            'quick:search',
            'quick:all',
          }.contains((w.key! as ValueKey<String>).value),
    );
    expect(any, findsWidgets, reason: 'the quick insert picker is open');
    await tester.tap(any.first);
  }
  await _wait(tester, 500);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a diagram built with touches only', (tester) async {
    BoardFonts.registerLicenses();
    await tester.runAsync(BoardFonts.load);
    final services = (await tester.runAsync(AppServices.platform))!;
    final shell = ShellController(services);
    await tester.pumpWidget(BoardsApp(services: services, shell: shell));
    await _shot(tester, 't01_home');

    await _tapKey(tester, 'home:new:diagram');
    await _shot(tester, 't02_empty');
    final c = shell.active!.controller;

    await _tapKey(tester, 'topbar:insert');
    await _shot(tester, 't03_insert_sheet');
    await _tapKey(tester, 'insert:shape');
    await _shot(tester, 't04_shape_picker');
    await _pickShape(tester, 'flow.process');
    await _shot(tester, 't05_first_shape');
    expect(c.document.allNodes.whereType<ShapeNode>(), hasLength(1));

    final first = c.selection.ids.single;
    Offset arrowOf(String side) => _screen(
      tester,
      c,
      c.overlay.quickArrows.firstWhere((a) => a.side == side).position,
    );
    final from = arrowOf('s');
    await _drag(tester, from, from + const Offset(0, 110));
    await _shot(tester, 't06_quick_insert');
    await _pickShape(tester, 'flow.decision');
    await _shot(tester, 't07_connected');
    expect(c.document.allNodes.whereType<ShapeNode>(), hasLength(2));
    expect(c.document.allNodes.whereType<ConnectorNode>(), hasLength(1));

    final view0 = tester.getRect(find.byType(BoardView));
    await _drag(
      tester,
      Offset(view0.left + 30, view0.bottom - 150),
      Offset(view0.left + 30, view0.bottom - 400),
    );
    await _wait(tester, 800);
    await _shot(tester, 't08_panned_up');
    final from2 = arrowOf('s');
    await _drag(tester, from2, from2 + const Offset(0, 110));
    await _pickShape(tester, 'flow.database');
    await _shot(tester, 't09_three_shapes');
    expect(c.document.allNodes.whereType<ConnectorNode>(), hasLength(2));

    final firstCentre = _screen(tester, c, c.scene.boundsOf(first).center);
    await _doubleTapAt(tester, firstCentre);
    await _shot(tester, 't10_editing');
    final field = find.descendant(
      of: find.byType(BoardView),
      matching: find.byType(EditableText),
    );
    expect(field, findsOneWidget, reason: 'a double tap edits the text');
    await tester.enterText(field, 'Receive order');
    await _wait(tester, 300);
    await _shot(tester, 't11_typed');
    await _tapKey(tester, 'topbar:done');
    await _shot(tester, 't12_done');

    await tester.runAsync(
      () => Clipboard.setData(
        const ClipboardData(text: 'Pasted with a long press'),
      ),
    );
    final view = tester.getRect(find.byType(BoardView));
    final empty = Offset(view.right - 25, view.center.dy + 60);
    await _longPressAt(tester, empty);
    await _shot(tester, 't13_canvas_menu');
    final pasteHere = find.text('Paste here');
    expect(
      pasteHere,
      findsWidgets,
      reason: 'the canvas menu offers Paste here',
    );
    await tester.tap(pasteHere.last);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 600)),
    );
    await _shot(tester, 't14_pasted');
    expect(
      c.document.allNodes.whereType<ShapeNode>().any(
        (n) => n.text.plainText.contains('Pasted with a long press'),
      ),
      isTrue,
    );

    await _longPressAt(tester, firstCentre);
    await _shot(tester, 't15_node_menu');
    // ignore: avoid_print
    await tester.tapAt(Offset(view.center.dx, view.top + 8));
    for (var waited = 0; waited < 3000; waited += 200) {
      await _wait(tester, 200);
      if (find.text('Bring to front').evaluate().isEmpty) break;
    }
    expect(find.text('Bring to front'), findsNothing, reason: 'menu closed');

    final count = c.document.allNodes.length;
    final fingers = Offset(view.left + 16, view.center.dy + 200);
    await _fingerTap(tester, fingers, 2);
    // ignore: avoid_print
    print('NODES $count -> ${c.document.allNodes.length}');
    await _shot(tester, 't16_undone');
    expect(c.document.allNodes.length, lessThan(count));
    await _fingerTap(tester, fingers, 3);
    expect(c.document.allNodes.length, count);

    await _pinch(tester, view.center, 140, 60);
    await _shot(tester, 't17_pinched');
    await _drag(
      tester,
      Offset(view.center.dx, view.bottom - 140),
      Offset(view.center.dx, view.bottom - 260),
    );
    await _shot(tester, 't18_panned');
    expect(tester.takeException(), isNull);
  });
}
