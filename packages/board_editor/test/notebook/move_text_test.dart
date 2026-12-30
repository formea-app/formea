import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import '../support/notebook_rig.dart';
import '../support/test_rig.dart';
import '../support/touch_rig.dart';

const int pen = 7;

const Vec2 textCentre = Vec2(200, 300);

void main() {
  late TestRig rig;
  late EditorController c;
  late Fingers f;

  setUp(() {
    rig = notebookRig();
    c = rig.c;
    f = Fingers(c);
  });

  Vec2 centreOf(NodeId id) {
    final s = rig.shape(id);
    return Vec2(s.x + s.w / 2, s.y + s.h / 2);
  }

  late Vec2 home;

  NodeId addText() {
    final id = rig.addShape(
      textCentre,
      shapeId: 'basic.text',
      w: 160,
      h: 40,
      props: {K.text: RichText.plain('Hello').toJson()},
    );
    home = centreOf(id);
    return id;
  }

  Vec2 screen(Vec2 page) => c.camera.toScreen(page);

  Iterable<InkNode> ink() => rig.doc.allNodes.whereType<InkNode>();

  group('the select tool moves a text box it was not selecting', () {
    setUp(() => c.setTool('select'));

    test('with a mouse', () {
      final id = addText();
      rig.drag(screen(textCentre), screen(textCentre + const Vec2(60, 40)));
      expect(centreOf(id), home + const Vec2(60, 40));
      expect(c.selection.ids, [id]);
      expect(c.textEdit, isNull);
      expect(ink(), isEmpty);
      expect(c.history.undoLabel, 'Move');
    });

    test('with a finger', () {
      final id = addText();
      f.drag(screen(textCentre), screen(textCentre + const Vec2(60, 40)));
      expect(centreOf(id), home + const Vec2(60, 40));
      expect(ink(), isEmpty);
    });

    test('with a pen, which writes only on the empty paper', () {
      final id = addText();
      f.drag(
        screen(textCentre),
        screen(textCentre + const Vec2(60, 40)),
        pointer: pen,
        kind: PointerKind.stylus,
      );
      expect(centreOf(id), home + const Vec2(60, 40));
      expect(c.selection.ids, [id]);
      expect(ink(), isEmpty);
      expect(c.toolId, 'select');

      f.drag(
        screen(const Vec2(60, 500)),
        screen(const Vec2(160, 520)),
        pointer: pen,
        kind: PointerKind.stylus,
      );
      expect(ink(), hasLength(1));
      expect(centreOf(id), home + const Vec2(60, 40));
    });

    test('a pen still writes over handwriting that is not selected', () {
      f.drag(
        screen(const Vec2(60, 100)),
        screen(const Vec2(160, 100)),
        pointer: pen,
        kind: PointerKind.stylus,
      );
      c.select(const []);
      f.drag(
        screen(const Vec2(110, 60)),
        screen(const Vec2(110, 140)),
        pointer: pen,
        kind: PointerKind.stylus,
      );
      expect(ink(), hasLength(2));
    });

    test('after a tap, a drag moves it instead of editing it', () {
      final id = addText();
      for (final kind in [PointerKind.touch, PointerKind.stylus]) {
        c.select(const []);
        final from = centreOf(id);
        f.tap(screen(from), pointer: pen, kind: kind);
        expect(c.selection.ids, [id]);
        f.drag(
          screen(from),
          screen(from + const Vec2(0, 50)),
          pointer: pen,
          kind: kind,
        );
        expect(centreOf(id), from + const Vec2(0, 50), reason: kind.name);
        expect(c.textEdit, isNull, reason: kind.name);
      }
      c.select(const []);
      final from = centreOf(id);
      rig.click(screen(from));
      rig.drag(screen(from), screen(from + const Vec2(30, 0)));
      expect(centreOf(id), from + const Vec2(30, 0));
      expect(c.textEdit, isNull);
      expect(ink(), isEmpty);
    });

    test('a pen resizes the selection by its handles', () {
      final id = addText();
      f.hover(screen(const Vec2(380, 560)));
      c.select([id]);
      final east = rig.handle(HandleKind.resizeE).position;
      f.drag(
        screen(east),
        screen(east + const Vec2(40, 0)),
        pointer: pen,
        kind: PointerKind.stylus,
      );
      expect(rig.shape(id).w, closeTo(200, 1e-6));
      expect(ink(), isEmpty);
    });
  });

  group('a tap selects a text box, a second tap edits it', () {
    setUp(() => c.setTool('select'));

    test('with a mouse', () {
      final id = addText();
      final at = textCentre + const Vec2(30, 0);
      rig.click(screen(at));
      expect(c.selection.ids, [id]);
      expect(c.textEdit, isNull);
      rig.click(screen(at));
      expect(c.textEdit?.nodeId, id);
      expect(c.textEdit!.caretAt, at);
    });

    test('with a finger', () {
      final id = addText();
      f.tap(screen(textCentre));
      expect(c.selection.ids, [id]);
      expect(c.textEdit, isNull);
      f.tap(screen(textCentre));
      expect(c.textEdit?.nodeId, id);
      expect(c.textEdit!.caretAt, textCentre);
    });

    test('with a pen', () {
      final id = addText();
      f.tap(screen(textCentre), pointer: pen, kind: PointerKind.stylus);
      expect(c.selection.ids, [id]);
      expect(c.textEdit, isNull);
      f.tap(screen(textCentre), pointer: pen, kind: PointerKind.stylus);
      expect(c.textEdit?.nodeId, id);
      expect(ink(), isEmpty);
    });

    test('a double click edits at the clicked spot', () {
      final id = addText();
      final at = textCentre - const Vec2(40, 0);
      rig.doubleClick(screen(at));
      expect(c.textEdit?.nodeId, id);
      expect(c.textEdit!.caretAt, at);
    });

    test('a second tap on a sticky note keeps today\'s behaviour', () {
      final id = rig.addShape(
        const Vec2(200, 150),
        shapeId: 'note.sticky',
        w: 120,
        h: 120,
      );
      rig.click(screen(const Vec2(200, 150)));
      rig.click(screen(const Vec2(200, 150)));
      expect(c.selection.ids, [id]);
      expect(c.textEdit, isNull);
    });
  });

  group('while a text is edited', () {
    setUp(() => c.setTool('select'));

    test('the field owns the inside; a drag on the frame moves the box and '
        'the edit stays open', () {
      final id = addText();
      rig.doubleClick(screen(textCentre));
      final field = c.textEdit!.box;
      expect(field.contains(textCentre), isTrue);
      final grab = Vec2(rig.shape(id).x - 3, home.y);
      expect(field.contains(grab), isFalse);
      expect(c.tool.cursorFor(c, grab), CursorKind.move);
      rig.drag(screen(grab), screen(grab + const Vec2(50, 30)));
      expect(centreOf(id), home + const Vec2(50, 30));
      expect(c.textEdit?.nodeId, id);
      final moved = c.textEdit!.box.center - field.center;
      expect(moved.x, closeTo(50, 1e-6));
      expect(moved.y, closeTo(30, 1e-6));
      c.updateTextEdit(RichText.plain('Hello there'));
      c.commitTextEdit();
      expect(rig.shape(id).text.plainText, 'Hello there');
      expect(centreOf(id), home + const Vec2(50, 30));
      c.undo();
      expect(centreOf(id), home);
      expect(rig.shape(id).text.plainText, 'Hello');
    });

    test('a visible grip below the box moves it and the edit stays open', () {
      final id = addText();
      expect(SelectTool.editGripCenter(c), isNull);
      rig.doubleClick(screen(textCentre));
      final grip = SelectTool.editGripCenter(c)!;
      final s = rig.shape(id);
      expect(grip.y, greaterThan(s.y + s.h));
      expect(grip.x, closeTo(s.x + s.w / 2, 1e-6));
      expect(c.tool.cursorFor(c, grip), CursorKind.move);
      rig.drag(screen(grip), screen(grip + const Vec2(-60, 40)));
      expect(centreOf(id), home + const Vec2(-60, 40));
      expect(c.textEdit?.nodeId, id);
      c.commitTextEdit();
      expect(SelectTool.editGripCenter(c), isNull);
    });

    test('a finger drags the frame from a touch-sized band', () {
      final id = addText();
      f.tap(screen(textCentre));
      f.tap(screen(textCentre));
      expect(c.textEdit?.nodeId, id);
      final grab = Vec2(rig.shape(id).x - 16, home.y);
      f.drag(screen(grab), screen(grab + const Vec2(0, 80)));
      expect(centreOf(id), home + const Vec2(0, 80));
      expect(c.textEdit?.nodeId, id);
    });

    test('a pen drags the frame and leaves no ink', () {
      final id = addText();
      f.tap(screen(textCentre), pointer: pen, kind: PointerKind.stylus);
      f.tap(screen(textCentre), pointer: pen, kind: PointerKind.stylus);
      expect(c.textEdit?.nodeId, id);
      final grab = Vec2(rig.shape(id).x + rig.shape(id).w + 12, home.y);
      f.drag(
        screen(grab),
        screen(grab + const Vec2(-40, 20)),
        pointer: pen,
        kind: PointerKind.stylus,
      );
      expect(centreOf(id), home + const Vec2(-40, 20));
      expect(c.textEdit?.nodeId, id);
      expect(ink(), isEmpty);
    });

    test('a click on the frame ends the edit and keeps the box selected', () {
      final id = addText();
      rig.doubleClick(screen(textCentre));
      rig.click(screen(Vec2(rig.shape(id).x - 3, home.y)));
      expect(c.textEdit, isNull);
      expect(c.selection.ids, [id]);
      expect(centreOf(id), home);
    });

    test('a new, still empty text box can be placed before typing', () {
      c.run('insert.text');
      final s = c.textEdit!;
      final id = s.nodeId;
      final before = centreOf(id);
      final grab = Vec2(rig.shape(id).x - 3, before.y);
      rig.drag(screen(grab), screen(grab + const Vec2(20, 60)));
      expect(c.textEdit?.nodeId, id);
      expect(centreOf(id), before + const Vec2(20, 60));
      c.updateTextEdit(RichText.plain('Title'));
      c.commitTextEdit();
      expect(c.history.undoLabel, 'Add text');
      c.undo();
      expect(rig.doc.contains(id), isFalse);
    });
  });

  group('with an ink tool armed, a long press picks a text box up', () {
    test('a finger that draws: rest, then drag; no ink, the pen stays', () {
      final id = addText();
      expect(c.toolId, 'pen');
      expect(c.settings.fingerDraws, isTrue);
      f.down(screen(textCentre));
      f.wait(longPressMs + 20);
      expect(rig.requests.whereType<HapticRequest>(), isNotEmpty);
      f.move(screen(textCentre + const Vec2(30, 0)));
      f.move(screen(textCentre + const Vec2(70, 50)));
      f.up(screen(textCentre + const Vec2(70, 50)));
      expect(centreOf(id), home + const Vec2(70, 50));
      expect(ink(), isEmpty);
      expect(c.toolId, 'pen');
      expect(c.history.undoLabel, 'Move');
    });

    test('a finger that pans once a pen was seen: rest, then drag', () {
      final id = addText();
      f.hover(screen(const Vec2(50, 50)));
      expect(c.settings.fingerDraws, isFalse);
      final camera = c.camera;
      f.down(screen(textCentre));
      f.move(screen(textCentre + const Vec2(3, 2)));
      f.wait(longPressMs + 20);
      f.move(screen(textCentre + const Vec2(40, 0)));
      f.move(screen(textCentre + const Vec2(80, 60)));
      f.up(screen(textCentre + const Vec2(80, 60)));
      expect(c.camera, camera);
      expect(centreOf(id).x, closeTo(home.x + 80, 1e-6));
      expect(centreOf(id).y, closeTo(home.y + 60, 1e-6));
      expect(ink(), isEmpty);
      expect(c.toolId, 'pen');
    });

    test('with the eraser armed as well', () {
      final id = addText();
      c.setTool('eraser');
      f.down(screen(textCentre));
      f.wait(longPressMs + 20);
      f.move(screen(textCentre + const Vec2(0, 40)));
      f.move(screen(textCentre + const Vec2(0, 90)));
      f.up(screen(textCentre + const Vec2(0, 90)));
      expect(centreOf(id), home + const Vec2(0, 90));
      expect(c.toolId, 'eraser');
    });

    test('ink written over the text does not hide it from the long press', () {
      final id = addText();
      f.drag(
        screen(textCentre - const Vec2(60, 0)),
        screen(textCentre + const Vec2(60, 0)),
        pointer: pen,
        kind: PointerKind.stylus,
      );
      expect(ink(), hasLength(1));
      f.time += 1000;
      f.down(screen(textCentre));
      f.wait(longPressMs + 20);
      f.move(screen(textCentre + const Vec2(0, 40)));
      f.move(screen(textCentre + const Vec2(0, 100)));
      f.up(screen(textCentre + const Vec2(0, 100)));
      expect(centreOf(id), home + const Vec2(0, 100));
      expect(ink(), hasLength(1));
    });

    test('a quick finger stroke over the text still writes', () {
      final id = addText();
      f.drag(screen(textCentre), screen(textCentre + const Vec2(60, 30)));
      expect(ink(), hasLength(1));
      expect(centreOf(id), home);
    });

    test('a quick pen stroke over the text still writes', () {
      final id = addText();
      f.drag(
        screen(textCentre),
        screen(textCentre + const Vec2(60, 30)),
        pointer: pen,
        kind: PointerKind.stylus,
      );
      expect(ink(), hasLength(1));
      expect(centreOf(id), home);
    });

    test('a pen that rests on the text still writes', () {
      final id = addText();
      f.down(screen(textCentre), pointer: pen, kind: PointerKind.stylus);
      f.wait(longPressMs + 200);
      f.move(
        screen(textCentre + const Vec2(40, 0)),
        pointer: pen,
        kind: PointerKind.stylus,
      );
      f.up(
        screen(textCentre + const Vec2(40, 0)),
        pointer: pen,
        kind: PointerKind.stylus,
      );
      expect(ink(), hasLength(1));
      expect(centreOf(id), home);
    });

    test('a finger that rests on the empty paper still writes', () {
      f.down(screen(const Vec2(60, 500)));
      f.wait(longPressMs + 100);
      f.move(screen(const Vec2(120, 500)));
      f.up(screen(const Vec2(120, 500)));
      expect(ink(), hasLength(1));
      expect(rig.requests.whereType<ContextMenuRequest>(), isEmpty);
    });

    test('a quick finger drag on the text pans once a pen was seen', () {
      final id = addText();
      f.hover(screen(const Vec2(50, 50)));
      final camera = c.camera;
      f.drag(screen(textCentre), screen(textCentre + const Vec2(0, -80)));
      expect(c.camera, isNot(camera));
      expect(centreOf(id), home);
      expect(ink(), isEmpty);
    });
  });

  group('inserting with an ink tool armed arms the select tool', () {
    test('a text: a click outside ends it without ink, a drag moves it', () {
      expect(c.toolId, 'pen');
      c.run('insert.text');
      expect(c.toolId, 'select');
      final id = c.textEdit!.nodeId;
      c.updateTextEdit(RichText.plain('Notes'));
      rig.click(screen(const Vec2(60, 560)));
      expect(c.textEdit, isNull);
      expect(ink(), isEmpty);
      final from = centreOf(id);
      rig.drag(screen(from), screen(from + const Vec2(-30, 40)));
      expect(centreOf(id), from + const Vec2(-30, 40));
      expect(ink(), isEmpty);
    });

    test('a sticky note and a shape', () {
      c.run('insert.sticky');
      expect(c.toolId, 'select');
      c.setTool('eraser');
      c.run('insert.shape', 'basic.ellipse');
      expect(c.toolId, 'select');
    });

    test('nothing changes for the select tool or a sticky shape tool', () {
      c.setTool('shape', args: const {'shape': 'basic.rect', 'sticky': true});
      rig.click(screen(const Vec2(100, 100)));
      expect(c.toolId, 'shape');
      final board = TestRig();
      board.c.run('insert.text');
      expect(board.c.toolId, 'select');
    });
  });
}
