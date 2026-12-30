import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

const Map<String, String> _released = {
  'plain': 'plain',
  'linen': 'plain',
  'ribbon': 'plain',
  'marble': 'plain',
  'bands': 'geometric',
  'circles': 'geometric',
  'sunrise': 'geometric',
  'mountains': 'geometric',
  'tiles': 'geometric',
  'terrazzo': 'pattern',
  'waves': 'pattern',
  'constellation': 'pattern',
  'halftone': 'pattern',
  'chevron': 'pattern',
};

const List<(double, double)> _sizes = [
  (96, 128),
  (480, 640),
  (200, 200),
  (64, 150),
];

List<ColorValue> _colours(List<ShapeDetail> details) => [
  for (final d in details)
    for (final p in [d.fill, d.stroke])
      ...switch (p) {
        ArtColor(:final color) => [color],
        ArtLinearGradient(:final colors) => colors,
        ArtRadialGradient(:final colors) => colors,
        null => const <ColorValue>[],
      },
];

void main() {
  test('at least twelve designs in the three groups, ids released', () {
    final ids = [for (final d in CoverDesigns.all) d.id];
    expect(ids.length, greaterThanOrEqualTo(12));
    expect(ids.toSet().length, ids.length);
    expect(ids.toSet(), containsAll(_released.keys));
    for (final d in CoverDesigns.all) {
      expect(CoverDesigns.groups, contains(d.group), reason: d.id);
      if (_released[d.id] case final group?) {
        expect(d.group, group, reason: d.id);
      }
      expect(CoverDesigns.resolve(d.id), same(d));
    }
    for (final g in CoverDesigns.groups) {
      expect(CoverDesigns.all.where((d) => d.group == g), isNotEmpty);
    }
    expect(CoverDesigns.resolve(null), isNull);
    expect(CoverDesigns.resolve('no.such.cover'), isNull);
  });

  test('defaults come from the palette; title areas sit on the front', () {
    for (final d in CoverDesigns.all) {
      expect(CoverDesigns.palette, contains(d.defaultColor), reason: d.id);
      final a = d.titleArea;
      if (a == null) continue;
      expect(a.left, greaterThanOrEqualTo(CoverDesigns.spineFraction));
      expect(a.right, lessThanOrEqualTo(1));
      expect(a.top, greaterThanOrEqualTo(0));
      expect(a.bottom, lessThanOrEqualTo(1));
      expect(a.width, greaterThan(0.5), reason: '${d.id}: room for a title');
    }
  });

  test('every design, colour and size: a full ground first, all inside', () {
    for (final d in CoverDesigns.all) {
      for (final (w, h) in _sizes) {
        for (final colour in CoverDesigns.palette) {
          final details = d.build(w, h, colour);
          final why = '${d.id} at $w×$h in ${colour.toHex()}';
          expect(details.length, inInclusiveRange(2, 12), reason: why);
          final ground = details.first;
          expect(ground.fill, isNotNull, reason: why);
          expect(ground.path.bounds, Rect2.fromLTWH(0, 0, w, h), reason: why);
          var commands = 0;
          for (final detail in details) {
            expect(detail.paint, DetailPaint.art, reason: why);
            commands += detail.path.commands.length;
            if (detail.path.isEmpty) continue;
            final b = detail.path.bounds;
            expect(b.left, greaterThanOrEqualTo(-0.5), reason: '$why: $b');
            expect(b.top, greaterThanOrEqualTo(-0.5), reason: '$why: $b');
            expect(b.right, lessThanOrEqualTo(w + 0.5), reason: '$why: $b');
            expect(b.bottom, lessThanOrEqualTo(h + 0.5), reason: '$why: $b');
          }
          expect(commands, lessThan(8000), reason: why);
        }
      }
    }
  });

  test('a design follows its colour and is the same every time', () {
    for (final d in CoverDesigns.all) {
      final seen = <String>{};
      for (final colour in CoverDesigns.palette) {
        final a = _colours(d.build(96, 128, colour));
        final b = _colours(d.build(96, 128, colour));
        expect(a, b, reason: d.id);
        seen.add(a.map((c) => c.toHex()).join(','));
      }
      expect(seen.length, CoverDesigns.palette.length, reason: d.id);
      final first = d.build(300, 400, d.defaultColor);
      final again = d.build(300, 400, d.defaultColor);
      for (var i = 0; i < first.length; i++) {
        expect(first[i].path, again[i].path, reason: d.id);
      }
    }
  });

  test('coverShade mixes towards white or black and keeps alpha', () {
    const c = ColorValue(0x80204060);
    expect(coverShade(c, 0), c);
    expect(coverShade(c, 1), const ColorValue(0x80FFFFFF));
    expect(coverShade(c, -1), const ColorValue(0x80000000));
    expect(coverShade(c, 0.5).red, (0x20 + (255 - 0x20) * 0.5).round());
    expect(coverShade(c, -0.5).blue, (0x60 * 0.5).round());
  });
}
