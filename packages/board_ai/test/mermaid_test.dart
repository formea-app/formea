import 'package:board_ai/board_ai.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

import 'support/drawn.dart' hide failure;

void main() {
  EditorController editor([BoardProfile profile = BoardProfile.diagram]) =>
      EditorController(
        document: Document.blank(profile: profile),
        shapes: StandardShapes.registry(),
      );

  AiDiagram parseMermaid(String source) =>
      (readMermaid(source) as MermaidGraph).graph;

  MermaidError failure(String source) {
    try {
      readMermaid(source);
    } on MermaidError catch (e) {
      return e;
    }
    fail('expected a MermaidError');
  }

  AiDiagramNode node(AiDiagram d, String id) =>
      d.nodes.firstWhere((n) => n.id == id);

  group('flowchart', () {
    test('header, direction and the node shapes', () {
      final d = parseMermaid('''
flowchart LR
  a[Box] --> b(Round)
  b --> c([Pill])
  c --> d[[Sub]]
  d --> e[(Data)]
  e --> f((Circle))
  f --> g{Choice?}
  g --> h{{Prepare}}
  h --> i[/Input/]
  i --> j[/Manual\\]
  j --> k>Flag]
  k --> l
''');
      expect(d.flow, LayoutFlow.right);
      expect(
        {for (final n in d.nodes) n.id: n.shape},
        {
          'a': AiShape.box,
          'b': AiShape.round,
          'c': AiShape.stadium,
          'd': AiShape.subroutine,
          'e': AiShape.cylinder,
          'f': AiShape.circle,
          'g': AiShape.diamond,
          'h': AiShape.hexagon,
          'i': AiShape.parallelogram,
          'j': AiShape.trapezoid,
          'k': AiShape.box,
          'l': AiShape.box,
        },
      );
      expect(node(d, 'g').label, 'Choice?');
      expect(node(d, 'l').label, 'l', reason: 'a bare id is its own label');
      expect(d.edges, hasLength(11));
      expect(d.styles, isEmpty, reason: 'plain arrows carry no style');
    });

    test('every direction word, and none', () {
      LayoutFlow flow(String header) => parseMermaid('$header\nA-->B').flow;
      expect(flow('graph TD'), LayoutFlow.down);
      expect(flow('graph TB'), LayoutFlow.down);
      expect(flow('graph BT'), LayoutFlow.up);
      expect(flow('flowchart RL'), LayoutFlow.left);
      expect(flow('flowchart'), LayoutFlow.down);
      expect(flow('graph LR;'), LayoutFlow.right);
    });

    test('links: lines, ends, labels, lengths, without spaces', () {
      final d = parseMermaid('''
graph TD
  A-->B
  A --- C
  A -.-> D
  A ==> E
  A --o F
  A --x G
  A <--> H
  A -->|yes| I
  A -- no --> J
  A -. maybe .-> K
  A == surely ==> L
  A ----> M
  A-.->N
  A ~~~ O
''');
      AiEdgeStyle? style(String to) =>
          d.styles[d.edges.indexWhere((e) => e.to == to)];
      String label(String to) => d.edges.firstWhere((e) => e.to == to).label;

      expect(style('B'), isNull);
      expect(style('C'), (
        dash: Dash.solid,
        thick: false,
        start: Marker.none,
        end: Marker.none,
      ));
      expect(style('D')!.dash, Dash.dashed);
      expect(style('D')!.end, Marker.arrow);
      expect(style('E')!.thick, isTrue);
      expect(style('F')!.end, Marker.circle);
      expect(style('G')!.end, Marker.slash);
      expect(style('H')!.start, Marker.arrow);
      expect(style('H')!.end, Marker.arrow);
      expect(label('I'), 'yes');
      expect(label('J'), 'no');
      expect(style('J'), isNull);
      expect(label('K'), 'maybe');
      expect(style('K')!.dash, Dash.dashed);
      expect(label('L'), 'surely');
      expect(style('L')!.thick, isTrue);
      expect(style('M'), isNull, reason: 'a longer arrow is an arrow');
      expect(style('N')!.dash, Dash.dashed);
      expect(
        d.edges.any((e) => e.to == 'O'),
        isFalse,
        reason: 'an invisible link draws nothing',
      );
      expect(node(d, 'O').id, 'O', reason: 'but its element exists');
    });

    test('chains, lists with &, and ; between statements', () {
      final d = parseMermaid('graph TD; A --> B --> C; A & B --> D & E');
      expect(
        [for (final e in d.edges) '${e.from}>${e.to}'],
        ['A>B', 'B>C', 'A>D', 'A>E', 'B>D', 'B>E'],
      );
    });

    test('subgraphs become groups; the first one to mention a node keeps '
        'it', () {
      final d = parseMermaid('''
flowchart TB
  client[Browser]
  subgraph edge [Edge network]
    cdn --> lb
  end
  subgraph "Back end"
    lb --> api
    api --> db[(Orders)]
  end
  subgraph plain
    worker
  end
  client --> cdn
''');
      expect(node(d, 'client').group, '');
      expect(node(d, 'cdn').group, 'Edge network');
      expect(node(d, 'lb').group, 'Edge network');
      expect(node(d, 'api').group, 'Back end');
      expect(node(d, 'db').group, 'Back end');
      expect(node(d, 'worker').group, 'plain');
      expect(d.nodes.map((n) => n.id), isNot(contains('edge')));
    });

    test('quoted text, entities, tags, classes and comments', () {
      final d = parseMermaid('''
%% a comment
%%{init: {"theme": "dark"}}%%
flowchart TD
  A["Is it (really) done?"]:::warn --> B["Line one<br/>line two"]
  B --> C["Tom #amp; Jerry #quot;quoted#quot; #35;1"]
  C --> D[<b>Bold</b> text]
  classDef warn fill:#f96
  class A warn
  style B fill:#bbf
  linkStyle 0 stroke:#f00
  click A "https://example.com" "tooltip"
  click B call doSomething()
''');
      expect(node(d, 'A').label, 'Is it (really) done?');
      expect(node(d, 'B').label, 'Line one line two');
      expect(node(d, 'C').label, 'Tom & Jerry "quoted" #1');
      expect(node(d, 'D').label, 'Bold text');
      expect(d.nodes, hasLength(4), reason: 'style lines make no element');
      expect(d.edges, hasLength(3));
    });

    test('names in other scripts, with dashes and dots', () {
      final d = parseMermaid('''
graph LR
  api-gateway --> v1.2
  niño[Niño] --> 東京((東京))
''');
      expect(d.nodes.map((n) => n.id), ['api-gateway', 'v1.2', 'niño', '東京']);
      expect(node(d, '東京').shape, AiShape.circle);
    });

    test('a code fence and front matter around the text', () {
      final d = parseMermaid('''
```mermaid
---
title: Sign-up flow
---
flowchart TD
  A --> B
```
''');
      expect(d.title, 'Sign-up flow');
      expect(d.nodes, hasLength(2));
    });
  });

  group('state diagram', () {
    test('transitions, [*], names, descriptions and kinds', () {
      final d = parseMermaid('''
stateDiagram-v2
  direction LR
  [*] --> Idle
  Idle --> Running : start
  Running --> Idle : stop
  state "Waiting for payment" as Wait
  Running --> Wait
  Wait : up to 30 minutes
  state check <<choice>>
  Wait --> check
  check --> Done : paid
  check --> Idle : expired
  Done --> [*]
  note right of Running : Holds a lock
''');
      expect(d.flow, LayoutFlow.right);
      expect(node(d, 'Idle').shape, AiShape.round);
      expect(node(d, 'Wait').label, 'Waiting for payment up to 30 minutes');
      expect(node(d, 'check').shape, AiShape.choice);
      expect(node(d, 'check').label, '');
      final start = d.nodes.where((n) => n.shape == AiShape.initial);
      final end = d.nodes.where((n) => n.shape == AiShape.terminal);
      expect(start, hasLength(1));
      expect(end, hasLength(1));
      expect(d.edges.firstWhere((e) => e.to == 'Running').label, 'start');
      final note = d.nodes.singleWhere((n) => n.shape == AiShape.note);
      expect(note.label, 'Holds a lock');
      final tie = d.edges.indexWhere((e) => e.from == note.id);
      expect(d.edges[tie].to, 'Running');
      expect(d.styles[tie]!.dash, Dash.dotted);
      expect(d.styles[tie]!.end, Marker.none);
    });

    test('a composite state is a group with its own start', () {
      final d = parseMermaid('''
stateDiagram
  [*] --> Off
  state On {
    [*] --> Warm
    Warm --> Hot
    note left of Hot
      Burns
      fingers
    end note
  }
  Off --> Warm : switch
''');
      expect(node(d, 'Warm').group, 'On');
      expect(node(d, 'Hot').group, 'On');
      expect(node(d, 'Off').group, '');
      expect(d.nodes.where((n) => n.shape == AiShape.initial), hasLength(2));
      expect(d.nodes.map((n) => n.id), isNot(contains('On')));
      expect(
        d.nodes.singleWhere((n) => n.shape == AiShape.note).label,
        'Burns fingers',
      );
    });
  });

  group('refused, with the line', () {
    test('nothing, or too much', () {
      expect(failure('').problem, MermaidProblem.empty);
      expect(failure('\n  %% only a comment\n').problem, MermaidProblem.empty);
      expect(
        failure('graph TD\n${'%' * maxMermaidChars}').problem,
        MermaidProblem.tooLong,
      );
      expect(failure('graph TD').problem, MermaidProblem.noNodes);
    });

    test('other kinds of diagram, by name', () {
      final e = failure('\ngantt\n  section One\n  A task: 2d');
      expect(e.problem, MermaidProblem.unsupportedKind);
      expect(e.detail, 'gantt');
      expect(e.line, 2);
      expect(e.message, contains('Line 2'));
      expect(
        failure('mindmap\n  root').problem,
        MermaidProblem.unsupportedKind,
      );
      expect(failure('just some words').problem, MermaidProblem.noHeader);
      expect(failure('A --> B').problem, MermaidProblem.noHeader);
    });

    test('a line it does not understand stops everything', () {
      final e = failure('graph TD\n  A --> B\n  B -> C\n  C --> D');
      expect(e.problem, MermaidProblem.syntax);
      expect(e.line, 3);
      expect(failure('graph TD\n  A[never closed').line, 2);
      expect(failure('graph TD\n  A -->').problem, MermaidProblem.syntax);
      expect(
        failure('graph TD\n  A -->|open B').problem,
        MermaidProblem.syntax,
      );
      expect(failure('graph TD\n  A --> B\n  end').line, 3);
      expect(
        failure('graph TD\n  A@{ shape: rect }').problem,
        MermaidProblem.unsupported,
      );
      expect(failure('stateDiagram-v2\n  A --> B\n  what is this').line, 3);
      expect(
        failure(
          'stateDiagram-v2\n state A {\n  B --> C\n  --\n  D --> E\n }',
        ).problem,
        MermaidProblem.unsupported,
      );
    });

    test('a block that is never closed', () {
      final e = failure('graph TD\n  subgraph one\n    A --> B');
      expect(e.problem, MermaidProblem.unclosed);
      expect(e.line, 2);
      expect(
        failure('stateDiagram-v2\n  state A {\n   B --> C').problem,
        MermaidProblem.unclosed,
      );
    });

    test('a link to a group as a whole', () {
      final e = failure('''
graph TD
  subgraph api [API]
    a --> b
  end
  client --> api
''');
      expect(e.problem, MermaidProblem.groupLink);
      expect(e.line, 5);
      expect(e.detail, 'api');
      expect(
        failure(
          'stateDiagram-v2\n [*] --> On\n state On {\n  A --> B\n }',
        ).problem,
        MermaidProblem.groupLink,
      );
    });

    test('more elements or links than an answer may hold', () {
      final nodes = [
        'graph TD',
        for (var i = 0; i <= AiDiagram.maxNodes; i++) '  n$i',
      ].join('\n');
      expect(failure(nodes).problem, MermaidProblem.tooManyNodes);
      expect(failure(nodes).line, AiDiagram.maxNodes + 2);
      final edges = [
        'graph TD',
        for (var i = 0; i <= AiDiagram.maxEdges; i++) '  a --> b',
      ].join('\n');
      expect(failure(edges).problem, MermaidProblem.tooManyEdges);
    });

    test('a label is cut, never an error; nothing in it is run', () {
      final d = parseMermaid('graph TD\n  A["${'x' * 500}"] --> B');
      expect(node(d, 'A').label, hasLength(AiDiagram.maxLabel));
      final script = parseMermaid(
        'graph TD\n  A["<script>alert(1)</script>"] --> B\n'
        '  click A href "javascript:alert(1)"',
      );
      expect(node(script, 'A').label, 'alert(1)');
    });
  });

  group('drawn', () {
    test('one transaction; link looks reach the connectors', () {
      final c = editor();
      final revision = c.document.revision;
      final d = parseMermaid('''
graph LR
  A --> B
  B -.-> C
  B ==> D
  B --o E
''');
      final ids = insertAiDiagram(c, d, label: 'Insert diagram').ids;
      expect(c.document.revision, revision + 1);
      final connectors = [
        for (final id in ids)
          if (c.document.node(id) case final ConnectorNode n) n,
      ];
      expect(connectors, hasLength(4));
      expect(connectors[0].props[K.dash], isNull);
      expect(connectors[1].props[K.dash], Dash.dashed.id);
      expect(connectors[2].props[K.strokeW], 3);
      expect(connectors[3].props[K.endMarker], Marker.circle.id);
      c.undo();
      expect(c.document.revision, isNot(revision + 1));
      expect(ids.any(c.document.contains), isFalse);
    });

    Rect2 box(EditorController c, NodeId id) => c.scene.boundsOf(id);

    test('each direction puts the layers where it says, without overlaps', () {
      for (final (word, check) in <(String, bool Function(Rect2, Rect2))>[
        ('TD', (a, b) => b.top >= a.bottom),
        ('BT', (a, b) => b.bottom <= a.top),
        ('LR', (a, b) => b.left >= a.right),
        ('RL', (a, b) => b.right <= a.left),
      ]) {
        final c = editor();
        final d = parseMermaid('''
flowchart $word
  A[Start here] --> B{A long question to answer?}
  B -->|yes, go on| C[Carry on]
  B -->|no| D[Stop]
  C --> E[End]
  D --> E
  E --> A
''');
        final ids = insertAiDiagram(c, d).ids;
        final shapes = ids.take(d.nodes.length).toList();
        final rects = [for (final id in shapes) box(c, id)];
        expect(check(rects[0], rects[1]), isTrue, reason: '$word: A then B');
        expect(check(rects[1], rects[2]), isTrue, reason: '$word: B then C');
        expect(check(rects[2], rects[4]), isTrue, reason: '$word: C then E');
        for (var i = 0; i < rects.length; i++) {
          for (var j = i + 1; j < rects.length; j++) {
            expect(
              rects[i].overlaps(rects[j]),
              isFalse,
              reason: '$word: ${d.nodes[i].id} over ${d.nodes[j].id}',
            );
          }
        }
      }
    });

    test('an arrow to its own element is a loop a person can see, with its '
        'label clear of the element, in every direction', () {
      for (final word in ['TD', 'BT', 'LR', 'RL']) {
        final d = Drawn('''
flowchart $word
  A[Start] --> B{Ready?}
  B -->|wait a bit| B
  B -->|yes| C[(Store)]
  C -->|again| C
  C -->|and again| C
''');
        d.expectClear();
        for (final label in ['wait a bit', 'again', 'and again']) {
          final k = d.link(label);
          final a = d.at(k, start: true), b = d.at(k, start: false);
          expect(a.distanceTo(b), greaterThan(10), reason: '$word $label');
          expect(d.c.scene.routeOf(k.id).length, greaterThan(80));
        }
      }
    });

    test('sideways, two links between the same elements end on the sides '
        'that face each other', () {
      for (final word in ['LR', 'RL']) {
        final d = Drawn('flowchart $word\n A -->|one| B\n A -->|two| B');
        final a = d.node('A').box, b = d.node('B').box;
        final (from, to) = word == 'LR' ? (a.right, b.left) : (a.left, b.right);
        for (final k in d.links) {
          expect(d.at(k, start: true).x, closeTo(from, 1), reason: word);
          expect(d.at(k, start: false).x, closeTo(to, 1), reason: word);
        }
        d.expectClear();
      }
    });

    test('sideways, the layers stand apart by the longest label', () {
      double gapFor(String label) {
        final c = editor();
        final d = parseMermaid('graph LR\n  A -->|$label| B');
        final ids = insertAiDiagram(c, d).ids;
        return box(c, ids[1]).left - box(c, ids[0]).right;
      }

      expect(gapFor('ok'), closeTo(layoutGapY, 2));
      expect(gapFor('a much longer label than fits'), greaterThan(150));
      expect(gapFor('x' * 190), lessThanOrEqualTo(260));
    });

    test('in every direction no arrow runs through a shape that is not '
        'one of its ends, and no label lies over a shape', () {
      for (final word in ['TD', 'BT', 'LR', 'RL']) {
        for (final profile in [BoardProfile.diagram, BoardProfile.board]) {
          final c = editor(profile);
          final d = parseMermaid('''
flowchart $word
  start([Start]) --> cart[Review cart]
  cart -->|next| paid{Paid?}
  paid -->|yes| orders[(Orders)]
  paid -->|no| start
  start --> orders
  orders --> done([Done])
''');
          final ids = insertAiDiagram(c, d).ids;
          final shapes = [
            for (final id in ids)
              if (c.document.node(id) case final ShapeNode n) n,
          ];
          for (final id in ids) {
            final k = c.document.node(id);
            if (k is! ConnectorNode) continue;
            final ends = {
              (k.from as BoundEndpoint).node,
              (k.to as BoundEndpoint).node,
            };
            for (final s in shapes.where((s) => !ends.contains(s.id))) {
              final inside = s.box.inflate(-2);
              var crosses = false;
              for (final line in c.scene.routeOf(k.id).path.flatten()) {
                for (var i = 1; i < line.points.length; i++) {
                  crosses |= _segmentHits(
                    line.points[i - 1],
                    line.points[i],
                    inside,
                  );
                }
              }
              expect(
                crosses,
                isFalse,
                reason:
                    '$word ${profile.id}: "${k.text.plainText}" over '
                    '"${s.text.plainText}"',
              );
            }
            for (final label in c.scene.labelsOf(k.id)) {
              for (final s in shapes) {
                expect(
                  label.plate.overlaps(s.box),
                  isFalse,
                  reason:
                      '$word ${profile.id}: label "${k.text.plainText}" '
                      'over "${s.text.plainText}"',
                );
              }
            }
          }
        }
      }
    });

    test('zones surround their elements in a sideways diagram', () {
      final c = editor();
      final d = parseMermaid('''
graph LR
  subgraph one [First]
    A --> B
  end
  subgraph two [Second]
    C --> D
  end
  B --> C
''');
      final ids = insertAiDiagram(c, d).ids;
      final zones = ids.take(2).map((id) => box(c, id)).toList();
      final shapes = ids.skip(2).take(4).map((id) => box(c, id)).toList();
      for (final i in [0, 1]) {
        expect(zones[0].containsRect(shapes[i]), isTrue);
      }
      for (final i in [2, 3]) {
        expect(zones[1].containsRect(shapes[i]), isTrue);
      }
      expect(zones[0].overlaps(zones[1]), isFalse);
    });
  });
}

bool _segmentHits(Vec2 a, Vec2 b, Rect2 r) {
  var t0 = 0.0, t1 = 1.0;
  bool clip(double p, double q) {
    if (p == 0) return q >= 0;
    final t = q / p;
    if (p < 0) {
      if (t > t1) return false;
      if (t > t0) t0 = t;
    } else {
      if (t < t0) return false;
      if (t < t1) t1 = t;
    }
    return true;
  }

  final dx = b.x - a.x, dy = b.y - a.y;
  return clip(-dx, a.x - r.left) &&
      clip(dx, r.right - a.x) &&
      clip(-dy, a.y - r.top) &&
      clip(dy, r.bottom - a.y) &&
      t0 < t1;
}
