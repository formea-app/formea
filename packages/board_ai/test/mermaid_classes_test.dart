import 'package:board_ai/board_ai.dart';
import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import 'support/drawn.dart';

const _readme = '''
---
title: Animal shelter
---
classDiagram
    note "From the shelter's wiki"
    Animal <|-- Duck
    Animal <|-- Fish
    Animal <|-- Zebra
    Animal : +int age
    Animal : +String gender
    Animal: +isMammal() bool
    Animal: +mate()
    class Duck{
        +String beakColor
        +swim()
        +quack()
    }
    class Fish{
        -int sizeInFeet
        -canEat()
    }
    class Zebra{
        +bool is_wild
        +run()
    }
    Shelter "1" *-- "0..*" Animal : houses
    Zebra "1" *-- "4" Leg
    note for Duck "can fly<br>can swim"
''';

void main() {
  test('a README block: every class, member, relation and number is in the '
      'drawing, and nothing is left out', () {
    final d = Drawn(_readme);
    expect(d.notDrawn, isEmpty);
    expect(d.read.elements, 8, reason: 'six classes and two notes');
    expect(d.read.links, 6, reason: 'five relations and the line of a note');
    expect(
      d.node('Animal').text.plainText,
      'Animal\n---\n+int age\n+String gender\n---\n+isMammal() bool\n+mate()',
    );
    expect(d.node('Animal').shape, 'uml.class');
    expect(d.node('Leg').text.plainText, 'Leg');
    expect(
      d.texts,
      containsAll([
        'Animal shelter',
        "From the shelter's wiki",
        'can fly can swim',
        'houses',
        '1',
        '0..*',
        '4',
      ]),
    );
    for (final child in ['Duck', 'Fish', 'Zebra']) {
      final k = d.links.firstWhere((k) => d.endOf(k, start: false) == child);
      expect(d.endOf(k, start: true), 'Animal');
      expect(k.startMarker, Marker.triangleOpen);
      expect(k.endMarker, Marker.none);
    }
    final houses = d.link('houses');
    expect(d.endOf(houses, start: true), 'Shelter');
    expect(d.endOf(houses, start: false), 'Animal');
    expect(houses.startMarker, Marker.diamond);
    expect(houses.textStart.plainText, '1');
    expect(houses.textEnd.plainText, '0..*');
    d.expectClear();
  });

  test('one undo takes all of it away', () {
    final d = Drawn(_readme);
    expect(d.c.document.revision, d.before + 1);
    d.c.undo();
    expect(d.it.ids.any(d.c.document.contains), isFalse);
  });

  test('every kind of relation, both ways round', () {
    final d = Drawn('''
classDiagram
  A <|-- B
  C --|> D
  E *-- F
  G --* H
  I o-- J
  K --o L
  M --> N
  O <-- P
  Q -- R
  S ..> T
  U ..|> V
  W .. X
  Y <--> Z
''');
    expect(d.notDrawn, isEmpty);
    expect(
      [for (final k in d.links) (k.startMarker, k.stroke.dash, k.endMarker)],
      [
        (Marker.triangleOpen, Dash.solid, Marker.none),
        (Marker.none, Dash.solid, Marker.triangleOpen),
        (Marker.diamond, Dash.solid, Marker.none),
        (Marker.none, Dash.solid, Marker.diamond),
        (Marker.diamondOpen, Dash.solid, Marker.none),
        (Marker.none, Dash.solid, Marker.diamondOpen),
        (Marker.none, Dash.solid, Marker.arrowOpen),
        (Marker.arrowOpen, Dash.solid, Marker.none),
        (Marker.none, Dash.solid, Marker.none),
        (Marker.none, Dash.dashed, Marker.arrowOpen),
        (Marker.none, Dash.dashed, Marker.triangleOpen),
        (Marker.none, Dash.dashed, Marker.none),
        (Marker.arrowOpen, Dash.solid, Marker.arrowOpen),
      ],
    );
  });

  test('generics, visibility, static and abstract members, stereotypes and '
      'a name in quotes', () {
    final d = Drawn('''
classDiagram
  class Square~Shape~{
    int id
    List~int~ position
    #Map~String, List~int~~ index
    ~pack() void
    +make()\$ Square
    +area()* double
    +String VERSION\$
    setPoints(List~int~ points)
  }
  class Shape {
    <<interface>>
    +area() double
  }
  class Colour
  <<enumeration>> Colour
  Colour : RED
  class Base["The base class"]
  <<abstract>> Base
''');
    expect(d.notDrawn, isEmpty);
    expect(d.node('Square').text.plainText, '''
Square<Shape>
---
int id
List<int> position
#Map<String, List<int>> index
+String VERSION {static}
---
~pack() void
+make() Square {static}
+area() double {abstract}
setPoints(List<int> points)''');
    expect(d.node('Shape').shape, 'uml.interface');
    expect(
      d.node('Shape').text.plainText,
      '«interface»\nShape\n---\n+area() double',
    );
    expect(d.node('Colour').shape, 'uml.class');
    expect(d.node('Colour').text.plainText, '«enumeration»\nColour\n---\nRED');
    expect(d.node('Base').shape, 'uml.interface');
    expect(d.node('Base').text.plainText, '«abstract»\nThe base class');
  });

  test('no line of a class is broken in two, and the shape holds them '
      'all', () {
    final d = Drawn('''
classDiagram
  class Repository {
    +findAllByOwnerAndCreatedAfter(owner, date) List~Doc~
    +a
    +b
    +c
  }
''');
    final node = d.node('Repository');
    final g = d.c.scene.shapeGeometry(node);
    final text = layoutShapeText(
      node: node,
      def: d.c.shapes.resolve(node.shape),
      geometry: g,
      measurer: d.c.scene.textMeasurer,
    )!;
    expect(text.localContentRect.bottom, lessThanOrEqualTo(node.h));
    expect(node.w, greaterThan(300));
  });

  test('two relations between the same classes, and the ends of several on '
      'one side, never fall on each other; inheritance meets in one '
      'point', () {
    for (final flow in ['TB', 'BT', 'LR', 'RL']) {
      final d = Drawn('''
classDiagram
  direction $flow
  Owner "1" o-- "0..*" Animal : cares for
  Owner "1" --> "1" Animal : prefers
  Animal <|-- Duck
  Animal <|-- Dog
  Dog "1" *-- "4" Leg : has
  Dog ..> Vet : visits
  Dog ..|> Pet
  class Animal {
    +String name
    +int age
    +speak()
  }
''');
      d.expectClear();
      final meet = <String, Set<(String, bool)>>{};
      for (final (i, k) in d.links.indexed) {
        for (final start in [true, false]) {
          final p = d.at(k, start: start);
          final marker = start ? k.startMarker : k.endMarker;
          final key = '${p.x.round()},${p.y.round()}';
          (meet[key] ??= {}).add((
            marker == Marker.triangleOpen ? 'inherits' : '$i',
            true,
          ));
        }
      }
      for (final MapEntry(:key, :value) in meet.entries) {
        expect(value, hasLength(1), reason: '$flow: ends meet at $key');
      }
      final triangles = {
        for (final k in d.links)
          if (d.endOf(k, start: true) == 'Animal') d.at(k, start: true),
      };
      expect(triangles, hasLength(1), reason: flow);
    }
  });

  test('a namespace is a zone that holds its classes', () {
    final d = Drawn('''
classDiagram
  namespace BaseShapes {
    class Triangle
    class Rectangle {
      double width
    }
  }
  Triangle --> Point
''');
    expect(d.notDrawn, isEmpty);
    final zone = d.c.document.node(d.it.zones.single)! as ShapeNode;
    expect(zone.text.plainText, 'BaseShapes');
    expect(d.node('Triangle').parent, zone.id);
    expect(d.node('Rectangle').parent, zone.id);
    expect(d.node('Point').parent, isNot(zone.id));
  });

  test('what is not understood or not drawn is listed, line by line, and '
      'the rest is drawn', () {
    final d = Drawn('''
classDiagram
  A <|-- B
  A ==> C
  click A href "https://example.com"
  classDef warm fill:#f96
  cssClass "A" warm
  style A fill:#f9f
  class D:::warm
  what is this line
  B --> D
''');
    expect(d.notDrawn, [3, 4, 5, 6, 7, 9]);
    expect(d.read.notDrawn.first.text, 'A ==> C');
    expect(d.read.elements, 3);
    expect(d.links, hasLength(2));
    expect(d.texts.join(), isNot(contains('example.com')));
  });

  test('braces that are never closed, with their line', () {
    final e = failure('classDiagram\n  A --> B\n  class C {\n    +x');
    expect(e.problem, MermaidProblem.unclosed);
    expect(e.line, 3);
    expect(e.detail, 'C');
    expect(
      failure('classDiagram\n  namespace N {\n    class C').problem,
      MermaidProblem.unclosed,
    );
  });

  test('nothing to draw, and more than fits', () {
    expect(failure('classDiagram').problem, MermaidProblem.noNodes);
    final odd = failure('classDiagram\n  ??? !!!');
    expect(odd.problem, MermaidProblem.syntax);
    expect(odd.line, 2);
    expect(
      failure(
        [
          'classDiagram',
          for (var i = 0; i <= AiDiagram.maxNodes; i++) 'class C$i',
        ].join('\n'),
      ).problem,
      MermaidProblem.tooManyNodes,
    );
  });

  test('a class that points at itself: a loop beside it, clear of the '
      'rest', () {
    for (final flow in ['TB', 'LR']) {
      final d = Drawn('''
classDiagram
  direction $flow
  Node "1" --> "0..*" Node : children
  Tree --> Node
  Node --> Value
''');
      d.expectClear();
      final loop = d.link('children');
      final a = d.at(loop, start: true), b = d.at(loop, start: false);
      expect(a.distanceTo(b), greaterThan(10), reason: flow);
      expect(d.c.scene.routeOf(loop.id).length, greaterThan(100));
    }
  });
}
