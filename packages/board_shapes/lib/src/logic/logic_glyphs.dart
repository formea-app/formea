library;

import 'package:board_core/board_core.dart';

import '../dsl.dart';

const Map<String, String> _glyphs = {
  'D': 'M0 0 V8 H1.6 C6.2 8 6.2 0 1.6 0 Z',
  'Q': 'M0 4 A2.5 4 0 1 1 5 4 A2.5 4 0 1 1 0 4 Z M3 5.8 L5.4 8.6',
  'J': 'M1.2 0 H5 M4.2 0 V5.8 C4.2 8.8 0.4 8.7 0.2 6.4',
  'K': 'M0 0 V8 M5 0 L0 5.2 M1.7 3.6 L5 8',
  '0': 'M0 4 A2.5 4 0 1 1 5 4 A2.5 4 0 1 1 0 4 Z',
  '1': 'M0.8 1.8 L3 0 V8',
  '2': 'M0.3 1.8 C0.8 -0.5 4.8 -0.5 4.8 2.2 C4.8 4.2 1.4 5.6 0 8 H5',
  '3': 'M0.3 0 H4.6 L2 3.2 C5.6 3 5.8 8 2.4 8 C1.3 8 0.5 7.6 0 7',
  '_': 'M0 -2.2 H5',
};

List<UnitDetail> glyphArt(String text, double x, double y) {
  final out = <UnitDetail>[];
  var at = x;
  for (final ch in text.split('')) {
    final svg = _glyphs[ch];
    if (svg == null) {
      throw ArgumentError.value(text, 'text', 'no glyph for "$ch"');
    }
    out.add(
      UnitDetail.path(
        parseUnitSvg(svg).transformed(Affine2(1, 0, 0, 1, at, y)),
        DetailPaint.stroke,
      ),
    );
    if (ch != '_') at += 6.5;
  }
  return out;
}
