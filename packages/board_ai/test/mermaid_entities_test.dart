import 'package:board_ai/board_ai.dart';
import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import 'support/drawn.dart';

const _readme = '''
```mermaid
erDiagram
    CUSTOMER ||--o{ ORDER : places
    CUSTOMER {
        string name
        string custNumber PK
        string sector "public or private"
    }
    ORDER ||--|{ LINE-ITEM : contains
    ORDER {
        int orderNumber PK
        string deliveryAddress
    }
    LINE-ITEM {
        string productCode PK, FK
        int quantity
        float pricePerUnit
    }
    CUSTOMER }|..|{ DELIVERY-ADDRESS : uses
```
''';

void main() {
  test('a README block: every table, column, relationship and cardinality is '
      'in the drawing', () {
    final d = Drawn(_readme);
    expect(d.notDrawn, isEmpty);
    expect(d.read.elements, 4);
    expect(d.read.links, 3);
    for (final s in d.it.elements.keys) {
      expect(d.node(s).shape, 'er.entity');
    }
    expect(
      d.node('CUSTOMER').text.plainText,
      'CUSTOMER\n---\nstring name\nstring custNumber PK\n'
      'string sector (public or private)',
    );
    expect(
      d.node('LINE-ITEM').text.plainText,
      'LINE-ITEM\n---\nstring productCode PK, FK\nint quantity\n'
      'float pricePerUnit',
    );
    expect(d.node('DELIVERY-ADDRESS').text.plainText, 'DELIVERY-ADDRESS');
    final places = d.link('places');
    expect(d.endOf(places, start: true), 'CUSTOMER');
    expect(d.endOf(places, start: false), 'ORDER');
    expect(places.startMarker, Marker.crowOne);
    expect(places.endMarker, Marker.crowZeroOrMany);
    expect(places.stroke.dash, Dash.solid);
    final uses = d.link('uses');
    expect(uses.startMarker, Marker.crowOneOrMany);
    expect(uses.endMarker, Marker.crowOneOrMany);
    expect(uses.stroke.dash, Dash.dashed);
    d.expectClear();
  });

  test('every cardinality, in symbols and in words', () {
    final symbols = Drawn('''
erDiagram
  A |o--o| B : a
  C ||--|| D : b
  E }o--o{ F : c
  G }|--|{ H : d
  I ||..o{ J : e
''');
    expect(
      [for (final k in symbols.links) (k.startMarker, k.endMarker)],
      [
        (Marker.crowZeroOrOne, Marker.crowZeroOrOne),
        (Marker.crowOne, Marker.crowOne),
        (Marker.crowZeroOrMany, Marker.crowZeroOrMany),
        (Marker.crowOneOrMany, Marker.crowOneOrMany),
        (Marker.crowOne, Marker.crowZeroOrMany),
      ],
    );
    final words = Drawn('''
erDiagram
  A zero or one to one or zero B : a
  C only one to 1 D : b
  E zero or more to many(0) F : c
  G one or more to 1+ H : d
  I 1 optionally to 0+ J : e
''');
    expect(words.notDrawn, isEmpty);
    expect(
      [
        for (final k in words.links)
          (k.startMarker, k.stroke.dash, k.endMarker),
      ],
      [
        for (final k in symbols.links)
          (k.startMarker, k.stroke.dash, k.endMarker),
      ],
    );
  });

  test('names in quotes and names to show, columns on one line, keys '
      'without a space, no label', () {
    final d = Drawn('''
erDiagram
  p["Person at work"] { string first string last }
  "Bank account" {
    varchar(34) iban PK,UK "as printed"
    int[] limits
  }
  p ||--o{ "Bank account" : ""
  p ||--o| p : manages
''');
    expect(d.notDrawn, isEmpty);
    expect(
      d.node('p').text.plainText,
      'Person at work\n---\nstring first\nstring last',
    );
    expect(
      d.node('Bank account').text.plainText,
      'Bank account\n---\nvarchar(34) iban PK, UK (as printed)\nint[] limits',
    );
    expect(d.links, hasLength(2));
    d.expectClear();
  });

  test('a table that many others point at: every relationship has its own '
      'place, in every direction', () {
    for (final flow in ['TB', 'BT', 'LR', 'RL']) {
      final d = Drawn('''
erDiagram
  direction $flow
  USER ||--o{ POST : writes
  USER ||--o{ LIKE : gives
  USER |o--o{ SESSION : opens
  USER ||--|{ ADDRESS : has
  USER ||--o{ INVOICE : pays
  USER { int id PK }
''');
      d.expectClear();
      final starts = [for (final k in d.links) d.at(k, start: true)];
      for (final (i, a) in starts.indexed) {
        for (final b in starts.skip(i + 1)) {
          expect(a.distanceTo(b), greaterThan(24), reason: flow);
        }
      }
      final runs = <(double, double, double)>[];
      final sideways = flow == 'LR' || flow == 'RL';
      for (final k in d.links) {
        final p = [
          for (final line in d.c.scene.routeOf(k.id).path.flatten())
            ...line.points,
        ];
        for (var i = 1; i < p.length; i++) {
          final a = p[i - 1], b = p[i];
          final (s, t) = sideways ? (a.x, b.x) : (a.y, b.y);
          final (u, v) = sideways ? (a.y, b.y) : (a.x, b.x);
          if ((s - t).abs() > .01 || (u - v).abs() < 12) continue;
          runs.add((s, u < v ? u : v, u < v ? v : u));
        }
      }
      for (final (i, a) in runs.indexed) {
        for (final b in runs.skip(i + 1)) {
          if ((a.$1 - b.$1).abs() > 2) continue;
          expect(
            a.$2 < b.$3 && b.$2 < a.$3,
            isFalse,
            reason: '$flow: two links on one line at ${a.$1}',
          );
        }
      }
    }
  });

  test('what is not understood is listed and the rest is drawn', () {
    final d = Drawn('''
erDiagram
  A ||--o{ B : has
  A >>--<< C : what
  B {
    int id PK
    lonely
    string name
  }
  classDef big font-size:30px
  D:::big ||--|| A : is
''');
    expect(d.notDrawn, [3, 6, 9]);
    expect(d.it.elements.keys, ['A', 'B', 'D']);
    expect(d.node('B').text.plainText, 'B\n---\nint id PK\nstring name');
  });

  test('a block that is never closed, and too much', () {
    final e = failure('erDiagram\n  A {\n    int id');
    expect(e.problem, MermaidProblem.unclosed);
    expect(e.line, 2);
    expect(
      failure(
        [
          'erDiagram',
          for (var i = 0; i <= AiDiagram.maxEdges; i++) 'A ||--o{ B : r$i',
        ].join('\n'),
      ).problem,
      MermaidProblem.tooManyEdges,
    );
  });
}
