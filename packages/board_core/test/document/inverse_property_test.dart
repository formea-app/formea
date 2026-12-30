import 'dart:math';

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

final class _Gen {
  _Gen(this.d, this.random);

  final Document d;
  final Random random;
  int _counter = 0;

  NodeId _fresh() => NodeId('x${++_counter}');

  T _pick<T>(List<T> items) => items[random.nextInt(items.length)];

  List<Node> _ofKinds(Set<String> kinds) => [
    for (final n in d.allNodes)
      if (kinds.contains(n.kind)) n,
  ];

  String _order(NodeId parent) {
    final kids = d.childrenOf(parent);
    if (kids.isEmpty || random.nextBool()) return d.orderAtEnd(parent);
    final i = random.nextInt(kids.length + 1);
    final a = i == 0 ? null : kids[i - 1].order;
    final b = i == kids.length ? null : kids[i].order;
    if (a != null && b != null && a.compareTo(b) >= 0) {
      return d.orderAtEnd(parent);
    }
    return FractionalIndex.between(a, b);
  }

  List<Op> transaction() {
    final ops = <Op>[];
    final n = 1 + random.nextInt(5);
    final createdContainers = <NodeId>[];
    for (var i = 0; i < n; i++) {
      final containers = [
        ..._ofKinds({
          NodeKind.layer,
          NodeKind.group,
          NodeKind.shape,
        }).map((n) => n.id),
        ...createdContainers,
      ];
      final drawables = _ofKinds({
        NodeKind.group,
        NodeKind.shape,
        NodeKind.connector,
        NodeKind.ink,
        'widget',
      });
      if (containers.isEmpty) {
        final l = _fresh();
        ops.add(create(l.value, NodeKind.layer, parent: d.pages.first.id));
        createdContainers.add(l);
        continue;
      }
      final roll = random.nextInt(100);
      final tooBig = d.nodeCount > 120;
      if (roll < 35 && !tooBig) {
        final parent = _pick(containers);
        final id = _fresh();
        final kind = _pick([
          NodeKind.shape,
          NodeKind.group,
          NodeKind.connector,
          NodeKind.ink,
          'widget',
        ]);
        final extra = <String, Object?>{
          if (random.nextBool()) K.name: 'n$_counter',
          if (kind == NodeKind.shape) K.x: random.nextInt(100),
          if (kind == NodeKind.connector && drawables.isNotEmpty)
            K.from: BoundEndpoint(_pick(drawables).id).toJson(),
        };
        ops.add(
          create(
            id.value,
            kind,
            parent: parent,
            order: _order(parent),
            extra: extra,
          ),
        );
        if (kind == NodeKind.group || kind == NodeKind.shape) {
          createdContainers.add(id);
        }
      } else if (roll < 40 && !tooBig) {
        final p = _fresh();
        ops.add(
          create(
            p.value,
            NodeKind.page,
            parent: NodeId.root,
            order: d.orderAtEnd(NodeId.root),
          ),
        );
        final l = _fresh();
        ops.add(create(l.value, NodeKind.layer, parent: p));
        createdContainers.add(l);
      } else if (roll < 65 && drawables.isNotEmpty) {
        final target = _pick(drawables);
        ops.add(
          UpdateOp(target.id, {
            K.x: random.nextInt(500),
            if (random.nextBool())
              K.name: random.nextBool() ? null : 'r$_counter',
            if (random.nextInt(4) == 0) K.text: 'hello',
            if (random.nextInt(4) == 0)
              K.locked: random.nextBool() ? true : null,
          }),
        );
      } else if (roll < 77 && drawables.isNotEmpty) {
        final target = _pick(drawables);
        final parent = _pick(containers);
        ops.add(
          UpdateOp(target.id, {
            K.parent: parent.value,
            if (random.nextBool()) K.order: _order(parent),
          }),
        );
      } else if (roll < 82 && drawables.isNotEmpty) {
        final target = _pick(drawables);
        final parent = target.parent;
        if (parent != null) {
          ops.add(UpdateOp(target.id, {K.order: d.orderAtStart(parent)}));
        }
      } else if (roll < 87) {
        final connectors = _ofKinds({NodeKind.connector});
        if (connectors.isNotEmpty && drawables.isNotEmpty) {
          ops.add(
            UpdateOp(_pick(connectors).id, {
              K.to: random.nextBool()
                  ? BoundEndpoint(_pick(drawables).id).toJson()
                  : null,
            }),
          );
        }
      } else {
        final candidates = [
          ...drawables,
          if (d.pages.length > 1) ...d.pages,
          ..._ofKinds({NodeKind.layer}),
        ];
        if (candidates.isNotEmpty) ops.add(DeleteOp(_pick(candidates).id));
      }
    }
    return ops;
  }
}

void main() {
  test('inverse restores the exact node set (500 seeded transactions)', () {
    final d = Document.blank(ids: SequentialIdGenerator(prefix: 'p'));
    final gen = _Gen(d, Random(20261205));
    var applied = 0, rejected = 0;
    while (applied < 500) {
      expect(rejected, lessThan(5000), reason: 'generator too often invalid');
      final ops = gen.transaction();
      if (ops.isEmpty) continue;
      final before = snapshot(d);
      final revision = d.revision;
      ChangeSet cs;
      try {
        cs = d.apply(Transaction(ops));
      } on DocumentError {
        rejected++;
        expectNodes(d, before);
        expect(d.revision, revision);
        continue;
      }
      final after = snapshot(d);
      if (applied % 25 == 0) expectIndexesConsistent(d);

      final undo = d.apply(Transaction(cs.inverse, origin: TxOrigin.history));
      expectNodes(d, before);
      final redo = d.apply(Transaction(undo.inverse, origin: TxOrigin.history));
      expectNodes(d, after);
      expect(redo.touched, cs.touched);
      applied++;
    }
    expectIndexesConsistent(d);
  });
}
