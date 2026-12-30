import 'package:board_core/board_core.dart';
import 'package:board_sync/board_sync.dart';

const page1 = NodeId('n1');
const layer1 = NodeId('n2');

MemorySyncHub newHub() => MemorySyncHub(ids: SequentialIdGenerator());

final class Peer {
  Peer(this.name, this.engine, this.link);

  final String name;
  final SyncEngine engine;
  final MemorySyncTransport link;
  final List<SyncRejection> rejected = [];

  Document get doc => engine.document;

  ChangeSet edit(List<Op> ops, {String label = 'edit', String? mergeKey}) =>
      doc.apply(Transaction(ops, label: label, mergeKey: mergeKey));

  ChangeSet frame(List<Op> ops, String mergeKey) =>
      doc.apply(Transaction(ops, mergeKey: mergeKey, interim: true));

  Gesture gesture(String mergeKey) => Gesture._(this, mergeKey);

  Object? value(String id, String key) => doc.node(NodeId(id))?.props[key];
}

final class Gesture {
  Gesture._(this._peer, this.mergeKey);

  final Peer _peer;

  final String mergeKey;

  List<Op>? _lastOps;
  List<Op>? _lastInverse;

  void frame(List<Op> ops) {
    final cs = _peer.frame(ops, mergeKey);
    if (cs.isEmpty) return;
    _lastOps = ops;
    _lastInverse = cs.inverse;
  }

  void commit([List<Op>? ops, String label = 'gesture']) {
    final last = _lastOps;
    final finalOps = ops ?? last ?? const <Op>[];
    final cs = finalOps.isEmpty
        ? ChangeSet.empty
        : _peer.edit(finalOps, label: label, mergeKey: mergeKey);
    if (!cs.isEmpty || last == null) return;
    _peer
      ..frame(_lastInverse!, mergeKey)
      ..edit(last, label: label, mergeKey: mergeKey);
  }
}

Future<Peer> join(MemorySyncHub hub, String name) async {
  final link = hub.connect(name);
  var n = 0;
  final engine = await SyncEngine.join(
    transport: link,
    clientId: name,
    newTxId: () => '$name:${++n}',
  );
  final peer = Peer(name, engine, link);
  engine.rejections.listen(peer.rejected.add);
  return peer;
}

Future<void> settle() async {
  for (var i = 0; i < 30; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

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

UpdateOp set(String id, Map<String, Object?> patch) =>
    UpdateOp(NodeId(id), patch);

Map<String, Object?> dump(Document doc) {
  final ids = [for (final n in doc.allNodes) n.id.value]..sort();
  return {for (final id in ids) id: doc.node(NodeId(id))!.toJson()};
}
