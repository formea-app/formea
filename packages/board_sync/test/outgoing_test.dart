import 'package:board_core/board_core.dart';
import 'package:board_sync/board_sync.dart';
import 'package:test/test.dart';

import 'support/peers.dart';

final class _NoSecrets implements OutgoingFilter {
  static Json? _clean(Node n) => {
    for (final e in n.data.entries)
      if (e.key != 'secret') e.key: e.value,
  };

  @override
  List<Set<NodeId>> besides(Document document, List<Op> ops) {
    final ids = [for (final n in document.allNodes.whereType<ShapeNode>()) n.id]
      ..sort((a, b) => a.value.compareTo(b.value));
    return [
      ids.take(2).toSet(),
      for (final id in ids.skip(2)) {id},
    ];
  }

  @override
  List<Op> outgoing(Document document, List<Op> ops, Set<NodeId> also) => [
    ...ops,
    for (final id in also)
      if (document.node(id) case final n?) UpdateOp(id, {K.data: _clean(n)}),
  ];

  @override
  List<Set<NodeId>> confirmed(Document document, List<Op> ops) {
    final again = {
      for (final op in ops)
        if (op case UpdateOp(:final id, :final patch))
          if (document.node(id) case final n?
              when patch.containsKey(K.data) &&
                  !jsonEquals(patch[K.data], _clean(n)))
            id,
    };
    return [if (again.isNotEmpty) again];
  }
}

Peer _peer(MemorySyncHub hub, String name, {SyncQueueState? resume}) {
  final link = hub.connect(name);
  var n = resume == null ? 0 : 100;
  return Peer(
    name,
    SyncEngine(
      document: Document.fromNodes(hub.document.allNodes.toList()),
      transport: link,
      clientId: name,
      resume: resume,
      newTxId: () => '$name:${++n}',
      filter: _NoSecrets(),
    )..start(),
    link,
  );
}

void main() {
  late MemorySyncHub hub;
  setUp(() {
    hub = newHub();
    hub.document.apply(
      Transaction([
        for (final id in ['s1', 's2', 's3'])
          shape(
            id,
            extra: {
              K.data: {'secret': 'x', 'open': '1'},
            },
          ),
      ]),
    );
  });

  test('says the rest of it with the edit, in runs behind it', () async {
    final a = _peer(hub, 'a');
    a.edit([
      set('s1', {K.x: 5}),
    ]);
    expect(a.engine.pending.map((p) => p.also.length), [2, 1]);
    await settle();
    expect(hub.log.map((b) => b.ops.length), [3, 1]);
    for (final id in ['s1', 's2', 's3']) {
      expect(hub.document.node(NodeId(id))!.data, {'open': '1'});
      expect(a.doc.node(NodeId(id))!.data, {'secret': 'x', 'open': '1'});
    }
    expect(a.engine.pending, isEmpty);
  });

  test('the queue keeps whom to speak of, not what', () async {
    final a = _peer(hub, 'a');
    a.link.online = false;
    a.edit([
      set('s1', {K.x: 5}),
    ]);
    final json = a.engine.queueState.toJson();
    expect('$json', isNot(contains('secret')));
    await a.engine.dispose();

    final b = _peer(hub, 'a', resume: SyncQueueState.fromJson(json));
    await settle();
    expect(b.engine.pending, isEmpty);
    expect(hub.document.node(const NodeId('s1'))!.props[K.x], 5);
    expect(hub.document.node(const NodeId('s3'))!.data, {'open': '1'});
  });

  test('a queue of before says nothing besides its edits', () {
    final tx = PendingTx(txId: 't', ops: const [], inverse: const []);
    expect(tx.toJson().containsKey('also'), isFalse);
    expect(PendingTx.fromJson(tx.toJson()).also, isEmpty);
  });

  test('what somebody else changed meanwhile is said again', () async {
    final a = _peer(hub, 'a');
    final b = await join(hub, 'b');
    a.link.autoDeliver = false;
    b.edit([
      set('s1', {
        K.data: {'open': '2'},
      }),
    ]);
    await settle();
    a.edit([
      set('s1', {K.x: 5}),
    ]);
    await settle();
    expect(hub.document.node(const NodeId('s1'))!.data, {'open': '1'});
    a.link
      ..autoDeliver = true
      ..deliver();
    await settle();
    expect(hub.document.node(const NodeId('s1'))!.data, {'open': '2'});
    expect(a.doc.node(const NodeId('s1'))!.data, {'open': '2'});
    expect(b.doc.node(const NodeId('s1'))!.data, {'open': '2'});
    expect(a.engine.pending, isEmpty);
  });
}
