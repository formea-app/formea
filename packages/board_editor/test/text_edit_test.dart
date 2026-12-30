import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';

void main() {
  test('text tool: click creates a text box; typing and commit are one '
      'undo step; the box grows with its text', () {
    final r = TestRig();
    r.c.history.clear();
    r.c.setTool('text');
    r.click(const Vec2(200, 200));
    final s = r.c.textEdit!;
    expect(s.isNew, isTrue);
    expect(r.c.toolId, 'select');
    final id = s.nodeId;
    final h0 = r.shape(id).h;
    r.c.updateTextEdit(RichText.plain('one'));
    r.c.updateTextEdit(
      RichText.plain('one two three four five six seven eight nine ten'),
    );
    final h1 = r.shape(id).h;
    expect(h1, greaterThan(h0), reason: 'tFit: grow re-flowed');
    expect(r.shape(id).y, closeTo(200 - h0 / 2, 1e-9), reason: 'top kept');
    expect(r.c.textEdit!.box.height, closeTo(h1 - 16, 1e-9));
    r.c.commitTextEdit();
    expect(r.c.textEdit, isNull);
    expect(r.c.history.undoLabel, 'Add text');
    r.c.undo();
    expect(r.doc.contains(id), isFalse);
    expect(r.c.canUndo, isFalse);
    r.c.redo();
    expect(r.shape(id).text.plainText, startsWith('one two'));
  });

  test('a new text box committed empty disappears without an undo step', () {
    final r = TestRig();
    r.c.history.clear();
    r.c.setTool('text');
    r.click(const Vec2(200, 200));
    final id = r.c.textEdit!.nodeId;
    r.c.commitTextEdit();
    expect(r.doc.contains(id), isFalse);
    expect(r.c.canUndo, isFalse);
    expect(r.c.canRedo, isFalse);
  });

  test('editing a grow shape: commit grows it in the same undo step', () {
    final r = TestRig();
    final id = r.addShape(
      const Vec2(300, 300),
      w: 100,
      h: 40,
      props: {K.tFit: 'grow'},
    );
    final h0 = r.shape(id).h;
    r.c.beginTextEdit(id);
    r.c.updateTextEdit(RichText.plain('a b c d e f g h i j k l m n o p'));
    r.c.commitTextEdit();
    expect(r.shape(id).h, greaterThan(h0));
    r.c.undo();
    expect(r.shape(id).h, h0);
    expect(r.shape(id).text.isEmpty, isTrue);
  });

  test('cancelTextEdit restores the old text and leaves no step', () {
    final r = TestRig();
    final id = r.addShape(
      const Vec2(300, 300),
      props: {K.text: RichText.plain('old').toJson()},
    );
    final label = r.c.history.undoLabel;
    r.c.beginTextEdit(id);
    r.c.updateTextEdit(RichText.plain('new'));
    r.c.cancelTextEdit();
    expect(r.shape(id).text.plainText, 'old');
    expect(r.c.history.undoLabel, label);
    expect(r.c.canRedo, isFalse);
  });

  test('typing a character with one shape selected replaces its text', () {
    final r = TestRig();
    final id = r.addShape(
      const Vec2(300, 300),
      props: {K.text: RichText.plain('old').toJson()},
    );
    r.c.select([id]);
    r.key('x');
    expect(r.c.textEdit?.nodeId, id);
    expect(r.shape(id).text.plainText, 'x');
    expect(r.key('Escape'), isTrue);
    expect(r.c.textEdit, isNull);
    expect(r.shape(id).text.plainText, 'x');
  });

  test('typing starts the edit with what the key types, not its name', () {
    final r = TestRig();
    final id = r.addShape(const Vec2(300, 300));
    r.c.select([id]);
    expect(r.c.key(const KeyInput('v', text: 'м')), isTrue);
    expect(r.c.textEdit?.nodeId, id);
    expect(r.shape(id).text.plainText, 'м');
    r.c.commitTextEdit();
    expect(
      const KeyInput(
        'v',
        text: 'м',
        modifiers: Modifiers(primary: true),
      ).printable,
      isNull,
    );
    expect(const KeyInput('a', text: '\u0001').printable, isNull);
    expect(
      const KeyInput('a', modifiers: Modifiers(shift: true)).printable,
      'A',
    );
  });

  test('double click a shape edits it; empty canvas creates text (Board)', () {
    final r = TestRig();
    final id = r.addShape(const Vec2(300, 300));
    r.doubleClick(const Vec2(300, 300));
    expect(r.c.textEdit?.nodeId, id);
    r.c.commitTextEdit();
    r.doubleClick(const Vec2(700, 600));
    final t = r.c.textEdit!;
    expect(t.isNew, isTrue);
    expect(r.shape(t.nodeId).shape, 'basic.text');
  });

  test('Diagram profile: double click on empty canvas creates nothing', () {
    final r = TestRig(profile: BoardProfile.diagram);
    r.doubleClick(const Vec2(700, 600));
    expect(r.c.textEdit, isNull);
    expect(r.content, isEmpty);
  });

  test('turned text (textTurns: 3): the session follows the text frame and '
      'committing works', () {
    final lane = CustomShapeDef(
      id: 'test.lane',
      name: 'Lane',
      initialProps: const {K.tFit: 'grow'},
      builder: (c) => ShapeGeometry(
        outline: PathData.rect(Rect2.fromLTWH(0, 0, c.w, c.h)),
        textBox: Rect2.fromLTWH(0, 0, 30, c.h),
        textTurns: 3,
      ),
    );
    final shapes = StandardShapes.registry()
      ..addLibrary(ShapeLibrary(id: 'test', name: 'Test', shapes: [lane]));
    final r = TestRig(shapes: shapes);
    final id = r.addShape(
      const Vec2(300, 300),
      shapeId: 'test.lane',
      w: 200,
      h: 120,
    );
    r.c.beginTextEdit(id);
    final s = r.c.textEdit!;
    expect(s.rotation, 270);
    expect(s.box.width, closeTo(104, 1e-9));
    expect(s.box.height, closeTo(14, 1e-9));
    expect(s.box.center, const Vec2(215, 300));
    r.c.updateTextEdit(RichText.plain('Customer'));
    expect(r.shape(id).h, 120, reason: 'sideways text never re-sizes');
    r.c.commitTextEdit();
    expect(r.shape(id).text.plainText, 'Customer');
    expect(r.c.history.undoLabel, 'Edit text');
    r.c.undo();
    expect(r.shape(id).text.isEmpty, isTrue);
  });

  test('connector label slots', () {
    final r = TestRig();
    final id = r.c.insertConnector(
      const FreeEndpoint(Vec2(0, 0)),
      const FreeEndpoint(Vec2(300, 0)),
    );
    r.c.beginTextEdit(id, slot: TextSlot.end);
    r.c.updateTextEdit(RichText.plain('1..*'));
    r.c.commitTextEdit();
    expect(r.connector(id).textEnd.plainText, '1..*');
    expect(r.connector(id).text.isEmpty, isTrue);
  });

  test('Enter edits the selected shape with its text selected', () {
    final r = TestRig();
    final id = r.addShape(const Vec2(300, 300));
    r.c.select([id]);
    r.key('Enter');
    expect(r.c.textEdit?.nodeId, id);
    expect(r.c.textEdit?.selectAll, isTrue);
  });
}
