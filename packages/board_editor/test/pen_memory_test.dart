import 'dart:convert';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';

const _blue = ColorValue(0xFF2F6FED);
const _red = ColorValue(0xFFE5484D);

void main() {
  InkNode draw(TestRig r, {PointerKind kind = PointerKind.mouse}) {
    r.drag(const Vec2(100, 100), const Vec2(200, 140), kind: kind);
    return r.doc.allNodes.whereType<InkNode>().last;
  }

  test('blue at 1.5 is still blue at 1.5 after the eraser', () {
    final r = TestRig(profile: BoardProfile.notebook);
    r.c.setTool('pen', args: {'color': _blue.toHex()});
    r.c.setTool('pen', args: {'size': 1.5});
    r.c.run('tool.eraser');
    r.c.run('tool.pen');
    final ink = draw(r);
    expect(ink.color, _blue);
    expect(ink.size, 1.5);
    expect(r.c.toolArgs, {'brush': 'pen', 'color': _blue.toHex(), 'size': 1.5});
  });

  test('each brush keeps its own colour and width', () {
    final r = TestRig();
    r.c.setTool('pen', args: {'color': _blue.toHex(), 'size': 5});
    r.c.setTool('pen', args: {'brush': 'highlighter'});
    var ink = draw(r);
    expect(ink.brush, InkBrush.highlighter);
    expect(ink.color, InkMemory.highlighterColor);
    expect(ink.size, InkMemory.highlighterSize);

    r.c.setTool('pen', args: {'color': _red.toHex()});
    r.c.setTool('pen', args: {'brush': 'pen'});
    ink = draw(r);
    expect(ink.brush, InkBrush.pen);
    expect(ink.color, _blue);
    expect(ink.size, 5);

    r.c.setTool('pen', args: {'brush': 'highlighter'});
    ink = draw(r);
    expect(ink.color, _red);
    expect(ink.size, InkMemory.highlighterSize);
  });

  test('the defaults of the profile apply until a person chooses', () {
    for (final profile in BoardProfile.values) {
      final r = TestRig(profile: profile);
      r.c.run('tool.pen');
      final ink = draw(r);
      final d = r.c.profile.inkDefaults;
      expect(ink.size, (d[K.size]! as num).toDouble(), reason: profile.name);
      expect(ink.color.toHex(), d[K.color], reason: profile.name);
      expect(r.c.settings.ink, const InkMemory(), reason: profile.name);
    }
  });

  test('choosing a colour leaves the width to each profile', () {
    final board = TestRig();
    board.c.setTool('pen', args: {'color': _blue.toHex()});
    final notebook = TestRig(profile: BoardProfile.notebook);
    notebook.c.updateSettings((s) => s.copyWith(ink: board.c.settings.ink));
    notebook.c.run('tool.pen');
    final ink = draw(notebook);
    expect(ink.color, _blue);
    expect(ink.size, 1.6);
  });

  test('a pen in the hand takes what was chosen in another document', () {
    final r = TestRig(profile: BoardProfile.notebook);
    r.c.run('tool.pen');
    r.changes.clear();
    r.c.updateSettings(
      (s) => s.copyWith(
        ink: const InkMemory(brushes: {InkBrush.pen: BrushInk(color: _red)}),
      ),
    );
    expect(r.changes.single.has(EditorChange.tool), isTrue);
    expect(draw(r).color, _red);
  });

  test('a stylus over the select tool writes with the pen as it was left', () {
    final r = TestRig(profile: BoardProfile.notebook);
    r.c.setTool('pen', args: {'color': _blue.toHex(), 'size': 3});
    r.c.run('tool.select');
    final ink = draw(r, kind: PointerKind.stylus);
    expect(ink.color, _blue);
    expect(ink.size, 3);
  });

  test('the memory survives its JSON form, and damage reads as nothing '
      'chosen', () {
    const memory = InkMemory(
      brush: InkBrush.marker,
      brushes: {
        InkBrush.marker: BrushInk(color: _red, size: 8),
        InkBrush.pen: BrushInk(size: 1.5),
      },
    );
    final back = InkMemory.fromJson(jsonDecode(jsonEncode(memory.toJson())));
    expect(back, memory);
    expect(back.hashCode, memory.hashCode);

    expect(InkMemory.fromJson(null), const InkMemory());
    expect(InkMemory.fromJson('blue'), const InkMemory());
    expect(
      InkMemory.fromJson({
        'brush': 'airbrush',
        'brushes': {
          'airbrush': {'color': '#FF0000'},
          'pen': {'color': 7, 'size': -2},
          'pencil': 'soft',
        },
      }),
      const InkMemory(brushes: {InkBrush.pen: BrushInk()}),
    );
  });

  group('saved pens and mixed colours', () {
    const fine = SavedPen(brush: InkBrush.pen, color: _blue, size: 1.5);
    const mark = SavedPen(brush: InkBrush.highlighter, color: _red, size: 16);
    const soft = SavedPen(brush: InkBrush.pencil, color: _red, size: 3);

    test('three pens at most, each once, in the order they were saved', () {
      var ink = const InkMemory().saving(fine).saving(mark).saving(fine);
      expect(ink.saved, [fine, mark]);
      ink = ink.saving(soft);
      const fourth = SavedPen(brush: InkBrush.marker, color: _red, size: 8);
      expect(ink.saving(fourth), same(ink));
      ink = ink.forgetting(mark).saving(fourth);
      expect(ink.saved, [fine, soft, fourth]);
      expect(ink.forgetting(mark), same(ink));
    });

    test('taking one writes with it, and is what the brush remembers', () {
      final r = TestRig(profile: BoardProfile.notebook);
      r.c.updateSettings((s) => s.copyWith(ink: s.ink.saving(fine)));
      r.c.setTool(
        'pen',
        args: {
          'brush': fine.brush.id,
          'color': fine.color.toHex(),
          'size': fine.size,
        },
      );
      final ink = draw(r);
      expect((ink.brush, ink.color, ink.size), (InkBrush.pen, _blue, 1.5));
      r.c.setTool('pen', args: {'color': _red.toHex()});
      expect(r.c.settings.ink.saved, [fine]);
    });

    test('the last mixed colour comes first and the oldest leaves', () {
      var ink = const InkMemory();
      for (var i = 1; i <= 6; i++) {
        ink = ink.mixing(ColorValue(0xFF000000 + i));
      }
      ink = ink.mixing(const ColorValue(0xFF000004));
      expect([for (final c in ink.mixed) c.argb & 0xF], [4, 6, 5, 3]);
    });

    test('they are saved and read back, and what is wrong is left out', () {
      final ink = const InkMemory()
          .saving(fine)
          .saving(mark)
          .mixing(_blue)
          .mixing(_red);
      final json = jsonDecode(jsonEncode(ink.toJson())) as Map<String, Object?>;
      expect(InkMemory.fromJson(json), ink);
      expect(InkMemory.fromJson(json).hashCode, ink.hashCode);
      expect(ink, isNot(const InkMemory().saving(fine)));
      final odd = InkMemory.fromJson({
        'saved': [
          {'brush': 'crayon', 'color': '#FF0000', 'size': 3},
          {'brush': 'pen', 'color': '#FF0000'},
          'pen',
          for (var i = 1; i <= 5; i++)
            {'brush': 'pen', 'color': '#FF0000', 'size': i},
        ],
        'mixed': ['#00FF00', 3, '#00FF00', 'blue'],
      });
      expect([for (final p in odd.saved) p.size], [1, 2, 3]);
      expect(odd.mixed, [const ColorValue(0xFF00FF00)]);
      expect(InkMemory.fromJson({'saved': 'x', 'mixed': 1}), const InkMemory());
    });
  });
}
