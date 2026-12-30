import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import 'support/peers.dart';

void main() {
  test('the frames of a gesture stay here; its end is what travels', () async {
    final hub = newHub();
    final a = await join(hub, 'a');
    final b = await join(hub, 'b');
    a.edit([
      shape('s1', extra: {'x': 0}),
    ]);
    await settle();

    a.frame([
      set('s1', {'x': 10}),
    ], 'g1');
    a.frame([
      set('s1', {'x': 20}),
    ], 'g1');
    await settle();
    expect(hub.seq, 1);
    expect(b.value('s1', 'x'), 0);
    expect(a.engine.pending, isEmpty);

    a.edit([
      set('s1', {'x': 30}),
    ], mergeKey: 'g1');
    await settle();
    expect(hub.seq, 2);
    expect(b.value('s1', 'x'), 30);
    expect(dump(a.doc), dump(hub.document));
  });

  test('a refused gesture goes back to before its first frame', () async {
    final hub = newHub();
    final a = await join(hub, 'a');
    a.edit([
      shape('s1', extra: {'x': 0, 'w': 5}),
    ]);
    await settle();
    hub.validate = (_, _) => 'read only';

    a.frame([
      set('s1', {'x': 10, 'w': 6}),
    ], 'g1');
    a.frame([
      set('s1', {'x': 20, 'w': 7}),
    ], 'g1');
    a.edit(
      [
        set('s1', {'x': 30}),
      ],
      label: 'Move',
      mergeKey: 'g1',
    );
    await settle();

    expect(a.rejected.single.label, 'Move');
    expect(a.value('s1', 'x'), 0);
    expect(a.value('s1', 'w'), 5);
    expect(dump(a.doc), dump(hub.document));
  });

  test(
    'what the frames changed and the end did not name travels too',
    () async {
      final hub = newHub();
      final a = await join(hub, 'a');
      final b = await join(hub, 'b');
      a.edit([
        shape('s1', extra: {'x': 0, 'w': 5}),
      ]);
      await settle();

      a.frame([
        set('s1', {'x': 10, 'w': 8}),
      ], 'g1');
      a.edit([
        set('s1', {'x': 30}),
      ], mergeKey: 'g1');
      await settle();

      expect(b.value('s1', 'w'), 8);
      expect(dump(a.doc), dump(hub.document));
      expect(dump(b.doc), dump(hub.document));
    },
  );

  test('a batch from someone else does not disturb a gesture under way, '
      'and the gesture still wins when it ends', () async {
    final hub = newHub();
    final a = await join(hub, 'a');
    final b = await join(hub, 'b');
    a.edit([
      shape('s1', extra: {'x': 0, 'y': 0}),
    ]);
    await settle();

    a.frame([
      set('s1', {'x': 10}),
    ], 'g1');
    b.edit([
      set('s1', {'x': 99, 'y': 50}),
    ]);
    await settle();
    expect(a.value('s1', 'x'), 10);
    expect(a.value('s1', 'y'), 50);

    a.edit([
      set('s1', {'x': 20}),
    ], mergeKey: 'g1');
    await settle();
    expect(b.value('s1', 'x'), 20);
    expect(dump(a.doc), dump(hub.document));
    expect(dump(b.doc), dump(hub.document));
  });

  test('a gesture refused after someone else changed the same property '
      'goes back to their value, not to the old one', () async {
    final hub = newHub();
    final a = await join(hub, 'a');
    final b = await join(hub, 'b');
    a.edit([
      shape('s1', extra: {'x': 0}),
    ]);
    await settle();

    a.frame([
      set('s1', {'x': 10}),
    ], 'g1');
    b.edit([
      set('s1', {'x': 99}),
    ]);
    await settle();
    hub.validate = (client, _) => client == 'a' ? 'read only' : null;
    a.edit([
      set('s1', {'x': 20}),
    ], mergeKey: 'g1');
    await settle();

    expect(a.value('s1', 'x'), 99);
    expect(dump(a.doc), dump(hub.document));
  });

  test('the node under a gesture deleted by someone else: the gesture ends '
      'without bringing it back', () async {
    final hub = newHub();
    final a = await join(hub, 'a');
    final b = await join(hub, 'b');
    a.edit([
      shape('s1', extra: {'x': 0}),
    ]);
    await settle();

    a.frame([
      set('s1', {'x': 10}),
    ], 'g1');
    b.edit([const DeleteOp(NodeId('s1'))]);
    await settle();
    expect(a.doc.contains(const NodeId('s1')), isFalse);

    a.edit([shape('s2', order: 'W')], mergeKey: 'g1');
    await settle();
    expect(a.engine.pending, isEmpty);
    expect(dump(a.doc), dump(hub.document));
    expect(dump(b.doc), dump(hub.document));
  });

  test('a cancelled gesture leaves nothing to put back later', () async {
    final hub = newHub();
    final a = await join(hub, 'a');
    final b = await join(hub, 'b');
    a.edit([
      shape('s1', extra: {'x': 0}),
    ]);
    await settle();

    a.frame([
      set('s1', {'x': 10}),
    ], 'g1');
    a.edit([
      set('s1', {'x': 0}),
    ]);
    await settle();
    b.edit([
      set('s1', {'x': 5}),
    ]);
    await settle();

    expect(a.value('s1', 'x'), 5);
    expect(dump(a.doc), dump(hub.document));
  });
}
