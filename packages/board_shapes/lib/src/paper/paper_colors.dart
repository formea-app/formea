part of 'paper_template.dart';

final class PaperColor {
  const PaperColor(this.id, this.color);

  final String id;

  final ColorValue color;
}

abstract final class PaperColors {
  static const PaperColor white = PaperColor('white', ColorValue(0xFFFFFFFF));

  static const PaperColor cream = PaperColor('cream', ColorValue(0xFFFBF6E9));

  static const PaperColor yellow = PaperColor('yellow', ColorValue(0xFFFFF7C2));

  static const PaperColor dark = PaperColor('dark', ColorValue(0xFF1F2328));

  static const List<PaperColor> all = [white, cream, yellow, dark];

  static PaperColor? resolve(String? id) {
    for (final p in all) {
      if (p.id == id) return p;
    }
    return null;
  }

  static PaperColor? of(ColorValue? color) {
    for (final p in all) {
      if (p.color == color) return p;
    }
    return null;
  }
}
