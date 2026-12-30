import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../render/test_support.dart';
import 'canvas_rig.dart';

const PointerDeviceKind _touch = PointerDeviceKind.touch;
const PointerDeviceKind _stylus = PointerDeviceKind.stylus;

void main() {
  setUpAll(loadBoardFontsForTest);

  late EditorController c;
  late List<String> haptics;
  setUp(() => c = newController());
  tearDown(() => c.dispose());

  NodeId rect(Vec2 center, {double w = 100, double h = 60}) =>
      c.insertShape('basic.rect', center: center, w: w, h: h, select: false);

  void recordHaptics(WidgetTester tester) {
    haptics = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
  }

  testWidgets('a finger resting 500 ms opens the menu with a haptic, with no '
      'further events', (tester) async {
    recordHaptics(tester);
    final menus = <ContextMenuRequest>[];
    await pumpBoard(tester, c, onContextMenu: (r, _) => menus.add(r));
    final id = rect(const Vec2(300, 300));
    final p = PointerScript(tester);
    final finger = p.newPointer();
    await p.down(finger, const Offset(300, 300), kind: _touch);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 240));
    expect(haptics, isEmpty);
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pump();
    expect(haptics, ['HapticFeedbackType.mediumImpact']);
    expect(tester.binding.hasScheduledFrame, isFalse);
    await p.up(finger, const Offset(300, 300), kind: _touch);
    await tester.pump();
    expect(menus.single.target, id);
  });

  testWidgets('a pen resting after a rough line straightens it with a tick, '
      'with no further events', (tester) async {
    recordHaptics(tester);
    await pumpBoard(tester, c);
    c.setTool('pen');
    final p = PointerScript(tester);
    final pen = p.newPointer();
    await p.down(pen, const Offset(100, 200), kind: _stylus);
    for (var i = 1; i <= 20; i++) {
      await p.move(
        pen,
        Offset(100 + 15.0 * i, i.isEven ? 200 : 202),
        kind: _stylus,
      );
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(c.document.allNodes.whereType<InkNode>(), isEmpty);
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump();
    final line = c.document.allNodes.whereType<InkNode>().single;
    expect(line.samples, hasLength(2));
    expect(haptics, ['HapticFeedbackType.selectionClick']);
    expect(tester.binding.hasScheduledFrame, isFalse);
    await p.up(pen, const Offset(400, 200), kind: _stylus);
    expect(c.document.allNodes.whereType<InkNode>().single, line);
  });

  testWidgets('two fingers tapping the empty canvas undo, with something '
      'selected and with gestures as a test framework sends them', (
    tester,
  ) async {
    await pumpBoard(tester, c);
    final id = rect(const Vec2(300, 300));
    c.select([id]);
    expect(c.document.contains(id), isTrue);
    final a = await tester.startGesture(
      const Offset(600, 500),
      pointer: 20,
      kind: _touch,
    );
    final b = await tester.startGesture(
      const Offset(640, 500),
      pointer: 21,
      kind: _touch,
    );
    await tester.pump(const Duration(milliseconds: 60));
    await a.up();
    await b.up();
    await tester.pump();
    expect(c.document.contains(id), isFalse, reason: 'the insert was undone');
  });

  testWidgets('one finger pans the empty canvas and the board glides to a '
      'stop', (tester) async {
    await pumpBoard(tester, c);
    final p = PointerScript(tester);
    final finger = p.newPointer();
    await p.down(finger, const Offset(600, 300), kind: _touch);
    for (var i = 1; i <= 6; i++) {
      await p.move(finger, Offset(600 - 50.0 * i, 300), kind: _touch);
    }
    await p.up(finger, const Offset(300, 300), kind: _touch);
    final atLift = c.camera.origin.x;
    expect(atLift, 300);
    expect(c.overlay.marquee, isNull);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(c.camera.origin.x, greaterThan(atLift));
    for (var i = 0; i < 200 && tester.binding.hasScheduledFrame; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(c.wantsTicks, isFalse);
  });

  testWidgets('a stylus in the select tool draws on a board', (tester) async {
    await pumpBoard(tester, c);
    final p = PointerScript(tester);
    final pen = p.newPointer();
    await p.down(pen, const Offset(100, 100), kind: _stylus);
    await p.move(pen, const Offset(150, 120), kind: _stylus);
    await p.move(pen, const Offset(200, 160), kind: _stylus);
    await p.up(pen, const Offset(200, 160), kind: _stylus);
    expect(c.document.allNodes.whereType<InkNode>(), hasLength(1));
    expect(c.toolId, 'select');
    expect(c.settings.penOnlyDrawing, isTrue);
    expect(c.settings.fingerDraws, isFalse);
  });

  testWidgets('a double tap on a diagram asks the host what to insert', (
    tester,
  ) async {
    final asks = <(QuickInsertRequest, Offset)>[];
    await pumpBoard(tester, c, onQuickInsert: (r, at) => asks.add((r, at)));
    c.setProfile(BoardProfile.diagram);
    final p = PointerScript(tester);
    for (var i = 0; i < 2; i++) {
      final finger = p.newPointer();
      await p.down(finger, const Offset(500, 400), kind: _touch);
      await p.up(finger, const Offset(500, 400), kind: _touch);
    }
    await tester.pump();
    expect(asks, hasLength(1));
    expect(asks.single.$1.withConnector, isFalse);
    expect(asks.single.$2, const Offset(500, 400));
    final id = c.completeQuickInsert('basic.rect')!;
    expect(c.selection.ids, [id]);
  });

  testWidgets('without a host callback a quick insert waits; the next '
      'press leaves its connector free', (tester) async {
    await pumpBoard(tester, c);
    final a = rect(const Vec2(200, 200));
    c.requestQuickInsert(
      screenPosition: const Vec2(500, 200),
      pagePosition: const Vec2(500, 200),
      from: BoundEndpoint(a, anchor: const AutoAnchor(), fallback: Vec2.zero),
    );
    await tester.pump();
    expect(c.pendingQuickInsert, isNotNull);
    final p = PointerScript(tester);
    final finger = p.newPointer();
    await p.down(finger, const Offset(700, 500), kind: _touch);
    await p.up(finger, const Offset(700, 500), kind: _touch);
    expect(c.pendingQuickInsert, isNull);
    final conn = c.document.allNodes.whereType<ConnectorNode>().single;
    expect(conn.to, const FreeEndpoint(Vec2(500, 200)));
  });

  testWidgets('the keyboard inset and the host cover reach the editor', (
    tester,
  ) async {
    await pumpBoard(
      tester,
      c,
      obscuredBottom: 40,
      wrap: (board) => Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(viewInsets: const EdgeInsets.only(bottom: 250)),
          child: board,
        ),
      ),
    );
    await tester.pump();
    expect(c.obscuredBottom, 290);
  });

  testWidgets('a touch text edit gets the platform touch controls; a mouse '
      'one does not', (tester) async {
    await pumpBoard(tester, c);
    final id = rect(const Vec2(300, 300));
    c.beginTextEdit(id);
    await tester.pump();
    var field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.selectionControls, isNull);
    expect(field.stylusHandwritingEnabled, isTrue);
    c.commitTextEdit();
    await tester.pump();

    final p = PointerScript(tester);
    final finger = p.newPointer();
    await p.down(finger, const Offset(600, 500), kind: _touch);
    await p.up(finger, const Offset(600, 500), kind: _touch);
    c.beginTextEdit(id);
    await tester.pump();
    field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.selectionControls, isNotNull);
    expect(field.contextMenuBuilder, isNotNull);
    expect(
      field.magnifierConfiguration,
      isNot(TextMagnifierConfiguration.disabled),
    );
    c.commitTextEdit();
    await tester.pump();
  });
}
