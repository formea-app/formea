import 'package:test/test.dart';

import 'support.dart';

Document _forwardCompatDoc() => Document.fromNodes([
  DocNode(NodeId.root, Props.empty),
  PageNode(const NodeId('p1'), Props({K.parent: 'root', K.order: 'V'})),
  PageNode(const NodeId('p2'), Props({K.parent: 'root', K.order: 'W'})),
  LayerNode(const NodeId('l1'), Props({K.parent: 'p1', K.order: 'V'})),
  Node.decode(
    const NodeId('frame'),
    'frame',
    Props({K.parent: 'l1', K.order: 'V', 'clip': true}),
  ),
  ShapeNode(
    const NodeId('inFrame'),
    Props({K.parent: 'frame', K.order: 'V', K.text: 'keep me'}),
  ),
  ShapeNode(
    const NodeId('onPage'),
    Props({K.parent: 'p2', K.order: 'V', K.text: 'keep me too'}),
  ),
]);

void main() {
  group('undo keeps nodes whose original placement was not strictly valid', () {
    test('undo of deleting an unknown-kind container restores its '
        'known-kind children', () {
      final d = _forwardCompatDoc();
      final before = nodesOf(d);
      final h = History(d);
      applyLocal(d, [const DeleteOp(NodeId('frame'))]);
      expect(d.contains(const NodeId('inFrame')), isFalse);
      expect(h.undo(), isTrue);
      expectSameNodes(d, before);
    });

    test('the inverse of a strict delete applies strictly', () {
      final d = _forwardCompatDoc();
      final cs = applyLocal(d, [const DeleteOp(NodeId('frame'))]);
      expect(
        () => d.apply(Transaction(cs.inverse, origin: TxOrigin.history)),
        returnsNormally,
      );
    });

    test('undo of deleting a page restores a shape loaded directly '
        'under it', () {
      final d = _forwardCompatDoc();
      final before = nodesOf(d);
      final h = History(d);
      applyLocal(d, [const DeleteOp(NodeId('p2'))]);
      h.undo();
      expectSameNodes(d, before);
    });
  });

  group('indexes and listeners are safe from outside changes', () {
    Document withConnector() {
      final d = blankDoc();
      applyLocal(d, [
        mk('a', NodeKind.shape, rLayer, order: 'A'),
        mk('b', NodeKind.shape, rLayer, order: 'B'),
        CreateOp(
          const NodeId('c'),
          NodeKind.connector,
          Props(
            ConnectorNode.createProps(
              parent: rLayer,
              order: 'C',
              from: const BoundEndpoint(NodeId('a')),
              to: const BoundEndpoint(NodeId('b')),
            ),
          ),
        ),
      ]);
      return d;
    }

    test('ConnectorNode.boundNodes is unmodifiable', () {
      final d = withConnector();
      final c = d.nodeAs<ConnectorNode>(const NodeId('c'))!;
      expect(() => c.boundNodes.clear(), throwsUnsupportedError);
    });

    test('mutating boundNodes of a stored connector cannot desynchronise '
        'connectorsAttachedTo', () {
      final d = withConnector();
      final c = d.nodeAs<ConnectorNode>(const NodeId('c'))!;
      try {
        c.boundNodes.clear();
      } on UnsupportedError {}
      applyLocal(d, [
        UpdateOp(const NodeId('c'), {
          K.from: const FreeEndpoint(Vec2(5, 5)).toJson(),
        }),
      ]);
      expect(d.connectorsAttachedTo(const NodeId('a')), isEmpty);
      expectConsistent(d);
    });

    test('NodeChange.keys cannot be changed by one listener under the '
        'next', () {
      final d = withConnector();
      d.changes.listen((change) {
        for (final c in change.changes.updated.values) {
          try {
            c.keys.clear();
          } on UnsupportedError {}
        }
      });
      Set<String>? seen;
      d.changes.listen((change) {
        seen = {...change.changes.updated[const NodeId('a')]!.keys};
      });
      applyLocal(d, [
        UpdateOp(const NodeId('a'), {K.x: 10}),
      ]);
      expect(seen, {K.x});
    });
  });

  group('lenient application is idempotent and convergent', () {
    test('re-delivering a remote update with an invalid order is a '
        'no-op the second time', () {
      final d = blankDoc();
      applyLocal(d, [mk('s', NodeKind.shape, rLayer)]);
      final tx = Transaction([
        UpdateOp(const NodeId('s'), {K.order: 'not a key!'}),
      ], origin: TxOrigin.remote);
      d.apply(tx);
      final first = d.node(const NodeId('s'));
      final rev = d.revision;
      final again = d.apply(tx);
      expect(again.isEmpty, isTrue, reason: 'order moved ${again.updated}');
      expect(d.node(const NodeId('s')), first);
      expect(d.revision, rev);
    });

    test('the repair page has the same ids on every replica that '
        'applies the same server-ordered stream', () {
      List<Node> base() => [
        DocNode(NodeId.root, Props.empty),
        PageNode(const NodeId('p1'), Props({K.parent: 'root', K.order: 'V'})),
        LayerNode(const NodeId('l1'), Props({K.parent: 'p1', K.order: 'V'})),
        PageNode(const NodeId('p2'), Props({K.parent: 'root', K.order: 'W'})),
        LayerNode(const NodeId('l2'), Props({K.parent: 'p2', K.order: 'V'})),
      ];
      final a = Document.fromNodes(
        base(),
        ids: SequentialIdGenerator(prefix: 'a'),
      );
      final c = Document.fromNodes(
        base(),
        ids: SequentialIdGenerator(prefix: 'c'),
      );
      applyLocal(a, [const DeleteOp(NodeId('p1'))]);
      applyRemote(a, [const DeleteOp(NodeId('p2'))]);
      applyRemote(c, [const DeleteOp(NodeId('p1'))]);
      applyRemote(c, [const DeleteOp(NodeId('p2'))]);
      expect(
        a.toNodeList().map((n) => n.id).toSet(),
        c.toNodeList().map((n) => n.id).toSet(),
      );
      expect(a.pages.single.id, const NodeId('p2_page'));
      expect(
        a.childrenOf(const NodeId('p2_page')).single.id,
        const NodeId('p2_layer'),
      );
      expectConsistent(a);
      final layerOfA = a.childrenOf(a.pages.single.id).single.id;
      final ops = [mk('drawn', NodeKind.shape, layerOfA)];
      applyLocal(a, ops);
      applyRemote(c, ops);
      expect(c.isAttached(const NodeId('drawn')), isTrue);
    });

    test('a derived id that is taken gets a counter; long ids stay '
        'valid', () {
      final long = 'p' * 64;
      final d = Document.fromNodes([
        DocNode(NodeId.root, Props.empty),
        PageNode(NodeId(long), Props({K.parent: 'root', K.order: 'V'})),
      ]);
      applyRemote(d, [DeleteOp(NodeId(long))]);
      final page = d.pages.single.id.value;
      expect(NodeId.isValid(page), isTrue);
      expect(page, endsWith('_page'));
      applyRemote(d, [DeleteOp(NodeId(page))]);
      expect(d.pages.single.id.value, '${page}_page');
      expectConsistent(d);
    });
  });

  group('Delivery contract: exactly once, in server order (the transport '
      'deduplicates and orders; the kernel does not)', () {
    test('a duplicate delivery of a create re-creates the deleted nodes', () {
      final d = blankDoc();
      final create = Transaction([
        mk('g', NodeKind.group, rLayer),
        mk('s', NodeKind.shape, const NodeId('g')),
      ], origin: TxOrigin.remote);
      const delete = Transaction([
        DeleteOp(NodeId('g')),
      ], origin: TxOrigin.remote);
      d.apply(create);
      d.apply(delete);
      expect(d.contains(const NodeId('g')), isFalse);
      d.apply(create);
      expect(d.contains(const NodeId('g')), isTrue);
      expect(d.isAttached(const NodeId('s')), isTrue);
    });

    test('[delete x, create x] in one message: the create is skipped '
        '(an id never changes kind within a change set); a duplicate '
        'delivery then creates x', () {
      final d = blankDoc();
      applyLocal(d, [mk('x', NodeKind.shape, rLayer)]);
      final tx = Transaction([
        const DeleteOp(NodeId('x')),
        mk('x', NodeKind.shape, rLayer, extra: {K.text: 'new'}),
      ], origin: TxOrigin.remote);
      d.apply(tx);
      expect(d.contains(const NodeId('x')), isFalse);
      d.apply(tx);
      expect(d.nodeAs<ShapeNode>(const NodeId('x'))!.text.plainText, 'new');
    });

    test('a create in a parent deleted earlier in the stream stays '
        'detached', () {
      final d = blankDoc();
      applyRemote(d, [mk('p', NodeKind.group, rLayer)]);
      applyRemote(d, [const DeleteOp(NodeId('p'))]);
      applyRemote(d, [mk('c', NodeKind.shape, const NodeId('p'))]);
      expect(d.contains(const NodeId('c')), isTrue);
      expect(d.isAttached(const NodeId('c')), isFalse);
      expectConsistent(d);
    });

    test('an update delivered before its create is dropped', () {
      final d = blankDoc();
      final cs = applyRemote(d, [
        UpdateOp(const NodeId('s'), {K.x: 5}),
      ]);
      expect(cs.isEmpty, isTrue);
      applyRemote(d, [mk('s', NodeKind.shape, rLayer)]);
      expect(d.nodeAs<ShapeNode>(const NodeId('s'))!.x, 0);
    });
  });

  group('undo of a local create keeps other users\' content', () {
    test('a shape a remote user put inside my new group survives my undo', () {
      final d = blankDoc();
      final h = History(d);
      applyLocal(d, [mk('g', NodeKind.group, rLayer)]);
      applyRemote(d, [mk('theirs', NodeKind.shape, const NodeId('g'))]);
      h.undo();
      expect(d.contains(const NodeId('theirs')), isTrue);
    });
  });

  group('a redo() with nothing to redo does not close the open step', () {
    test('two nudge bursts separated by a redo press stay two steps', () {
      final d = blankDoc();
      final h = History(d);
      applyLocal(d, [mk('s', NodeKind.shape, rLayer)]);
      applyLocal(d, [
        UpdateOp(const NodeId('s'), {K.x: 1}),
      ], mergeKey: 'nudge');
      expect(h.redo(), isFalse);
      applyLocal(d, [
        UpdateOp(const NodeId('s'), {K.x: 2}),
      ], mergeKey: 'nudge');
      h.undo();
      expect(d.nodeAs<ShapeNode>(const NodeId('s'))!.x, 1);
    });
  });

  group('History keeps a step when applying it throws something other '
      'than DocumentError', () {
    test('a re-entrant undo() throws but keeps the step', () {
      final d = blankDoc();
      final h = History(d);
      applyLocal(d, [mk('s', NodeKind.shape, rLayer)]);
      applyLocal(d, [
        UpdateOp(const NodeId('s'), {K.x: 5}),
      ]);
      Object? caught;
      final stop = d.changes.listen((c) {
        if (c.transaction.origin != TxOrigin.local) return;
        try {
          h.undo();
        } on StateError catch (e) {
          caught = e;
        }
      });
      applyLocal(d, [
        UpdateOp(const NodeId('s'), {K.y: 7}),
      ]);
      stop();
      expect(caught, isA<StateError>());
      var steps = 0;
      while (h.undo()) {
        steps++;
      }
      expect(steps, 3);
      expect(d.contains(const NodeId('s')), isFalse);
    });

    test('a listener that throws during undo leaves the change '
        'redoable', () {
      final d = blankDoc();
      final h = History(d);
      applyLocal(d, [mk('s', NodeKind.shape, rLayer)]);
      applyLocal(d, [
        UpdateOp(const NodeId('s'), {K.x: 5}),
      ]);
      final stop = d.changes.listen((c) {
        if (c.transaction.origin == TxOrigin.history) {
          throw StateError('a buggy view listener');
        }
      });
      expect(h.undo, throwsStateError);
      stop();
      expect(d.nodeAs<ShapeNode>(const NodeId('s'))!.x, 0);
      expect(h.canRedo, isTrue);
    });
  });

  group('history merges the frames of gestures that start with a '
      'create', () {
    test(
      'a create-then-resize gesture of 2 000 frames undoes with O(1) ops',
      () {
        final d = blankDoc();
        final h = History(d);
        applyLocal(d, [mk('s', NodeKind.shape, rLayer)], mergeKey: 'draw');
        for (var i = 1; i <= 2000; i++) {
          d.apply(
            Transaction(
              [
                UpdateOp(const NodeId('s'), {K.w: i, K.h: i}),
              ],
              mergeKey: 'draw',
              interim: i < 2000,
            ),
          );
        }
        var undoOps = -1;
        d.changes.listen((c) => undoOps = c.transaction.ops.length);
        h.undo();
        expect(d.contains(const NodeId('s')), isFalse);
        expect(undoOps, lessThanOrEqualTo(2));
      },
    );
  });
}
