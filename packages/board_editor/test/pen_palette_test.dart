import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

void main() {
  test('the pen has every colour of the shapes, black, blue and red first', () {
    for (final p in BoardProfile.values) {
      final style = ProfileSpec.of(p).style;
      expect(style.penPalette.toSet(), style.shapePalette.toSet());
      expect(style.inkPalette(InkBrush.pencil), style.penPalette);
      expect(
        [for (final c in style.penPalette.take(3)) c.toHex()],
        ['#1F2328', '#2F6FED', '#E5484D'],
      );
    }
  });

  test('the highlighter starts with its yellow and leaves out what cannot '
      'highlight', () {
    final colors = ProfileSpec.of(
      BoardProfile.notebook,
    ).style.inkPalette(InkBrush.highlighter);
    expect(colors.first, InkMemory.highlighterColor);
    expect(colors, isNot(contains(ColorValue.ink)));
    expect(colors.toSet(), hasLength(colors.length));
  });
}
