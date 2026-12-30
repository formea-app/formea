library;

import 'dart:math';

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

Document _sample() {
  final d = blank();
  local(d, [
    create('l2', NodeKind.layer, parent: page1, order: 'W'),
    shape('a'),
    shape('b', order: 'W'),
    shape('inner', parent: const NodeId('b')),
    shape('c', parent: const NodeId('l2')),
    connector('wire', 'a', 'b'),
  ]);
  return d;
}

Document _again(Document doc) =>
    Document.fromNodes([for (final n in doc.toNodeList()) n]);

void main() {
  test('random edits, there and back', () {
    for (var seed = 0; seed < 60; seed++) {
      final r = Random(seed);
      final a = _sample();
      final b = _again(a);
      for (var i = 0; i < 12; i++) {
        final nodes = b.allNodes.whereType<ShapeNode>().toList();
        final layers = b.allNodes.whereType<LayerNode>().toList();
        final layer = layers[r.nextInt(layers.length)];
        final op = switch (r.nextInt(4)) {
          0 => CreateOp(
            NodeId('new$seed-$i'),
            NodeKind.shape,
            Props({K.parent: layer.id.value, K.order: 'z${i}V', K.x: i}),
          ),
          1 when nodes.isNotEmpty => DeleteOp(
            nodes[r.nextInt(nodes.length)].id,
          ),
          2 when nodes.isNotEmpty => UpdateOp(
            nodes[r.nextInt(nodes.length)].id,
            {K.x: r.nextInt(500), K.name: r.nextBool() ? 'n$i' : null},
          ),
          _ when nodes.isNotEmpty => UpdateOp(
            nodes[r.nextInt(nodes.length)].id,
            {K.parent: layer.id.value},
          ),
          _ => UpdateOp(NodeId.root, {K.title: 't$i'}),
        };
        b.apply(Transaction([op]));
      }
      final before = snapshot(a), wanted = snapshot(b);
      final history = History(a);
      a.apply(Transaction(opsBetween(a, b)));
      expectNodes(a, wanted);
      expect(opsBetween(a, b), isEmpty);
      history.undo();
      expectNodes(a, before);
    }
  });

  test('a key kept stays as it is', () {
    final a = _sample();
    final b = _again(a);
    for (final (d, title) in [(a, 'Now'), (b, 'Then')]) {
      d.apply(
        Transaction([
          UpdateOp(NodeId.root, {K.title: title}),
        ]),
      );
    }
    expect(opsBetween(a, b, keep: const {K.title}), isEmpty);
    expect(opsBetween(a, b), hasLength(1));
  });

  test('two documents that use an id for two kinds are told apart', () {
    final a = _sample();
    final shape = a.allNodes.whereType<ShapeNode>().first;
    final b = _again(a)
      ..apply(Transaction([DeleteOp(shape.id)]))
      ..apply(
        Transaction([
          CreateOp(
            shape.id,
            NodeKind.image,
            Props({K.parent: shape.parent!.value, K.order: 'a5'}),
          ),
        ]),
      );
    expect(() => opsBetween(a, b), throwsArgumentError);
  });
}
