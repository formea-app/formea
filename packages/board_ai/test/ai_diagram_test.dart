import 'package:board_ai/board_ai.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

void main() {
  EditorController editor([BoardProfile profile = BoardProfile.diagram]) =>
      EditorController(
        document: Document.blank(profile: profile),
        shapes: StandardShapes.registry(),
      );

  final answer = <String, Object?>{
    'title': 'Checkout',
    'nodes': [
      {'id': 'start', 'label': 'Start', 'shape': 'round'},
      {'id': 'cart', 'label': 'Review cart', 'shape': 'box'},
      {'id': 'pay', 'label': 'Paid?', 'shape': 'diamond'},
      {'id': 'db', 'label': 'Orders', 'shape': 'cylinder'},
      {'id': 'who', 'label': 'Customer', 'shape': 'actor'},
      {'id': 'odd', 'label': 'Something', 'shape': 'hexagram-ish'},
      {'id': 'cart', 'label': 'duplicate id is dropped'},
    ],
    'edges': [
      {'from': 'start', 'to': 'cart'},
      {'from': 'cart', 'to': 'pay', 'label': 'next'},
      {'from': 'pay', 'to': 'db', 'label': 'yes'},
      {'from': 'pay', 'to': 'cart', 'label': 'no'},
      {'from': 'who', 'to': 'start'},
      {'from': 'pay', 'to': 'nowhere'},
    ],
  };

  test('parsing drops repeated ids and links to unknown elements', () {
    final d = AiDiagram.tryParse(answer)!;
    expect(d.nodes.map((n) => n.id), [
      'start',
      'cart',
      'pay',
      'db',
      'who',
      'odd',
    ]);
    expect(d.edges, hasLength(5));
    expect(AiDiagram.tryParse(<String, Object?>{'nodes': <Object?>[]}), isNull);
    expect(AiDiagram.tryParse('nonsense'), isNull);
  });

  test('one transaction of shapes and bound connectors; one undo removes '
      'it all', () {
    final c = editor();
    final before = c.document.nodeCount;
    final revision = c.document.revision;
    final ids = insertAiDiagram(c, AiDiagram.tryParse(answer)!).ids;

    expect(c.document.revision, revision + 1, reason: 'one transaction');
    final shapes = [
      for (final id in ids)
        if (c.document.node(id) case final ShapeNode s) s,
    ];
    final connectors = [
      for (final id in ids)
        if (c.document.node(id) case final ConnectorNode k) k,
    ];
    expect(shapes, hasLength(6));
    expect(connectors, hasLength(5));
    expect(
      shapes.map((s) => s.text.plainText),
      containsAll(['Start', 'Review cart', 'Paid?', 'Orders', 'Customer']),
    );
    expect(
      shapes.map((s) => s.shape),
      containsAll(['basic.diamond', 'basic.cylinder', 'uml.actor']),
    );
    for (final k in connectors) {
      expect(k.from, isA<BoundEndpoint>());
      expect(k.to, isA<BoundEndpoint>());
    }
    expect(c.selection.ids.toSet(), ids.toSet());

    final boxes = [for (final s in shapes) c.scene.boundsOf(s.id)];
    for (var i = 0; i < boxes.length; i++) {
      for (var j = i + 1; j < boxes.length; j++) {
        expect(
          boxes[i].intersection(boxes[j])?.isEmpty ?? true,
          isTrue,
          reason: '${shapes[i].text.plainText} / ${shapes[j].text.plainText}',
        );
      }
    }

    c.undo();
    expect(c.document.nodeCount, before);
    for (final id in ids) {
      expect(c.document.node(id), isNull);
    }
  });

  test('edges run top-down: a target sits below its source', () {
    final c = editor();
    final ids = insertAiDiagram(
      c,
      AiDiagram.tryParse({
        'nodes': [
          {'id': 'a', 'label': 'A'},
          {'id': 'b', 'label': 'B'},
          {'id': 'c', 'label': 'C'},
        ],
        'edges': [
          {'from': 'a', 'to': 'b'},
          {'from': 'b', 'to': 'c'},
        ],
      })!,
    ).ids;
    double top(String label) => c.scene
        .boundsOf(
          ids.firstWhere(
            (id) =>
                c.document.node(id) is ShapeNode &&
                (c.document.node(id)! as ShapeNode).text.plainText == label,
          ),
        )
        .top;
    expect(top('A'), lessThan(top('B')));
    expect(top('B'), lessThan(top('C')));
  });

  test('several groups become zones around their members', () {
    final c = editor();
    final ids = insertAiDiagram(
      c,
      AiDiagram.tryParse({
        'nodes': [
          {'id': 'a', 'label': 'Web', 'group': 'Front'},
          {'id': 'b', 'label': 'App', 'group': 'Front'},
          {'id': 'c', 'label': 'API', 'group': 'Back'},
        ],
        'edges': [
          {'from': 'a', 'to': 'c'},
          {'from': 'b', 'to': 'c'},
        ],
      })!,
    ).ids;
    final zones = [
      for (final id in ids)
        if (c.document.node(id) case final ShapeNode s
            when s.shape == 'net.zone')
          s,
    ];
    expect(zones, hasLength(2));
    final front = zones.firstWhere((z) => z.text.plainText == 'Front');
    final frontBox = c.scene.boundsOf(front.id);
    for (final id in ids) {
      final n = c.document.node(id);
      if (n is ShapeNode &&
          (n.text.plainText == 'Web' || n.text.plainText == 'App')) {
        final b = c.scene.boundsOf(id);
        expect(frontBox.contains(b.center), isTrue, reason: n.text.plainText);
      }
    }
  });

  test('a zone carries its shapes and the arrows between them; one undo puts '
      'them back', () {
    final c = editor();
    final ids = insertAiDiagram(
      c,
      AiDiagram.tryParse({
        'nodes': [
          for (var i = 0; i < 6; i++)
            {'id': 'n$i', 'label': 'Node $i', 'group': 'VPC'},
          {'id': 'out', 'label': 'Client', 'group': 'Internet'},
          {'id': 'alone', 'label': 'Alone'},
        ],
        'edges': [
          {'from': 'n0', 'to': 'n1'},
          {'from': 'out', 'to': 'n0'},
        ],
      })!,
    ).ids;
    final doc = c.document;
    ShapeNode named(String text) => [
      for (final id in ids)
        if (doc.node(id) case final ShapeNode s when s.text.plainText == text)
          s,
    ].single;
    final vpc = named('VPC');
    final arrows = [
      for (final id in ids)
        if (doc.node(id) case final ConnectorNode k) k,
    ];
    expect(arrows.map((a) => a.parent), [vpc.id, named('Alone').parent]);
    final before = [for (final n in doc.toNodeList()) n.toJson()];
    final was = {
      for (final n in doc.allNodes.whereType<ShapeNode>()) n.id: n.box,
    };
    c
      ..select([vpc.id])
      ..moveSelectionBy(const Vec2(40, 25));
    for (var i = 0; i < 6; i++) {
      final n = named('Node $i');
      expect(n.parent, vpc.id);
      expect(n.box, was[n.id]!.translate(const Vec2(40, 25)));
    }
    expect(named('Client').box, was[named('Client').id]);
    expect(named('Alone').box, was[named('Alone').id]);
    c.history.undo();
    expect([for (final n in doc.toNodeList()) n.toJson()], before);
  });

  test('a board gets sticky notes for notes; nothing breaks on unknown '
      'shapes', () {
    final c = editor(BoardProfile.board);
    final ids = insertAiDiagram(
      c,
      AiDiagram.tryParse({
        'nodes': [
          {'id': 'n', 'label': 'Remember', 'shape': 'note'},
          {'id': 'x', 'label': 'Thing', 'shape': 'whatever'},
        ],
      })!,
    ).ids;
    final shapes = [
      for (final id in ids)
        if (c.document.node(id) case final ShapeNode s) s.shape,
    ];
    expect(shapes, contains('note.sticky'));
    expect(shapes, hasLength(2));
  });
}
