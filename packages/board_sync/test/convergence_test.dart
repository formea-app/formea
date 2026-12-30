import 'dart:io';
import 'dart:math';

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import 'support/peers.dart';

void main() {
  final steps = int.parse(Platform.environment['STEPS'] ?? '80');
  for (final seed in [for (var s = 1; s <= 150; s++) s]) {
    test('three replicas converge (seed $seed)', () async {
      final rnd = Random(seed);
      final hub = newHub();
      final peers = [
        await join(hub, 'a'),
        await join(hub, 'b'),
        await join(hub, 'c'),
      ];
      var made = 0;
      final open = <Peer, Gesture>{};

      bool attached(Document doc, NodeId id) {
        var n = doc.node(id);
        for (var guard = 0; n != null && guard < 64; guard++) {
          if (n.id == NodeId.root) return true;
          final parent = n.parent;
          n = parent == null ? null : doc.node(parent);
        }
        return false;
      }

      List<NodeId> shapesOf(Peer p) => [
        for (final n in p.doc.allNodes)
          if ((n is ShapeNode || n is GroupNode) && attached(p.doc, n.id)) n.id,
      ];

      void localEdit(Peer p) {
        final ids = shapesOf(p);
        final roll = rnd.nextInt(10);
        final List<Op> ops;
        if (ids.isEmpty || roll < 3) {
          final id = '${p.name}${++made}';
          ops = roll == 0
              ? [
                  CreateOp(
                    NodeId(id),
                    NodeKind.group,
                    Props({
                      K.parent: layer1.value,
                      K.order: 'V${rnd.nextInt(9)}',
                    }),
                  ),
                ]
              : [
                  shape(
                    id,
                    order: 'V${rnd.nextInt(9)}',
                    extra: {'x': rnd.nextInt(100)},
                  ),
                ];
        } else if (roll < 7) {
          final key = const ['x', 'y', 'w'][rnd.nextInt(3)];
          ops = [
            UpdateOp(ids[rnd.nextInt(ids.length)], {
              key: rnd.nextBool() ? rnd.nextInt(100) : null,
            }),
          ];
        } else if (roll < 8) {
          ops = [DeleteOp(ids[rnd.nextInt(ids.length)])];
        } else {
          final id = ids[rnd.nextInt(ids.length)];
          final groups = [
            for (final n in p.doc.allNodes)
              if (n is GroupNode && n.id != id && attached(p.doc, n.id)) n.id,
          ];
          final to = groups.isEmpty || rnd.nextBool()
              ? layer1
              : groups[rnd.nextInt(groups.length)];
          ops = [
            UpdateOp(id, {K.parent: to.value, K.order: 'V${rnd.nextInt(9)}'}),
          ];
        }
        final gesture = open.remove(p);
        try {
          if (gesture != null) {
            gesture.commit(ops);
          } else if (ops.single is UpdateOp && rnd.nextInt(3) == 0) {
            final g = p.gesture('g${p.name}${++made}')..frame(ops);
            open[p] = g;
            if (rnd.nextBool()) {
              final op = ops.single as UpdateOp;
              g.commit(
                rnd.nextBool()
                    ? null
                    : [
                        UpdateOp(op.id, {
                          for (final k in op.patch.keys)
                            k: k == K.parent || k == K.order
                                ? op.patch[k]
                                : rnd.nextInt(100),
                        }),
                      ],
              );
              open.remove(p);
            }
          } else {
            p.edit(ops);
          }
        } on DocumentError {
          if (gesture != null) open[p] = gesture;
        }
      }

      for (var step = 0; step < steps; step++) {
        final p = peers[rnd.nextInt(peers.length)];
        switch (rnd.nextInt(14)) {
          case 0:
            p.link.online = !(p.link.state.index == 1);
          case 1:
            p.link.autoDeliver = !p.link.autoDeliver;
          case 2:
            p.link.deliver(1 + rnd.nextInt(3));
          case 3:
            p.link.holdPushes = !p.link.holdPushes;
          case 4:
            p.link.releasePushes(
              count: 1 + rnd.nextInt(2),
              loseAnswer: rnd.nextInt(4) == 0,
            );
          case 5:
            if (p.link.inbox > 0 && rnd.nextBool()) p.link.dropNext();
          case 6:
            if (p.link.inbox > 1) {
              p.link.deliverAt(1 + rnd.nextInt(p.link.inbox - 1));
            }
          default:
            localEdit(p);
        }
        if (rnd.nextInt(3) == 0) await settle();
      }

      for (final MapEntry(key: p, value: gesture) in open.entries) {
        gesture.commit([shape('end${p.name}', order: 'Z')]);
      }
      for (var round = 0; round < 6; round++) {
        for (final p in peers) {
          p.link
            ..online = true
            ..holdPushes = false
            ..autoDeliver = true
            ..releasePushes()
            ..deliver();
          await p.engine.retry();
        }
        await settle();
      }

      final truth = dump(hub.document);
      for (final p in peers) {
        expect(p.engine.pending, isEmpty, reason: '${p.name} still owes');
        expect(p.engine.lastSeq, hub.seq, reason: '${p.name} is behind');
        expect(dump(p.doc), truth, reason: '${p.name} differs from the hub');
      }
    });
  }
}
