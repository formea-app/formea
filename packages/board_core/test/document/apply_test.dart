import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  group('Document.blank', () {
    test('root, one page, one layer', () {
      final d = blank();
      expect(d.root.id, NodeId.root);
      expect(d.nodeCount, 3);
      expect(d.pages.single.id, page1);
      expect(d.pages.single.name, 'Page 1');
      expect(d.childrenOf(page1).single.id, layer1);
      expect(d.childrenOf(page1).single.name, 'Layer 1');
      expect(d.revision, 0);
      final diagram = Document.blank(profile: BoardProfile.diagram);
      expect(diagram.root.profile, BoardProfile.diagram);
    });
  });

  group('create', () {
    test('passes', () {
      final d = blank();
      final cs = local(d, [shape('a')]);
      expect(cs.created.keys, [const NodeId('a')]);
      expect(d.nodeAs<ShapeNode>(const NodeId('a')), isNotNull);
      expect(d.revision, 1);
      expect(cs.structureChanged, isTrue);
    });

    test('fails: existing id, invalid id, doc kind, empty kind', () {
      final d = blank();
      local(d, [shape('a')]);
      expect(() => local(d, [shape('a')]), throwsA(isA<DocumentError>()));
      expect(() => local(d, [shape('bad id')]), throwsA(isA<DocumentError>()));
      expect(
        () => local(d, [create('x', NodeKind.doc, parent: NodeId.root)]),
        throwsA(isA<DocumentError>()),
      );
      expect(
        () => local(d, [create('x', '', parent: layer1)]),
        throwsA(isA<DocumentError>()),
      );
    });

    test('fails: missing parent, unknown parent, wrong parent kind', () {
      final d = blank();
      expect(
        () => local(d, [
          CreateOp(const NodeId('x'), 'shape', Props({K.order: 'V'})),
        ]),
        throwsA(isA<DocumentError>()),
      );
      expect(
        () => local(d, [shape('x', parent: const NodeId('nope'))]),
        throwsA(isA<DocumentError>()),
      );
      expect(
        () => local(d, [shape('x', parent: page1)]),
        throwsA(isA<DocumentError>()),
      );
      expect(
        () => local(d, [create('x', NodeKind.layer, parent: layer1)]),
        throwsA(isA<DocumentError>()),
      );
      local(d, [create('u', 'futureKind', parent: page1)]);
      expect(d.node(const NodeId('u')), isA<UnknownNode>());
    });

    test('fails: invalid order, reserved keys', () {
      final d = blank();
      for (final order in ['', 'V0', 'a b']) {
        expect(
          () => local(d, [shape('x', order: order)]),
          throwsA(isA<DocumentError>()),
        );
      }
      expect(
        () => local(d, [
          shape('x', extra: {K.kind: 'image'}),
        ]),
        throwsA(isA<DocumentError>()),
      );
    });
  });

  group('update', () {
    test('passes and reports changed keys', () {
      final d = blank();
      local(d, [
        shape('a', extra: {K.name: 'n'}),
      ]);
      final cs = local(d, [
        UpdateOp(const NodeId('a'), {K.x: 5, K.name: null}),
      ]);
      final change = cs.updated[const NodeId('a')]!;
      expect(change.keys, {K.x, K.name});
      expect((change.after as ShapeNode).x, 5);
      expect(change.before.name, 'n');
      expect(change.after.props.has(K.name), isFalse);
      expect(cs.structureChanged, isFalse);
    });

    test('a patch that changes nothing produces no entry', () {
      final d = blank();
      local(d, [
        shape('a', extra: {K.x: 5}),
      ]);
      var emitted = 0;
      d.changes.listen((_) => emitted++);
      final cs = local(d, [
        UpdateOp(const NodeId('a'), {K.x: 5.0, K.name: null}),
      ]);
      expect(cs.isEmpty, isTrue);
      expect(cs.inverse, isEmpty);
      expect(emitted, 0);
      expect(d.revision, 1);
    });

    test('fails: missing node, kind change', () {
      final d = blank();
      expect(
        () => local(d, [
          UpdateOp(const NodeId('nope'), {K.x: 1}),
        ]),
        throwsA(isA<DocumentError>()),
      );
      local(d, [shape('a')]);
      expect(
        () => local(d, [
          UpdateOp(const NodeId('a'), {K.kind: 'image'}),
        ]),
        throwsA(isA<DocumentError>()),
      );
    });

    test('parent changes are validated like create', () {
      final d = blank();
      local(d, [
        create('g', NodeKind.group, parent: layer1),
        shape('a'),
        create('l2', NodeKind.layer, parent: page1, order: 'W'),
      ]);
      final cs = local(d, [
        UpdateOp(const NodeId('a'), {K.parent: 'g', K.order: 'a'}),
      ]);
      expect(cs.structureChanged, isTrue);
      expect(d.childrenOf(const NodeId('g')).single.id, const NodeId('a'));
      expect(d.childrenOf(layer1).map((n) => n.id), [const NodeId('g')]);
      for (final p in <Object?>['n1', 'nope', null, 'a b']) {
        expect(
          () => local(d, [
            UpdateOp(const NodeId('a'), {K.parent: p}),
          ]),
          throwsA(isA<DocumentError>()),
          reason: '$p',
        );
      }
      expect(
        () => local(d, [
          UpdateOp(const NodeId('a'), {K.order: 'V0'}),
        ]),
        throwsA(isA<DocumentError>()),
      );
      expect(
        () => local(d, [
          UpdateOp(const NodeId('a'), {K.order: null}),
        ]),
        throwsA(isA<DocumentError>()),
      );
    });

    test('cycles are rejected', () {
      final d = blank();
      local(d, [
        create('g1', NodeKind.group, parent: layer1),
        create('g2', NodeKind.group, parent: const NodeId('g1')),
        create('g3', NodeKind.group, parent: const NodeId('g2')),
      ]);
      for (final target in ['g1', 'g2', 'g3']) {
        expect(
          () => local(d, [
            UpdateOp(const NodeId('g1'), {K.parent: target}),
          ]),
          throwsA(isA<DocumentError>()),
        );
      }
      local(d, [
        UpdateOp(const NodeId('g3'), {K.parent: 'g1'}),
      ]);
      expect(d.childrenOf(const NodeId('g1')).length, 2);
    });

    test('the root accepts updates but never parent/order', () {
      final d = blank();
      local(d, [
        UpdateOp(NodeId.root, {K.title: 'Plan'}),
      ]);
      expect(d.root.title, 'Plan');
      for (final k in [K.parent, K.order]) {
        expect(
          () => local(d, [
            UpdateOp(NodeId.root, {k: 'x'}),
          ]),
          throwsA(isA<DocumentError>()),
        );
      }
    });
  });

  group('delete', () {
    test('passes and cascades; inverse re-creates parent-first', () {
      final d = blank();
      local(d, [
        create('g', NodeKind.group, parent: layer1),
        shape('a', parent: const NodeId('g')),
        create('g2', NodeKind.group, parent: const NodeId('g'), order: 'W'),
        shape('b', parent: const NodeId('g2')),
      ]);
      final before = snapshot(d);
      final cs = local(d, [const DeleteOp(NodeId('g'))]);
      expect(cs.deleted.keys.toSet(), {
        const NodeId('g'),
        const NodeId('a'),
        const NodeId('g2'),
        const NodeId('b'),
      });
      expect(d.nodeCount, 3);
      expect(d.childrenOf(layer1), isEmpty);
      final inv = cs.inverse.cast<CreateOp>().map((o) => o.id.value).toList();
      expect(inv.indexOf('g'), lessThan(inv.indexOf('g2')));
      expect(inv.indexOf('g2'), lessThan(inv.indexOf('b')));
      d.apply(Transaction(cs.inverse, origin: TxOrigin.history));
      expectNodes(d, before);
      expectIndexesConsistent(d);
    });

    test('fails: missing node, root, last page', () {
      final d = blank();
      expect(
        () => local(d, [const DeleteOp(NodeId('nope'))]),
        throwsA(isA<DocumentError>()),
      );
      expect(
        () => local(d, [const DeleteOp(NodeId.root)]),
        throwsA(isA<DocumentError>()),
      );
      expect(
        () => local(d, [const DeleteOp(page1)]),
        throwsA(isA<DocumentError>()),
      );
      local(d, [create('p2', NodeKind.page, parent: NodeId.root, order: 'W')]);
      local(d, [const DeleteOp(page1)]);
      expect(d.pages.single.id, const NodeId('p2'));
    });

    test('a connector whose bound node disappears is not modified', () {
      final d = blank();
      local(d, [shape('a'), shape('b', order: 'W'), connector('c', 'a', 'b')]);
      final c = d.node(const NodeId('c'));
      final cs = local(d, [const DeleteOp(NodeId('a'))]);
      expect(cs.touched, {const NodeId('a')});
      expect(d.node(const NodeId('c')), same(c));
      expect(
        d.connectorsAttachedTo(const NodeId('a')).single.id,
        const NodeId('c'),
      );
    });
  });

  group('ops see earlier ops', () {
    test('create a node, then its child; update a node created earlier', () {
      final d = blank();
      final cs = local(d, [
        create('g', NodeKind.group, parent: layer1),
        shape('a', parent: const NodeId('g')),
        UpdateOp(const NodeId('a'), {K.x: 3}),
      ]);
      expect(cs.created.keys, [const NodeId('g'), const NodeId('a')]);
      expect(cs.updated, isEmpty);
      expect((cs.created[const NodeId('a')]! as ShapeNode).x, 3);
    });

    test('a node created and deleted in one transaction leaves no trace', () {
      final d = blank();
      final cs = local(d, [shape('a'), const DeleteOp(NodeId('a'))]);
      expect(cs.isEmpty, isTrue);
      expect(d.revision, 0);
    });

    test('an id deleted in a transaction cannot be re-created by it', () {
      final d = blank();
      local(d, [shape('a')]);
      expect(
        () => local(d, [const DeleteOp(NodeId('a')), shape('a')]),
        throwsA(isA<DocumentError>()),
      );
    });
  });

  group('atomicity', () {
    test('a failing third op leaves no trace of the first two', () {
      final d = blank();
      local(d, [shape('a'), shape('b', order: 'W'), connector('c', 'a', 'b')]);
      final before = snapshot(d);
      final kidsBefore = d.childrenOf(layer1);
      final revision = d.revision;
      var emitted = 0;
      d.changes.listen((_) => emitted++);
      final error = _catch(
        () => local(d, [
          UpdateOp(const NodeId('a'), {K.x: 99, K.order: 'Z'}),
          const DeleteOp(NodeId('b')),
          UpdateOp(const NodeId('nope'), {K.x: 1}),
        ]),
      );
      expect(error, isA<DocumentError>());
      expect((error! as DocumentError).opIndex, 2);
      expectNodes(d, before);
      expect(d.revision, revision);
      expect(emitted, 0);
      expect(d.childrenOf(layer1), kidsBefore);
      expect(
        d.connectorsAttachedTo(const NodeId('b')).single.id,
        const NodeId('c'),
      );
      expectIndexesConsistent(d);
    });
  });

  group('inverse', () {
    test('restores keys cleared by a patch and moved nodes', () {
      final d = blank();
      local(d, [
        create('g', NodeKind.group, parent: layer1, order: 'a'),
        shape('a', extra: {K.name: 'keep', K.x: 1}),
      ]);
      final before = snapshot(d);
      final cs = local(d, [
        UpdateOp(const NodeId('a'), {K.name: null, K.x: 2, K.y: 3}),
        UpdateOp(const NodeId('a'), {K.parent: 'g', K.order: 'V'}),
        shape('b', parent: const NodeId('g'), order: 'W'),
        const DeleteOp(NodeId('g')),
      ]);
      expect(cs.deleted.keys.toSet(), {const NodeId('g'), const NodeId('a')});
      expect(cs.created, isEmpty);
      d.apply(Transaction(cs.inverse, origin: TxOrigin.history));
      expectNodes(d, before);
      expectIndexesConsistent(d);
    });

    test('swapping a parent and child restores without transient cycles', () {
      final d = blank();
      local(d, [
        create('g1', NodeKind.group, parent: layer1),
        create('g2', NodeKind.group, parent: const NodeId('g1')),
      ]);
      final before = snapshot(d);
      final cs = local(d, [
        UpdateOp(const NodeId('g2'), {K.parent: layer1.value}),
        UpdateOp(const NodeId('g1'), {K.parent: 'g2'}),
      ]);
      d.apply(Transaction(cs.inverse, origin: TxOrigin.history));
      expectNodes(d, before);
    });

    test('a pre-existing node moved into a new group survives undoing the '
        'group', () {
      final d = blank();
      local(d, [shape('a')]);
      final before = snapshot(d);
      final cs = local(d, [
        create('g', NodeKind.group, parent: layer1),
        UpdateOp(const NodeId('a'), {K.parent: 'g'}),
      ]);
      d.apply(Transaction(cs.inverse, origin: TxOrigin.history));
      expectNodes(d, before);
    });
  });

  group('re-entrancy', () {
    test('applying from a changes listener throws StateError', () {
      final d = blank();
      Object? caught;
      d.changes.listen((_) {
        try {
          local(d, [shape('b', order: 'W')]);
        } catch (e) {
          caught = e;
        }
      });
      local(d, [shape('a')]);
      expect(caught, isA<StateError>());
      expect(d.contains(const NodeId('b')), isFalse);
      local(d, [shape('c', order: 'X')]);
      expect(d.contains(const NodeId('c')), isTrue);
    });
  });

  group('indexes', () {
    test('childrenOf and connectorsAttachedTo stay correct', () {
      final d = blank();
      local(d, [
        shape('a', order: 'b'),
        shape('b', order: 'a'),
        create('g', NodeKind.group, parent: layer1, order: 'c'),
        connector('c', 'a', 'b'),
      ]);
      expect(d.childrenOf(layer1).map((n) => n.id.value), ['b', 'a', 'g', 'c']);
      expect(d.connectorsAttachedTo(const NodeId('a')).single.id.value, 'c');
      final snap = d.childrenOf(layer1);

      local(d, [
        UpdateOp(const NodeId('a'), {K.x: 10}),
      ]);
      expect(snap[1], isNot(same(d.node(const NodeId('a')))));
      expect(d.childrenOf(layer1)[1], same(d.node(const NodeId('a'))));

      local(d, [
        UpdateOp(const NodeId('a'), {K.order: '0V'}),
        UpdateOp(const NodeId('c'), {
          K.to: const BoundEndpoint(NodeId('g')).toJson(),
        }),
        UpdateOp(const NodeId('b'), {K.parent: 'g'}),
      ]);
      expect(d.childrenOf(layer1).map((n) => n.id.value), ['a', 'g', 'c']);
      expect(d.connectorsAttachedTo(const NodeId('b')), isEmpty);
      expect(d.connectorsAttachedTo(const NodeId('g')).single.id.value, 'c');
      expectIndexesConsistent(d);

      local(d, [const DeleteOp(NodeId('c'))]);
      expect(d.connectorsAttachedTo(const NodeId('g')), isEmpty);
      expectIndexesConsistent(d);
    });

    test('traversal, ancestry, z-order, flags', () {
      final d = blank();
      local(d, [
        create(
          'g',
          NodeKind.group,
          parent: layer1,
          order: 'a',
          extra: {K.locked: true},
        ),
        shape('s1', parent: const NodeId('g'), order: 'a'),
        shape(
          's2',
          parent: const NodeId('g'),
          order: 'b',
          extra: {K.hidden: true},
        ),
        shape('s0', order: 'Z'),
      ]);
      expect(d.descendantsOf(layer1).map((n) => n.id.value), [
        's0',
        'g',
        's1',
        's2',
      ]);
      expect(d.descendantsOf(page1, includeSelf: true).first.id, page1);
      expect(d.ancestorsOf(const NodeId('s1')).map((n) => n.id.value), [
        'g',
        'n2',
        'n1',
        'root',
      ]);
      expect(d.pageOf(const NodeId('s1'))!.id, page1);
      expect(d.pageOf(page1)!.id, page1);
      expect(d.pageOf(NodeId.root), isNull);
      expect(d.isAttached(const NodeId('s1')), isTrue);
      expect(d.isLocked(const NodeId('s1')), isTrue);
      expect(d.isLocked(const NodeId('s0')), isFalse);
      expect(d.isHidden(const NodeId('s2')), isTrue);
      expect(d.isHidden(const NodeId('s1')), isFalse);
      expect(d.compareZ(const NodeId('s0'), const NodeId('s1')), lessThan(0));
      expect(
        d.compareZ(const NodeId('s2'), const NodeId('s1')),
        greaterThan(0),
      );
      expect(d.compareZ(const NodeId('g'), const NodeId('s1')), lessThan(0));
      expect(d.compareZ(const NodeId('s1'), const NodeId('s1')), 0);
      final end = d.orderAtEnd(layer1);
      final start = d.orderAtStart(layer1);
      expect(end.compareTo('a') > 0, isTrue);
      expect(start.compareTo('Z') < 0, isTrue);
      expect(d.orderAtEnd(const NodeId('s0')), 'V');
      expect(d.toNodeList().map((n) => n.id.value), [
        'root',
        'n1',
        'n2',
        's0',
        'g',
        's1',
        's2',
      ]);
    });

    test('ChangeSet.touched and structureChanged', () {
      final d = blank();
      local(d, [shape('a'), shape('b', order: 'W')]);
      final cs = local(d, [
        UpdateOp(const NodeId('a'), {K.x: 1}),
        const DeleteOp(NodeId('b')),
        shape('c', order: 'X'),
      ]);
      expect(cs.touched, {
        const NodeId('a'),
        const NodeId('b'),
        const NodeId('c'),
      });
      expect(cs.structureChanged, isTrue);
      expect(
        local(d, [
          UpdateOp(const NodeId('a'), {K.x: 2}),
        ]).structureChanged,
        isFalse,
      );
      expect(
        local(d, [
          UpdateOp(const NodeId('a'), {K.order: 'U'}),
        ]).structureChanged,
        isTrue,
      );
    });
  });

  group('Op JSON', () {
    test('round trip', () {
      final ops = <Op>[
        shape('a', extra: {K.text: 'hi'}),
        UpdateOp(const NodeId('a'), {K.x: 1, K.name: null}),
        const DeleteOp(NodeId('a')),
      ];
      expect(ops[1].toJson(), {
        'op': 'update',
        'id': 'a',
        'props': {'x': 1, 'name': null},
      });
      for (final op in ops) {
        expect(Op.fromJson(op.toJson()), op);
      }
      expect(
        () => Op.fromJson({'op': 'move', 'id': 'a'}),
        throwsFormatException,
      );
      expect(() => Op.fromJson({'op': 'delete'}), throwsFormatException);
    });
  });
}

Object? _catch(void Function() body) {
  try {
    body();
  } catch (e) {
    return e;
  }
  return null;
}
