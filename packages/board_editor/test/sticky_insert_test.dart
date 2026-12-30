library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';

void main() {
  late TestRig r;
  setUp(() => r = TestRig());

  ShapeNode note() => r.c.document.node(r.c.selection.single!)! as ShapeNode;

  for (final kind in [PointerKind.touch, PointerKind.stylus]) {
    test('with a ${kind.name} the note is ready to be written on', () {
      r.c.assumePointerKind(kind);
      r.c.run('insert.sticky');
      expect(note().shape, 'note.sticky');
      expect(r.c.textEdit?.nodeId, note().id);
      r.c
        ..updateTextEdit(RichText.plain('Milk'))
        ..commitTextEdit();
      expect(note().text.plainText, 'Milk');
    });
  }

  test('with a mouse it is selected and the shortcuts go on working', () {
    r.c.run('insert.sticky');
    expect(r.c.textEdit, isNull);
    r.c.run('edit.undo');
    expect(r.c.document.allNodes.whereType<ShapeNode>(), isEmpty);
  });

  test('left without a word it is still a note, and one undo takes it', () {
    r.c
      ..assumePointerKind(PointerKind.touch)
      ..run('insert.sticky')
      ..commitTextEdit();
    expect(note().shape, 'note.sticky');
    r.c.run('edit.undo');
    expect(r.c.document.allNodes.whereType<ShapeNode>(), isEmpty);
  });

  test('a colour chosen while writing keeps the words and the edit', () {
    r.c
      ..assumePointerKind(PointerKind.touch)
      ..run('insert.sticky')
      ..updateTextEdit(RichText.plain('Milk'))
      ..styleSelection({K.fill: '#FF9EC4'}, label: 'Fill');
    expect(r.c.textEdit?.nodeId, note().id);
    r.c
      ..updateTextEdit(RichText.plain('Milk and bread'))
      ..commitTextEdit();
    expect(note().fill.toJson(), '#FF9EC4');
    expect(note().text.plainText, 'Milk and bread');
  });

  test('the command takes the point where the note goes', () {
    r.c.run('insert.sticky', const Vec2(320, 240));
    expect(r.c.scene.boundsOf(note().id).center, const Vec2(320, 240));
  });

  group('the size of the words', () {
    double shown() => shownFontSize(r.c.scene, note());

    setUp(() {
      r.c
        ..assumePointerKind(PointerKind.touch)
        ..run('insert.sticky');
    });

    test('a few words fill a new note while they are written', () {
      final empty = r.c.textEdit!.style.fontSize;
      r.c.updateTextEdit(RichText.plain('M'));
      expect(r.c.textEdit!.style.fontSize, empty);
      expect(shown(), 36);
      r.c.updateTextEdit(RichText.plain(List.filled(40, 'milk').join(' ')));
      expect(r.c.textEdit!.style.fontSize, lessThan(36));
      expect(r.c.textEdit!.style.fontSize, shown());
    });

    test('a note of an older document keeps its size', () {
      r.c
        ..updateTextEdit(RichText.plain('Milk'))
        ..commitTextEdit();
      final id = note().id;
      r.c.apply([
        UpdateOp(id, const {K.tFitMax: null}),
      ], label: 'older');
      expect(shown(), note().textStyle.fontSize);
      r.c
        ..beginTextEdit(id)
        ..updateTextEdit(RichText.plain('Milk!'))
        ..commitTextEdit();
      expect(shown(), note().textStyle.fontSize);
      r.c.run('edit.duplicate');
      expect(shown(), note().textStyle.fontSize);
    });

    test('on a phone on its side it is all in sight and comes back', () {
      r.c
        ..commitTextEdit()
        ..viewportSize = const Vec2(844, 390)
        ..zoomTo(1);
      final before = r.c.camera;
      final id = note().id;
      double seen() => shown() * r.c.camera.zoom;
      r.c
        ..beginTextEdit(id)
        ..obscuredBottom = 250;
      final far = r.c.camera.zoom;
      expect(far, lessThan(1));
      expect(
        shownFontSize(r.c.scene, note()) * far,
        greaterThanOrEqualTo(textEditMinPx - 1e-9),
      );
      r.c.updateTextEdit(RichText.plain(List.filled(40, 'milk').join(' ')));
      expect(seen(), greaterThanOrEqualTo(textEditMinPx - 1e-9));
      expect(r.c.camera.zoom, inInclusiveRange(far, 1));
      r.c.obscuredBottom = 0;
      expect(r.c.camera.zoom, 1);
      r.c.commitTextEdit();
      expect(r.c.camera, before);
    });

    test('a size chosen by hand is the size it has', () {
      r.c
        ..updateTextEdit(RichText.plain('Milk'))
        ..commitTextEdit()
        ..styleSelection({K.fontSize: 22}, label: 'Font size');
      expect(shown(), 22);
      r.c.run('edit.undo');
      expect(shown(), 36);
    });

    test('smaller starts from the size that is seen', () {
      r.c
        ..updateTextEdit(RichText.plain('Milk'))
        ..commitTextEdit()
        ..run('format.smaller');
      expect(shown(), inExclusiveRange(20, 36));
    });
  });
}
