import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

const page1 = NodeId('n1');
const layer1 = NodeId('n2');

Document blank() => Document.blank(ids: SequentialIdGenerator());

CreateOp shape(
  String id, {
  NodeId parent = layer1,
  String order = 'V',
  Map<String, Object?> extra = const {},
}) => CreateOp(
  NodeId(id),
  NodeKind.shape,
  Props({...ShapeNode.createProps(parent: parent, order: order), ...extra}),
);

CreateOp create(
  String id,
  String kind, {
  required NodeId parent,
  String order = 'V',
  Map<String, Object?> extra = const {},
}) => CreateOp(
  NodeId(id),
  kind,
  Props({K.parent: parent.value, K.order: order, ...extra}),
);

CreateOp connector(
  String id,
  String from,
  String to, {
  NodeId parent = layer1,
}) => CreateOp(
  NodeId(id),
  NodeKind.connector,
  Props(
    ConnectorNode.createProps(
      parent: parent,
      order: 'z',
      from: BoundEndpoint(NodeId(from)),
      to: BoundEndpoint(NodeId(to)),
    ),
  ),
);

ChangeSet local(
  Document d,
  List<Op> ops, {
  String? mergeKey,
  String label = '',
}) => d.apply(Transaction(ops, mergeKey: mergeKey, label: label));

ChangeSet remote(Document d, List<Op> ops) =>
    d.apply(Transaction(ops, origin: TxOrigin.remote));

Map<NodeId, Node> snapshot(Document d) => {for (final n in d.allNodes) n.id: n};

void expectNodes(Document d, Map<NodeId, Node> snap) {
  final now = snapshot(d);
  expect(now.keys.toSet(), snap.keys.toSet());
  for (final e in snap.entries) {
    expect(now[e.key], e.value, reason: 'node ${e.key.value}');
  }
}

void expectIndexesConsistent(Document d) {
  final byParent = <NodeId, List<Node>>{};
  final attached = <NodeId, Set<NodeId>>{};
  for (final n in d.allNodes) {
    final p = n.parent;
    if (p != null) (byParent[p] ??= []).add(n);
    if (n is ConnectorNode) {
      for (final t in n.boundNodes) {
        (attached[t] ??= {}).add(n.id);
      }
    }
  }
  int cmp(Node a, Node b) {
    final c = a.order.compareTo(b.order);
    return c != 0 ? c : a.id.value.compareTo(b.id.value);
  }

  final parents = {...byParent.keys, ...d.allNodes.map((n) => n.id)};
  for (final p in parents) {
    final expected = (byParent[p] ?? [])..sort(cmp);
    expect(d.childrenOf(p), expected, reason: 'children of ${p.value}');
  }
  for (final n in d.allNodes) {
    expect(
      d.connectorsAttachedTo(n.id).map((c) => c.id).toSet(),
      attached[n.id] ?? <NodeId>{},
      reason: 'connectors on ${n.id.value}',
    );
  }
  expect(d.pages, d.childrenOf(NodeId.root).whereType<PageNode>().toList());
}
