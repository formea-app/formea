import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  group('lenient application (remote, load)', () {
    test('create of an existing id is ignored', () {
      final d = blank();
      local(d, [
        shape('a', extra: {K.x: 1}),
      ]);
      final cs = remote(d, [
        shape('a', extra: {K.x: 2}),
      ]);
      expect(cs.isEmpty, isTrue);
      expect(d.nodeAs<ShapeNode>(const NodeId('a'))!.x, 1);
    });

    test('update/delete of a missing id is ignored; the rest applies', () {
      final d = blank();
      local(d, [shape('a')]);
      final cs = remote(d, [
        UpdateOp(const NodeId('ghost'), {K.x: 1}),
        const DeleteOp(NodeId('ghost')),
        UpdateOp(const NodeId('a'), {K.x: 7}),
      ]);
      expect(cs.touched, {const NodeId('a')});
      expect(d.nodeAs<ShapeNode>(const NodeId('a'))!.x, 7);
    });

    test('a patch that would create a cycle drops its parent key only', () {
      final d = blank();
      local(d, [
        create('g1', NodeKind.group, parent: layer1),
        create('g2', NodeKind.group, parent: const NodeId('g1')),
      ]);
      final cs = remote(d, [
        UpdateOp(const NodeId('g1'), {K.parent: 'g2', K.name: 'kept'}),
      ]);
      final g1 = d.node(const NodeId('g1'))!;
      expect(g1.parent, layer1);
      expect(g1.name, 'kept');
      expect(cs.updated[const NodeId('g1')]!.keys, {K.name});
    });

    test('a child arriving before its parent is detached, then attaches', () {
      final d = blank();
      remote(d, [shape('child', parent: const NodeId('g'))]);
      const child = NodeId('child');
      expect(d.contains(child), isTrue);
      expect(d.allNodes.map((n) => n.id), contains(child));
      expect(d.isAttached(child), isFalse);
      expect(
        d.descendantsOf(NodeId.root).map((n) => n.id),
        isNot(contains(child)),
      );
      expect(d.toNodeList().last.id, child);
      expect(d.childrenOf(const NodeId('g')).single.id, child);

      remote(d, [create('g', NodeKind.group, parent: layer1)]);
      expect(d.isAttached(child), isTrue);
      expect(d.descendantsOf(layer1).map((n) => n.id.value), ['g', 'child']);
      expectIndexesConsistent(d);
    });

    test('a create with an invalid order goes last in its parent', () {
      final d = blank();
      local(d, [shape('a', order: 'm')]);
      remote(d, [shape('b', order: 'not valid!')]);
      final b = d.node(const NodeId('b'))!;
      expect(FractionalIndex.isValid(b.order), isTrue);
      expect(b.order.compareTo('m') > 0, isTrue);
    });

    test('an update with an invalid order keeps the current order', () {
      final d = blank();
      local(d, [shape('a', order: 'm')]);
      for (final bad in <Object?>[null, 'not valid!', 7, 'a0']) {
        final cs = remote(d, [
          UpdateOp(const NodeId('a'), {K.order: bad, K.x: 4}),
        ]);
        expect(d.node(const NodeId('a'))!.order, 'm');
        expect(cs.updated[const NodeId('a')]?.keys ?? {K.x}, {K.x});
      }
    });

    test('a detached node without a valid order gets one when it attaches', () {
      final d = blank();
      remote(d, [
        CreateOp(const NodeId('g'), NodeKind.group, Props({K.order: 5})),
      ]);
      expect(d.node(const NodeId('g'))!.parent, isNull);
      remote(d, [
        UpdateOp(const NodeId('g'), {K.parent: layer1.value}),
      ]);
      expect(FractionalIndex.isValid(d.node(const NodeId('g'))!.order), isTrue);
    });

    test('a create closing a cycle with detached nodes drops its parent', () {
      final d = blank();
      remote(d, [create('x', NodeKind.group, parent: const NodeId('y'))]);
      remote(d, [create('y', NodeKind.group, parent: const NodeId('x'))]);
      expect(d.node(const NodeId('y'))!.parent, isNull);
      expect(d.ancestorsOf(const NodeId('x')).map((n) => n.id.value), ['y']);
    });

    test('kind changes and root parent/order are dropped, not thrown', () {
      final d = blank();
      local(d, [shape('a')]);
      remote(d, [
        UpdateOp(const NodeId('a'), {K.kind: 'image', K.x: 3}),
        UpdateOp(NodeId.root, {K.parent: 'x', K.order: 'V', K.title: 'T'}),
        create('r', NodeKind.doc, parent: NodeId.root),
      ]);
      expect(d.node(const NodeId('a')), isA<ShapeNode>());
      expect(d.nodeAs<ShapeNode>(const NodeId('a'))!.x, 3);
      expect(d.root.title, 'T');
      expect(d.root.props.has(K.parent), isFalse);
      expect(d.contains(const NodeId('r')), isFalse);
    });

    test('deleting the last page leaves a blank page and layer', () {
      final d = blank();
      final cs = remote(d, [const DeleteOp(page1)]);
      expect(cs.deleted.keys.toSet(), {page1, layer1});
      expect(d.pages, hasLength(1));
      expect(d.childrenOf(d.pages.single.id).single, isA<LayerNode>());
      expect(cs.created, hasLength(2));
    });

    test('load transactions are lenient too', () {
      final d = blank();
      final cs = d.apply(
        Transaction([shape('a'), shape('a')], origin: TxOrigin.load),
      );
      expect(cs.created.keys, [const NodeId('a')]);
    });
  });

  group('Document.fromNodes', () {
    Node n(String id, String kind, Map<String, Object?> props) =>
        Node.decode(NodeId(id), kind, Props(props));

    test('a missing root is created; no page gets a blank page and layer', () {
      final d = Document.fromNodes(const []);
      expect(d.root, isA<DocNode>());
      expect(d.pages, hasLength(1));
      expect(d.childrenOf(d.pages.single.id).single, isA<LayerNode>());
      expect(d.revision, 0);
    });

    test('keeps structure, detached nodes and unknown data', () {
      final nodes = [
        n('root', 'doc', {K.title: 'T'}),
        n('p', 'page', {K.parent: 'root', K.order: 'V'}),
        n('l', 'layer', {K.parent: 'p', K.order: 'V'}),
        n('s', 'shape', {K.parent: 'l', K.order: 'V', 'future': 1}),
        n('u', 'frame', {K.parent: 'l', K.order: 'W'}),
        n('orphan', 'shape', {K.parent: 'gone', K.order: 'V'}),
        n('s', 'shape', {K.parent: 'l', K.order: 'X'}),
      ];
      final d = Document.fromNodes(nodes);
      expect(d.nodeCount, 6);
      expect(d.root.title, 'T');
      expect(d.node(const NodeId('s'))!.order, 'V');
      expect(d.node(const NodeId('s'))!.props['future'], 1);
      expect(d.node(const NodeId('u')), isA<UnknownNode>());
      expect(d.isAttached(const NodeId('orphan')), isFalse);
      expect(d.toNodeList().map((x) => x.id.value), [
        'root',
        'p',
        'l',
        's',
        'u',
        'orphan',
      ]);
      expectIndexesConsistent(d);
      final again = Document.fromNodes(d.toNodeList());
      expectNodes(again, snapshot(d));
    });

    test('breaks cycles, fixes orders, replaces a bad root', () {
      final d = Document.fromNodes([
        n('root', 'shape', {}),
        n('p', 'page', {K.parent: 'root', K.order: 'V'}),
        n('l', 'layer', {K.parent: 'p', K.order: 'V'}),
        n('a', 'group', {K.parent: 'b', K.order: 'V'}),
        n('b', 'group', {K.parent: 'a', K.order: 'V'}),
        n('s1', 'shape', {K.parent: 'l', K.order: '??'}),
        n('s2', 'shape', {K.parent: 'l', K.order: 'm'}),
        n('s3', 'shape', {K.parent: 'l'}),
      ]);
      expect(d.root, isA<DocNode>());
      expect(d.node(const NodeId('b'))!.parent, isNull);
      expect(d.node(const NodeId('a'))!.parent, const NodeId('b'));
      expect(d.childrenOf(const NodeId('l')).map((x) => x.id.value), [
        's2',
        's1',
        's3',
      ]);
      expectIndexesConsistent(d);
    });
  });
}
