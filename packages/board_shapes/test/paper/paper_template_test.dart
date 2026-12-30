import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

const Map<String, String> _released = {
  'blank': 'basic',
  'dots': 'basic',
  'grid.small': 'basic',
  'grid.large': 'basic',
  'ruled.narrow': 'basic',
  'ruled.wide': 'basic',
  'cornell': 'writing',
  'legal': 'writing',
  'column.one': 'writing',
  'column.two': 'writing',
  'todo': 'planner',
  'day': 'planner',
  'week': 'planner',
  'month': 'planner',
  'engineering': 'technical',
  'isometric': 'technical',
  'hex': 'technical',
  'music.staff': 'music',
  'music.tab': 'music',
  'music.staffTab': 'music',
};

final Map<String, Vec2> _sizes = {
  'a4': PaperSize.a4.size(),
  'letter': PaperSize.letter.size(),
  'a5': PaperSize.a5.size(),
  'pocket': PaperSize.pocket.size(),
  'a4 landscape': PaperSize.a4.size(landscape: true),
};

Rect2? _union(List<ShapeDetail> details) {
  Rect2? r;
  for (final d in details) {
    if (d.path.isEmpty) continue;
    final b = d.path.bounds;
    r = r == null ? b : r.union(b);
  }
  return r;
}

int _commands(List<ShapeDetail> details) =>
    details.fold(0, (n, d) => n + d.path.commands.length);

Set<ColorValue> _colours(List<ShapeDetail> details) => {
  for (final d in details)
    for (final p in [d.stroke, d.fill])
      if (p case ArtColor(:final color)) color,
};

void main() {
  test('the writing lines a paper tells are the ones it draws', () {
    for (final t in PaperTemplates.all) {
      for (final size in _sizes.values) {
        final c = PaperContext(size.x, size.y);
        final lines = t.linesOf(c);
        if (t.group == 'basic' && t.id != 'blank' || t.group == 'writing') {
          expect(lines, isNotNull, reason: t.id);
        }
        if (lines == null) continue;
        final drawn = {
          for (final d in t.build(c))
            for (final p in d.path.commands)
              if (p is MoveTo) p.p.y.toStringAsFixed(2),
        };
        for (var k = 0; k < 3; k++) {
          final y = lines.first + k * lines.spacing;
          expect(drawn, contains(y.toStringAsFixed(2)), reason: '${t.id} $k');
        }
      }
    }
  });

  test('ids are unique, released and grouped', () {
    final ids = [for (final t in PaperTemplates.all) t.id];
    expect(ids.toSet().length, ids.length);
    expect(ids.toSet(), containsAll(_released.keys));
    for (final t in PaperTemplates.all) {
      expect(PaperTemplates.groups, contains(t.group), reason: t.id);
      if (_released[t.id] case final group?) {
        expect(t.group, group, reason: t.id);
      }
      expect(PaperTemplates.resolve(t.id), same(t));
    }
    expect(PaperTemplates.resolve(null), isNull);
    expect(PaperTemplates.resolve('no.such.paper'), isNull);
  });

  test('templates are listed grouped, in the order of the groups', () {
    final groups = [for (final t in PaperTemplates.all) t.group];
    var last = 0;
    for (final g in groups) {
      final i = PaperTemplates.groups.indexOf(g);
      expect(i, greaterThanOrEqualTo(last));
      last = i;
    }
  });

  test('blank draws nothing; every other template draws something', () {
    for (final t in PaperTemplates.all) {
      for (final MapEntry(key: name, value: size) in _sizes.entries) {
        final details = t.build(PaperContext(size.x, size.y));
        if (t.id == PaperTemplates.blank) {
          expect(details, isEmpty);
        } else {
          expect(details, isNotEmpty, reason: '${t.id} on $name');
        }
      }
    }
  });

  test('only art details, few of them, a bounded number of commands', () {
    for (final t in PaperTemplates.all) {
      for (final MapEntry(key: name, value: size) in _sizes.entries) {
        final details = t.build(PaperContext(size.x, size.y));
        expect(details.length, lessThanOrEqualTo(12), reason: t.id);
        for (final d in details) {
          expect(d.paint, DetailPaint.art, reason: t.id);
          expect(d.stroke != null || d.fill != null, isTrue, reason: t.id);
          expect(
            d.stroke is ArtColor? && d.fill is ArtColor?,
            isTrue,
            reason: '${t.id}: rulings carry no gradients',
          );
          expect(d.opacity, 1, reason: '${t.id}: no opacity layers');
        }
        expect(_commands(details), lessThan(12000), reason: '${t.id} on $name');
      }
    }
  });

  test('everything lies inside the sheet, centred left to right', () {
    for (final t in PaperTemplates.all) {
      for (final MapEntry(key: name, value: size) in _sizes.entries) {
        for (final paper in PaperColors.all) {
          final c = PaperContext(size.x, size.y, background: paper.color);
          final details = t.build(c);
          for (final d in details) {
            final b = d.path.bounds;
            final why = '${t.id} on $name: $b';
            expect(b.left, greaterThanOrEqualTo(-0.5), reason: why);
            expect(b.top, greaterThanOrEqualTo(-0.5), reason: why);
            expect(b.right, lessThanOrEqualTo(size.x + 0.5), reason: why);
            expect(b.bottom, lessThanOrEqualTo(size.y + 0.5), reason: why);
          }
          final all = _union(details);
          if (all == null) continue;
          expect(
            all.left,
            closeTo(size.x - all.right, 0.01),
            reason: '${t.id} on $name: even side margins',
          );
        }
      }
    }
  });

  test('fields of cells keep equal top and bottom margins', () {
    const fields = [
      'dots',
      'grid.small',
      'grid.large',
      'engineering',
      'isometric',
      'hex',
      'music.staff',
      'music.tab',
      'music.staffTab',
    ];
    for (final id in fields) {
      for (final MapEntry(key: name, value: size) in _sizes.entries) {
        final all = _union(
          PaperTemplates.resolve(id)!.build(PaperContext(size.x, size.y)),
        )!;
        expect(
          all.top,
          closeTo(size.y - all.bottom, 0.01),
          reason: '$id on $name',
        );
        expect(all.top, greaterThan(18), reason: '$id on $name');
      }
    }
  });

  test('spacings are physical: the same on A4 and on a phone sheet', () {
    List<double> ys(String id, Vec2 size) => [
      for (final c in PaperTemplates.resolve(
        id,
      )!.build(PaperContext(size.x, size.y)).first.path.commands)
        if (c case MoveTo(:final p)) p.y,
    ];
    for (final (id, gap) in [('ruled.narrow', 18.0), ('ruled.wide', 25.5)]) {
      for (final size in [PaperSize.a4.size(), PaperSize.pocket.size()]) {
        final y = ys(id, size);
        for (var i = 1; i < y.length; i++) {
          expect(y[i] - y[i - 1], closeTo(gap, 1e-9));
        }
      }
    }
  });

  test('rulings turn light on dark paper', () {
    for (final t in PaperTemplates.all) {
      if (t.id == PaperTemplates.blank) continue;
      final light = _colours(t.build(const PaperContext(595, 842)));
      final dark = _colours(
        t.build(PaperContext(595, 842, background: PaperColors.dark.color)),
      );
      expect(dark.intersection(light), isEmpty, reason: t.id);
      for (final colour in dark) {
        final lightness = PaperContext(1, 1, background: colour).lightness;
        expect(lightness, greaterThan(0.5), reason: t.id);
      }
    }
  });

  test('paper colours have their released ids and colours', () {
    expect(
      {for (final p in PaperColors.all) p.id: p.color.toHex()},
      {
        'white': '#FFFFFF',
        'cream': '#FBF6E9',
        'yellow': '#FFF7C2',
        'dark': '#1F2328',
      },
    );
    expect(PaperColors.resolve('cream'), same(PaperColors.cream));
    expect(PaperColors.resolve('purple'), isNull);
    expect(
      PaperColors.of(const ColorValue(0xFF1F2328)),
      same(PaperColors.dark),
    );
    expect(PaperColors.of(const ColorValue(0xFF123456)), isNull);
    expect(
      PaperContext(1, 1, background: PaperColors.dark.color).isDark,
      isTrue,
    );
    for (final p in [
      PaperColors.white,
      PaperColors.cream,
      PaperColors.yellow,
    ]) {
      expect(PaperContext(1, 1, background: p.color).isDark, isFalse);
    }
  });
}
