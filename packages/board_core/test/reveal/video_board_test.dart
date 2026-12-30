import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

double _luma(ColorValue c) =>
    (0.2126 * c.red + 0.7152 * c.green + 0.0722 * c.blue) / 255;

void main() {
  test('the whiteboard and the green screen keep every colour', () {
    for (final board in [VideoBoard.whiteboard, VideoBoard.greenScreen]) {
      expect(board.inkMatrix, isNull);
      expect(board.isDark, isFalse);
      for (final c in const [
        ColorValue.black,
        ColorValue.white,
        ColorValue(0x80E53935),
      ]) {
        expect(board.inkColor(c), c);
      }
    }
    expect(VideoBoard.whiteboard.background, isNull);
    expect(VideoBoard.greenScreen.background, const ColorValue(0xFF00B140));
  });

  for (final board in [VideoBoard.chalkboard, VideoBoard.glass]) {
    group(board.name, () {
      test('the board itself is dark', () {
        expect(_luma(board.background!), lessThan(0.2));
      });

      test('near-black ink becomes near-white', () {
        for (final c in const [
          ColorValue.black,
          ColorValue.ink,
          ColorValue(0xFF1A1A1A),
          ColorValue(0xFF2B2B2B),
        ]) {
          expect(_luma(board.inkColor(c)), greaterThan(0.75), reason: '$c');
        }
      });

      test('white disappears into the board; greys are turned around', () {
        expect(board.inkColor(ColorValue.white).argb & 0xFFFFFF, 0);
        final grey = board.inkColor(const ColorValue(0xFF404040));
        expect(grey.red, grey.green);
        expect(grey.green, grey.blue);
        expect(grey.red, greaterThan(170));
      });

      test('every dark colour ends up light enough to read', () {
        for (final c in const [
          ColorValue(0xFF0D47A1),
          ColorValue(0xFF1B5E20),
          ColorValue(0xFFB71C1C),
          ColorValue(0xFF4A148C),
          ColorValue(0xFF3E2723),
        ]) {
          final mapped = board.inkColor(c);
          expect(
            _luma(mapped) - _luma(board.background!),
            greaterThan(0.3),
            reason: '$c -> $mapped',
          );
        }
      });

      test('hue is kept: blue stays blue, red stays red', () {
        final blue = board.inkColor(const ColorValue(0xFF1565C0));
        expect(blue.blue, greaterThan(blue.red));
        expect(blue.blue, greaterThanOrEqualTo(blue.green));
        final red = board.inkColor(const ColorValue(0xFFC62828));
        expect(red.red, greaterThan(red.green));
        expect(red.red, greaterThan(red.blue));
      });

      test('alpha is untouched', () {
        expect(board.inkColor(const ColorValue(0x40000000)).alpha, 0x40);
        expect(board.inkMatrix!.sublist(15), [0, 0, 0, 1, 0]);
      });
    });
  }

  test('chalk is pastel, glass is vivid', () {
    const blue = ColorValue(0xFF1565C0);
    int spread(ColorValue c) =>
        [c.red, c.green, c.blue].reduce((a, b) => a > b ? a : b) -
        [c.red, c.green, c.blue].reduce((a, b) => a < b ? a : b);
    expect(
      spread(VideoBoard.glass.inkColor(blue)),
      greaterThan(spread(VideoBoard.chalkboard.inkColor(blue))),
    );
    expect(VideoBoard.chalkboard.inkColor(ColorValue.black).red, lessThan(255));
    expect(VideoBoard.glass.inkColor(ColorValue.black).red, 255);
  });
}
