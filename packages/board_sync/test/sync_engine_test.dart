import 'package:board_core/board_core.dart';
import 'package:board_sync/board_sync.dart';
import 'package:test/test.dart';

import 'support/peers.dart';

void main() {
  test('a change made here reaches the others', () async {
    final hub = newHub();
    final a = await join(hub, 'a');
    final b = await join(hub, 'b');

    a.edit([
      shape('s1', extra: {'x': 10}),
    ]);
    await settle();

    expect(b.value('s1', 'x'), 10);
    expect(dump(a.doc), dump(hub.document));
    expect(dump(b.doc), dump(hub.document));
    expect(a.engine.pending, isEmpty);
    expect(a.engine.lastSeq, 1);
    expect(b.engine.lastSeq, 1);
    expect(a.engine.status.isSynced, isTrue);
  });

  test('a replica that joins later starts from the snapshot', () async {
    final hub = newHub();
    final a = await join(hub, 'a');
    a.edit([
      shape('s1', extra: {'x': 1}),
    ]);
    a.edit([
      set('s1', {'x': 2}),
    ]);
    await settle();

    final c = await join(hub, 'c');
    expect(c.engine.lastSeq, 2);
    expect(dump(c.doc), dump(hub.document));
  });

  test('two people on the same property: the last to arrive wins, '
      'for everybody', () async {
    final hub = newHub();
    final a = await join(hub, 'a');
    final b = await join(hub, 'b');
    a.edit([
      shape('s1', extra: {'x': 0}),
    ]);
    await settle();

    a.link.holdPushes = true;
    a.edit([
      set('s1', {'x': 1}),
    ]);
    b.edit([
      set('s1', {'x': 2}),
    ]);
    await settle();
    expect(hub.document.node(const NodeId('s1'))!.props['x'], 2);
    expect(a.value('s1', 'x'), 1);
    expect(b.value('s1', 'x'), 2);

    a.link.releasePushes();
    await settle();
    expect(a.value('s1', 'x'), 1);
    expect(b.value('s1', 'x'), 1);
    expect(dump(a.doc), dump(hub.document));
    expect(dump(b.doc), dump(hub.document));
  });

  test('different properties of the same node both survive', () async {
    final hub = newHub();
    final a = await join(hub, 'a');
    final b = await join(hub, 'b');
    a.edit([
      shape('s1', extra: {'x': 0, 'y': 0}),
    ]);
    await settle();

    a.link.holdPushes = true;
    b.link.holdPushes = true;
    a.edit([
      set('s1', {'x': 5}),
    ]);
    b.edit([
      set('s1', {'y': 7}),
    ]);
    await settle();
    b.link.releasePushes();
    a.link.releasePushes();
    await settle();

    for (final p in [a, b]) {
      expect(p.value('s1', 'x'), 5);
      expect(p.value('s1', 'y'), 7);
      expect(dump(p.doc), dump(hub.document));
    }
  });

  test('an update that loses to a delete stays lost everywhere', () async {
    final hub = newHub();
    final a = await join(hub, 'a');
    final b = await join(hub, 'b');
    a.edit([shape('s1')]);
    await settle();

    a.link.holdPushes = true;
    a.edit([
      set('s1', {'x': 9}),
    ]);
    b.edit([const DeleteOp(NodeId('s1'))]);
    await settle();
    expect(a.doc.contains(const NodeId('s1')), isFalse);

    a.link.releasePushes();
    await settle();
    expect(a.engine.pending, isEmpty);
    expect(dump(a.doc), dump(hub.document));
    expect(dump(b.doc), dump(hub.document));
  });

  test('work done offline is kept in order and sent on reconnection', () async {
    final hub = newHub();
    final a = await join(hub, 'a');
    final b = await join(hub, 'b');

    a.link.online = false;
    a.edit([
      shape('s1', extra: {'x': 1}),
    ]);
    a.edit([
      set('s1', {'x': 2}),
    ]);
    a.edit([shape('s2', order: 'W')]);
    b.edit([shape('s3', order: 'X')]);
    await settle();
    expect(a.engine.pending, hasLength(3));
    expect(a.engine.status.isSynced, isFalse);
    expect(a.doc.contains(const NodeId('s3')), isFalse);
    expect(hub.seq, 1);

    a.link.online = true;
    await settle();
    expect(a.engine.pending, isEmpty);
    expect(hub.log.map((b) => b.txId), ['b:1', 'a:1', 'a:2', 'a:3']);
    expect(dump(a.doc), dump(hub.document));
    expect(dump(b.doc), dump(hub.document));
  });

  test('a lost announcement is fetched, a repeated one is ignored', () async {
    final hub = newHub();
    final a = await join(hub, 'a');
    final b = await join(hub, 'b');
    b.link.autoDeliver = false;

    a.edit([
      shape('s1', extra: {'x': 1}),
    ]);
    a.edit([
      set('s1', {'x': 2}),
    ]);
    a.edit([
      set('s1', {'x': 3}),
    ]);
    await settle();
    expect(b.link.inbox, 3);

    b.link.dropNext();
    b.link.deliverAt(1);
    await settle();
    expect(b.value('s1', 'x'), 3);
    expect(b.engine.lastSeq, 3);

    b.link.deliver();
    await settle();
    expect(b.value('s1', 'x'), 3);
    expect(dump(b.doc), dump(hub.document));
  });

  test('a refused transaction is taken back and reported; what came after '
      'it is kept', () async {
    final hub = newHub();
    final a = await join(hub, 'a');
    final b = await join(hub, 'b');
    a.edit([
      shape('s1', extra: {'x': 1}),
    ]);
    await settle();
    hub.validate = (_, ops) =>
        ops.any((op) => op is UpdateOp && op.patch['x'] == 13)
        ? 'unlucky'
        : null;

    a.link.holdPushes = true;
    a.edit([
      set('s1', {'x': 13}),
    ], label: 'Move');
    a.edit([
      set('s1', {'y': 4}),
    ]);
    expect(a.value('s1', 'x'), 13);
    await settle();
    a.link.holdPushes = false;
    a.link.releasePushes();
    await settle();

    expect(a.rejected.single.label, 'Move');
    expect(a.rejected.single.reason, 'unlucky');
    expect(a.value('s1', 'x'), 1);
    expect(a.value('s1', 'y'), 4);
    expect(a.engine.pending, isEmpty);
    expect(dump(a.doc), dump(hub.document));
    expect(dump(b.doc), dump(hub.document));
  });

  test(
    'a push whose answer was lost is sent again and committed once',
    () async {
      final hub = newHub();
      final a = await join(hub, 'a');
      final b = await join(hub, 'b');
      a.link
        ..holdPushes = true
        ..autoDeliver = false;
      a.edit([
        shape('s1', extra: {'x': 1}),
      ]);
      await settle();
      a.link.releasePushes(loseAnswer: true);
      await settle();
      expect(hub.seq, 1);
      expect(a.engine.pending, hasLength(1));

      a.link
        ..holdPushes = false
        ..dropNext();
      await a.engine.retry();
      await settle();
      expect(hub.seq, 1);
      expect(a.engine.pending, isEmpty);
      expect(dump(a.doc), dump(hub.document));
      expect(dump(b.doc), dump(hub.document));
    },
  );

  test('the queue survives a restart', () async {
    final hub = newHub();
    final a = await join(hub, 'a');
    final b = await join(hub, 'b');
    a.link.online = false;
    a.edit([
      shape('s1', extra: {'x': 1}),
    ]);
    a.edit([
      set('s1', {'x': 2}),
    ]);
    await settle();

    final stored = SyncQueueState.fromJson(a.engine.queueState.toJson());
    final nodes = [for (final n in a.doc.allNodes) Node.fromJson(n.toJson())];
    await a.engine.dispose();
    await a.link.close();
    b.edit([shape('s9', order: 'X')]);
    await settle();

    final link = hub.connect('a');
    final again = SyncEngine(
      document: Document.fromNodes(nodes),
      transport: link,
      clientId: 'a',
      resume: stored,
    )..start();
    await settle();

    expect(again.pending, isEmpty);
    expect(hub.log.map((b) => b.txId), ['b:1', 'a:1', 'a:2']);
    expect(dump(again.document), dump(hub.document));
    expect(dump(b.doc), dump(hub.document));
  });

  test('a replica too far behind is told to reload', () async {
    final hub = newHub();
    final a = await join(hub, 'a');
    final b = await join(hub, 'b');
    b.link.online = false;
    a.edit([shape('s1')]);
    a.edit([
      set('s1', {'x': 2}),
    ]);
    await settle();
    hub.truncateLog(2);

    final seen = <SyncStatus>[];
    b.engine.changes.listen(seen.add);
    b.link.online = true;
    await settle();

    expect(b.engine.status.stale, isTrue);
    expect(seen.last.stale, isTrue);
    expect(b.engine.status.isSynced, isFalse);
  });

  test('nothing the engine applies lands in the undo history', () async {
    final hub = newHub();
    final a = await join(hub, 'a');
    final b = await join(hub, 'b');
    final history = History(a.doc);
    a.edit([
      shape('s1', extra: {'x': 0}),
    ]);
    await settle();

    a.link.holdPushes = true;
    a.edit([
      set('s1', {'x': 1}),
    ]);
    b.edit([
      set('s1', {'x': 2}),
    ]);
    b.edit([shape('s2', order: 'W')]);
    await settle();
    a.link
      ..holdPushes = false
      ..releasePushes();
    await settle();

    expect(history.undo(), isTrue);
    expect(history.undo(), isTrue);
    expect(history.undo(), isFalse);
    await settle();
    expect(a.doc.contains(const NodeId('s1')), isFalse);
    expect(a.doc.contains(const NodeId('s2')), isTrue);
    expect(dump(a.doc), dump(hub.document));
    expect(dump(b.doc), dump(hub.document));
  });
}
