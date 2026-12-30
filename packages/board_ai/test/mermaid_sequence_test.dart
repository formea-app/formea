import 'package:board_ai/board_ai.dart';
import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import 'support/drawn.dart';

const _readme = '''
sequenceDiagram
    autonumber
    actor U as User
    participant W as Web app
    participant api-gateway
    participant D as Database
    Note over U,W: The session is open
    U->>+W: Save the order
    W->>+api-gateway: POST /orders
    loop until it answers
        api-gateway->>D: INSERT
        alt it is new
            D-->>api-gateway: id 1042
        else it was there already
            D--xapi-gateway: conflict
        end
    end
    api-gateway-->>-W: 201
    W->>W: Update the list
    W-->>-U: Saved
    Note right of D: Kept for ten years
''';

void main() {
  test('a README block with a loop and an alternative: every participant, '
      'message, condition and note is in the drawing', () {
    final d = Drawn(_readme);
    expect(d.notDrawn, isEmpty);
    expect(d.read.links, 8);
    expect(d.read.elements, 8, reason: 'four lifelines, two notes, 2 frames');
    for (final id in ['U', 'W', 'api-gateway', 'D']) {
      expect(d.node(id).shape, 'uml.lifeline');
    }
    expect(d.node('U').text.plainText, 'User');
    expect(d.node('api-gateway').text.plainText, 'api-gateway');
    expect(
      d.texts,
      containsAll([
        'The session is open',
        '1. Save the order',
        '2. POST /orders',
        'loop',
        '[until it answers]',
        '3. INSERT',
        'alt',
        '[it is new]',
        '4. id 1042',
        '[it was there already]',
        '5. conflict',
        '6. 201',
        '7. Update the list',
        '8. Saved',
        'Kept for ten years',
      ]),
    );
    expect(d.shapes.where((s) => s.shape == 'uml.actor'), hasLength(1));
    final ys = [for (final k in d.links) d.at(k, start: true).y];
    for (var i = 1; i < d.read.links; i++) {
      expect(ys[i], greaterThan(ys[i - 1]));
    }
  });

  test('one undo takes all of it away', () {
    final d = Drawn(_readme);
    expect(d.c.document.revision, d.before + 1);
    expect(d.c.selection.length, d.it.ids.length);
    d.c.undo();
    expect(d.it.ids.any(d.c.document.contains), isFalse);
  });

  test('messages are level, end on the lines or on the activations, and stay '
      'attached and level when a lifeline moves', () {
    final d = Drawn(_readme);
    final c = d.c;
    final level = [
      for (final k in d.links)
        if (d.endOfLine(k, start: true) != d.endOfLine(k, start: false)) k.id,
    ];
    expect(level, hasLength(7));
    double y(NodeId id, {required bool start}) =>
        c.scene.endpointPosition(id, start: start).y;
    final before = {for (final id in level) id: y(id, start: true)};
    for (final id in level) {
      expect(y(id, start: false), closeTo(before[id]!, 1e-3));
    }
    c.select([d.node('D').id]);
    c.moveSelectionBy(const Vec2(120, 0));
    for (final id in level) {
      expect(y(id, start: true), closeTo(before[id]!, 1e-3));
      expect(y(id, start: false), closeTo(before[id]!, 1e-3));
    }
    final insert = d.link('3. INSERT');
    final line = d.node('D');
    expect(d.at(insert, start: false).x, closeTo(line.x + line.w / 2, .5));
  });

  test('the ten arrows', () {
    final d = Drawn('''
sequenceDiagram
  A->B: a
  A-->B: b
  A->>B: c
  A-->>B: d
  A<<->>B: e
  A<<-->>B: f
  A-xB: g
  A--xB: h
  A-)B: i
  A--)B: j
''');
    expect(d.notDrawn, isEmpty);
    expect(
      {
        for (final k in d.links)
          k.text.plainText: (k.startMarker, k.stroke.dash, k.endMarker),
      },
      {
        'a': (Marker.none, Dash.solid, Marker.none),
        'b': (Marker.none, Dash.dashed, Marker.none),
        'c': (Marker.none, Dash.solid, Marker.arrow),
        'd': (Marker.none, Dash.dashed, Marker.arrow),
        'e': (Marker.arrow, Dash.solid, Marker.arrow),
        'f': (Marker.arrow, Dash.dashed, Marker.arrow),
        'g': (Marker.none, Dash.solid, Marker.slash),
        'h': (Marker.none, Dash.dashed, Marker.slash),
        'i': (Marker.none, Dash.solid, Marker.arrowOpen),
        'j': (Marker.none, Dash.dashed, Marker.arrowOpen),
      },
    );
  });

  test('activations, by their marks and by their own lines, nested ones '
      'too', () {
    final d = Drawn('''
sequenceDiagram
  A->>+B: one
  B->>+B: again
  B-->>-A: inner
  B-->>-A: outer
  A->>B: two
  activate B
  B-->>A: done
  deactivate B
''');
    final bars = d.shapes.where((s) => s.shape == 'uml.activation').toList();
    expect(bars, hasLength(3));
    expect(bars.map((b) => b.parent).toSet(), {d.node('B').id});
    final [outer, inner, last] = bars;
    expect(outer.box.top, closeTo(d.at(d.link('one'), start: false).y, 1));
    expect(inner.box.left, greaterThan(outer.box.left));
    expect(inner.box.bottom, lessThan(outer.box.bottom));
    expect(last.box.top, greaterThan(outer.box.bottom));
    BoundEndpoint from(String label) => d.link(label).from as BoundEndpoint;
    expect((d.link('one').to as BoundEndpoint).node, outer.id);
    expect(from('inner').node, inner.id);
    expect(from('outer').node, outer.id);
    expect(from('done').node, last.id);
  });

  test('frames hold their steps: the notes and the conditions are inside, '
      'the messages between its edges, one frame in another', () {
    final d = Drawn('''
sequenceDiagram
  participant A
  participant B
  par to the shop
    A->>B: x
    opt if open
      B->>A: y
      Note left of B: closed on Sunday
    end
  and to the bank
    A->>B: z
  end
  critical money moves
    A->>B: w
  option no line
    B->>A: v
  end
  break it failed
    B->>A: u
  end
''');
    expect(d.notDrawn, isEmpty);
    final frames = {
      for (final s in d.shapes)
        if (s.shape == 'uml.frame') s.text.plainText: s,
    };
    expect(frames.keys, ['par', 'opt', 'critical', 'break']);
    expect(frames['opt']!.parent, frames['par']!.id);
    Rect2 of(String kind) => frames[kind]!.box;
    expect(of('par').containsRect(of('opt')), isTrue);
    double y(String label) => d.at(d.link(label), start: true).y;
    for (final (kind, label) in [
      ('par', 'x'),
      ('opt', 'y'),
      ('par', 'z'),
      ('critical', 'w'),
      ('critical', 'v'),
      ('break', 'u'),
    ]) {
      expect(y(label), greaterThan(of(kind).top), reason: label);
      expect(y(label), lessThan(of(kind).bottom), reason: label);
    }
    final note = d.shapes.firstWhere((s) => s.shape == 'uml.note');
    expect(note.parent, frames['opt']!.id);
    for (final (text, kind) in [
      ('[to the shop]', 'par'),
      ('[if open]', 'opt'),
      ('[to the bank]', 'par'),
      ('[money moves]', 'critical'),
      ('[no line]', 'critical'),
      ('[it failed]', 'break'),
    ]) {
      final guard = d.shapes.firstWhere((s) => s.text.plainText == text);
      expect(guard.parent, frames[kind]!.id, reason: text);
      expect(of(kind).inflate(1).containsRect(guard.box), isTrue, reason: text);
      for (final id in ['A', 'B']) {
        final line = d.node(id).box.center.x;
        expect(
          guard.box.left < line && line < guard.box.right,
          isFalse,
          reason: '$text over the line of $id',
        );
      }
    }
    final dividers = d.it.extras
        .map(d.c.document.node)
        .whereType<ConnectorNode>();
    expect(dividers, hasLength(2));
  });

  test('notes stand where they say, and boxes go around their '
      'participants', () {
    final d = Drawn('''
sequenceDiagram
  title: Who talks to whom
  box Aqua The front
    participant A
    participant B
  end
  box rgb(240, 240, 240)
    participant C
  end
  A->>C: hello
  Note left of A: at the left<br/>on two lines
  Note right of C: at the right
  Note over B: over one
  Note over A,C: over all
''');
    expect(d.notDrawn, isEmpty);
    final zones = [
      for (final s in d.shapes)
        if (s.shape == 'net.zone') s,
    ];
    expect(
      [for (final z in zones) z.text.plainText],
      ['The front', ''],
      reason: 'a colour is not a name',
    );
    expect(d.node('A').parent, zones.first.id);
    expect(d.node('B').parent, zones.first.id);
    expect(d.node('C').parent, zones.last.id);
    expect(zones.first.box.overlaps(zones.last.box), isFalse);
    Rect2 note(String text) =>
        d.shapes.firstWhere((s) => s.text.plainText == text).box;
    double line(String id) => d.node(id).box.center.x;
    expect(note('at the left\non two lines').right, lessThan(line('A')));
    expect(note('at the right').left, greaterThan(line('C')));
    expect(note('over one').center.x, closeTo(line('B'), 1));
    expect(note('over all').left, lessThan(line('A')));
    expect(note('over all').right, greaterThan(line('C')));
    expect(d.texts, contains('Who talks to whom'));
  });

  test('a participant that appears and ends half way', () {
    final d = Drawn('''
sequenceDiagram
  A->>B: ask
  create participant C as Worker
  B->>C: start
  C-->>B: ready
  destroy C
  B-xC: stop
  B-->>A: done
''');
    expect(d.notDrawn, isEmpty);
    final worker = d.node('C');
    final start = d.link('start');
    expect(worker.y, greaterThan(d.node('A').y + 40));
    expect((start.to as BoundEndpoint).node, worker.id);
    expect(d.at(start, start: false).x, closeTo(worker.x, .5));
    expect(d.at(start, start: false).y, closeTo(worker.y + 20, 1));
    final stop = d.at(d.link('stop'), start: false).y;
    expect(worker.box.bottom, closeTo(stop, 20));
    expect(worker.box.bottom, lessThan(d.node('A').box.bottom - 20));
  });

  test('a call to itself goes out and comes back below, and its text stays '
      'clear of the next line', () {
    final d = Drawn('''
sequenceDiagram
  participant A
  participant B
  A->>A: a fairly long thing to do alone
  A->>B: then
''');
    final self = d.links.first;
    final from = d.at(self, start: true), to = d.at(self, start: false);
    expect(to.y, greaterThan(from.y + 20));
    expect(to.x, closeTo(from.x, .5));
    final label = d.c.scene.labelsOf(self.id).single.textRect;
    expect(label.left, greaterThan(from.x));
    expect(label.right, lessThan(d.node('B').box.center.x));
    expect(label.top, greaterThan(from.y));
    expect(label.bottom, lessThan(to.y));
  });

  test('no message is wider than its room, whatever it says', () {
    final d = Drawn('''
sequenceDiagram
  A->>B: a message that says quite a lot more than the names do
  B->>C: ok
  A->>C: another one that is rather long and goes over the second line
''');
    for (final k in d.links) {
      final label = d.c.scene.labelsOf(k.id).single.textRect;
      final a = d.at(k, start: true).x, b = d.at(k, start: false).x;
      expect(label.left, greaterThan(a < b ? a : b));
      expect(label.right, lessThan(a < b ? b : a));
    }
  });

  test('what is not understood or not drawn is listed; what is inside a '
      'coloured background is drawn', () {
    final d = Drawn('''
sequenceDiagram
  participant A
  rect rgb(200, 220, 255)
    A->>B: inside
  end
  link A: Wiki @ https://example.com
  links A: {"Wiki": "https://example.com"}
  A >>> B: what
  end
  A->>B: after
  destroy A
''');
    expect(d.notDrawn, [3, 6, 7, 8, 9, 11]);
    expect(d.links, hasLength(2));
    expect(d.texts, containsAll(['inside', 'after']));
    expect(d.texts.join(), isNot(contains('example.com')));
  });

  test('settings, comments, aliases in the new way, words in capitals and '
      'a long label', () {
    final d = Drawn('''
%%{init: {
  "theme": "forest"
}}%%
sequenceDiagram
  %% a comment
  participant DB@{ "type": "database", "alias": "Orders" }
  PARTICIPANT Web server
  Web server->>DB: ${'x' * 250}
  NOTE OVER DB: wrap: kept
''');
    expect(d.node('DB').text.plainText, '«database»\nOrders');
    expect(d.node('Web server').shape, 'uml.lifeline');
    expect(d.links.single.text.plainText, hasLength(AiDiagram.maxLabel));
    expect(d.texts, contains('kept'));
    expect(d.notDrawn, [8], reason: 'the end of the label is named');
  });

  test('numbers from where they say', () {
    final d = Drawn('''
sequenceDiagram
  autonumber 10 5
  A->>B: a
  A->>B
  autonumber off
  A->>B: c
''');
    expect([for (final k in d.links) k.text.plainText], ['10. a', '15', 'c']);
  });

  test('a frame that is never closed, nothing at all, and too much', () {
    final e = failure('sequenceDiagram\n  A->>B: x\n  loop again\n  B->>A: y');
    expect(e.problem, MermaidProblem.unclosed);
    expect(e.line, 3);
    expect(e.detail, 'loop');
    expect(failure('sequenceDiagram\n').problem, MermaidProblem.noNodes);
    expect(failure('sequenceDiagram\n  what').problem, MermaidProblem.syntax);
    expect(
      failure(
        [
          'sequenceDiagram',
          for (var i = 0; i <= AiDiagram.maxEdges; i++) 'A->>B: $i',
        ].join('\n'),
      ).problem,
      MermaidProblem.tooManyEdges,
    );
    expect(
      failure(
        [
          'sequenceDiagram',
          for (var i = 0; i <= AiDiagram.maxNodes; i++) 'participant P$i',
        ].join('\n'),
      ).problem,
      MermaidProblem.tooManyNodes,
    );
  });

  test('on a board and in a notebook too', () {
    for (final profile in [BoardProfile.board, BoardProfile.sketch]) {
      final d = Drawn(_readme, profile);
      expect(d.links, hasLength(8), reason: profile.id);
      for (final k in d.links) {
        expect(k.route, RouteKind.straight, reason: profile.id);
      }
    }
  });
}

extension on Drawn {
  NodeId endOfLine(ConnectorNode link, {required bool start}) {
    final id = ((start ? link.from : link.to) as BoundEndpoint).node;
    final node = c.document.node(id)! as ShapeNode;
    return node.shape == 'uml.activation' ? node.parent! : id;
  }
}
