import 'package:board_core/src/document/change_set.dart';
import 'package:board_core/src/document/document.dart';
import 'package:board_core/src/document/op.dart';
import 'package:board_core/src/document/transaction.dart';
import 'package:board_core/src/model/keys.dart';
import 'package:board_core/src/model/node.dart';
import 'package:board_core/src/model/props.dart';
import 'package:board_core/src/util/ids.dart';
import 'package:test/test.dart';

export 'package:board_core/src/document/change_set.dart';
export 'package:board_core/src/document/document.dart';
export 'package:board_core/src/document/document_error.dart';
export 'package:board_core/src/document/history.dart';
export 'package:board_core/src/document/op.dart';
export 'package:board_core/src/document/transaction.dart';
export 'package:board_core/src/geometry/affine2.dart';
export 'package:board_core/src/geometry/path_builder.dart';
export 'package:board_core/src/geometry/path_data.dart';
export 'package:board_core/src/geometry/rect2.dart';
export 'package:board_core/src/geometry/vec2.dart';
export 'package:board_core/src/model/keys.dart';
export 'package:board_core/src/model/node.dart';
export 'package:board_core/src/model/props.dart';
export 'package:board_core/src/util/emitter.dart';
export 'package:board_core/src/util/fractional_index.dart';
export 'package:board_core/src/util/ids.dart';
export 'package:board_core/src/util/json.dart';
export 'package:board_core/src/values/color.dart';
export 'package:board_core/src/values/endpoint.dart';
export 'package:board_core/src/values/enums.dart';
export 'package:board_core/src/values/fill.dart';
export 'package:board_core/src/values/rich_text.dart';
export 'package:board_core/src/values/stroke.dart';
export 'package:board_core/src/values/text.dart';

const NodeId rPage = NodeId('n1');

const NodeId rLayer = NodeId('n2');

Document blankDoc({String prefix = 'n'}) =>
    Document.blank(ids: SequentialIdGenerator(prefix: prefix));

CreateOp mk(
  String id,
  String kind,
  NodeId parent, {
  String order = 'V',
  Map<String, Object?> extra = const {},
}) => CreateOp(
  NodeId(id),
  kind,
  Props({K.parent: parent.value, K.order: order, ...extra}),
);

ChangeSet applyLocal(Document d, List<Op> ops, {String? mergeKey}) =>
    d.apply(Transaction(ops, mergeKey: mergeKey));

ChangeSet applyRemote(Document d, List<Op> ops) =>
    d.apply(Transaction(ops, origin: TxOrigin.remote));

Map<NodeId, Node> nodesOf(Document d) => {for (final n in d.allNodes) n.id: n};

void expectConsistent(Document d, {String reason = ''}) {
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
    final seen = <NodeId>{n.id};
    var cur = n.parent;
    while (cur != null) {
      expect(seen.add(cur), isTrue, reason: 'cycle through ${n.id} $reason');
      cur = d.node(cur)?.parent;
    }
  }
  int cmp(Node a, Node b) {
    final c = a.order.compareTo(b.order);
    return c != 0 ? c : a.id.value.compareTo(b.id.value);
  }

  final parents = {...byParent.keys, ...d.allNodes.map((n) => n.id)};
  for (final p in parents) {
    final expected = (byParent[p] ?? [])..sort(cmp);
    expect(
      d.childrenOf(p).map((n) => n.id).toList(),
      expected.map((n) => n.id).toList(),
      reason: 'children of ${p.value} $reason',
    );
    for (var i = 0; i < expected.length; i++) {
      expect(
        identical(d.childrenOf(p)[i], d.node(expected[i].id)),
        isTrue,
        reason: 'childrenOf(${p.value}) holds a stale node $reason',
      );
    }
  }
  for (final t in {...attached.keys, ...d.allNodes.map((n) => n.id)}) {
    expect(
      d.connectorsAttachedTo(t).map((c) => c.id).toSet(),
      attached[t] ?? <NodeId>{},
      reason: 'connectors on ${t.value} $reason',
    );
  }
  expect(d.node(NodeId.root), isA<DocNode>(), reason: 'root $reason');
  expect(
    d.pages.map((p) => p.id).toList(),
    d.childrenOf(NodeId.root).whereType<PageNode>().map((p) => p.id).toList(),
    reason: 'pages cache $reason',
  );
}

void expectSameNodes(Document d, Map<NodeId, Node> snap, {String reason = ''}) {
  final now = nodesOf(d);
  expect(now.keys.toSet(), snap.keys.toSet(), reason: 'ids $reason');
  for (final e in snap.entries) {
    expect(now[e.key], e.value, reason: 'node ${e.key.value} $reason');
  }
}
