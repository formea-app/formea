import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import 'support/test_rig.dart';

void main() {
  test('the eraser and back to the pen as it was', () {
    final r = TestRig(profile: BoardProfile.notebook);
    r.c.setTool('pen', args: {'color': '#2F6FED', 'size': 5});
    r.c.stylusAction(StylusAction.swapEraser);
    expect(r.c.toolId, 'eraser');
    r.c.stylusAction(StylusAction.swapEraser);
    expect(r.c.toolId, 'pen');
    expect(r.c.toolArgs, {'brush': 'pen', 'color': '#2F6FED', 'size': 5.0});
  });

  test('from any other tool, and back to it with what it was armed with', () {
    final r = TestRig();
    r.c.setTool('shape', args: {'shape': 'basic.ellipse'});
    r.c.stylusAction(StylusAction.swapEraser);
    expect(r.c.toolId, 'eraser');
    r.c.stylusAction(StylusAction.swapEraser);
    expect((r.c.toolId, r.c.toolArgs['shape']), ('shape', 'basic.ellipse'));
  });

  test('the pen, when the eraser is the first tool there was', () {
    final r = TestRig(profile: BoardProfile.notebook);
    final first = r.c.toolId;
    r.c.setTool('eraser');
    r.c.stylusAction(StylusAction.swapEraser);
    expect(r.c.toolId, first);
  });

  test('the tool before, to and fro, and colours chosen since stay', () {
    final r = TestRig(profile: BoardProfile.notebook);
    r.c
      ..setTool('pen', args: {'color': '#2F6FED'})
      ..run('tool.lasso')
      ..stylusAction(StylusAction.lastTool);
    expect(r.c.toolId, 'pen');
    r.c.setTool('pen', args: {'color': '#E5484D'});
    r.c.stylusAction(StylusAction.lastTool);
    expect(r.c.commands['tool.lasso']!.isChecked!(r.c), isTrue);
    r.c.stylusAction(StylusAction.lastTool);
    expect((r.c.toolId, r.c.toolArgs['color']), ('pen', '#E5484D'));
  });

  test('the palette takes the pen and asks for its colours', () {
    final r = TestRig(profile: BoardProfile.notebook);
    r.c
      ..setTool('eraser')
      ..stylusAction(StylusAction.palette);
    expect(r.c.toolId, 'pen');
    expect(r.requests.whereType<PenPaletteRequest>(), hasLength(1));
  });

  test('nothing happens in the middle of a stroke', () {
    final r = TestRig(profile: BoardProfile.notebook);
    r.c.setTool('pen');
    r.down(const Vec2(100, 100));
    r.move(const Vec2(150, 120));
    r.c.stylusAction(StylusAction.swapEraser);
    expect(r.c.toolId, 'pen');
    r.up(const Vec2(200, 140));
    expect(r.doc.allNodes.whereType<InkNode>(), hasLength(1));
  });
}
