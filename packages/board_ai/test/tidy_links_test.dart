import 'package:test/test.dart';

import 'support/drawn.dart';

const String _around = '''
  subgraph Uno
    a1 --> a2 --> a3
    a1 -->|salta| a3
    a3 -->|vuelve| a1
  end
  subgraph Dos
    b1 --> b2 --> b3
    b1 -->|salta| b3
    b3 -->|vuelve| b1
  end
  a1 --> b1
''';

void main() {
  test('no link runs along the border of a frame, nor does a label lie on '
      'it', () {
    for (final flow in ['TD', 'BT', 'LR', 'RL']) {
      final d = Drawn('flowchart $flow\n$_around');
      expect(d.it.zones, hasLength(2), reason: flow);
      for (final zone in d.it.zones) {
        final b = d.c.scene.frameOf(zone);
        for (final k in d.links) {
          final p = d.c.scene.routeOf(k.id).points;
          for (var i = 1; i < p.length; i++) {
            final level = p[i].y == p[i - 1].y;
            final (at, lo, hi) = level
                ? (p[i].y, b.left, b.right)
                : (p[i].x, b.top, b.bottom);
            final (from, to) = level
                ? (p[i - 1].x, p[i].x)
                : (p[i - 1].y, p[i].y);
            final along =
                (from < to ? from : to) < hi && (from < to ? to : from) > lo;
            if (!along) continue;
            for (final border
                in level ? [b.top, b.bottom] : [b.left, b.right]) {
              expect(
                (at - border).abs(),
                greaterThanOrEqualTo(8),
                reason: '$flow: "${k.text.plainText}" beside a frame',
              );
            }
          }
          for (final l in d.c.scene.labelsOf(k.id)) {
            expect(
              b.overlaps(l.plate) && !b.containsRect(l.plate),
              isFalse,
              reason: '$flow: "${k.text.plainText}" on a border',
            );
          }
        }
      }
    }
  });

  test('a link alone on its side goes level with its other end: a straight '
      'line, not a tiny step', () {
    final d = Drawn('''
classDiagram
  direction LR
  Duena --> Animal : cuida
  Animal <|-- Pato
  Animal <|-- Perro
  Perro --> Pata
  Perro --> Mascota
  Perro --> Veterinaria
  note for Perro "Ladra de noche"
''');
    final note = d.links.singleWhere(
      (k) => [
        d.endOf(k, start: true),
        d.endOf(k, start: false),
      ].any((n) => d.node(n).text.plainText == 'Ladra de noche'),
    );
    expect(d.c.scene.routeOf(note.id).points, hasLength(2));
  });
}
