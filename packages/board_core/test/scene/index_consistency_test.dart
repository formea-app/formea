import 'dart:math';

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

import 'support/scene_fixtures.dart';

void main() {
  for (final (name, ConnectorRouter Function() router) in [
    ('straight lines', StraightRouter.new),
    ('the standard router', StandardConnectorRouter.new),
  ]) {
    test('incremental scene equals a fresh scene under 2 000 random '
        'transactions, with $name', () {
      final rnd = Random(20261205);
      final doc = blankDoc();
      final scene = sceneOf(doc, router: router());
      var counter = 0;
      NodeId fresh() => NodeId('r${++counter}');
      final pendingParents = <NodeId>[];
      var applied = 0, rejected = 0, found = 0, hits = 0, attachedLate = 0;

      run(doc, [
        CreateOp(
          const NodeId('L2'),
          NodeKind.layer,
          Props(LayerNode.createProps(parent: page1, order: 'W')),
        ),
        CreateOp(
          const NodeId('P2'),
          NodeKind.page,
          Props(PageNode.createProps(order: 'z')),
        ),
        CreateOp(
          const NodeId('L3'),
          NodeKind.layer,
          Props(LayerNode.createProps(parent: const NodeId('P2'), order: 'V')),
        ),
      ]);

      List<Node> nodesWhere(bool Function(Node n) test) => [
        for (final n in doc.allNodes)
          if (test(n)) n,
      ];
      T pick<T>(List<T> xs) => xs[rnd.nextInt(xs.length)];
      double coord() => rnd.nextDouble() * 3000 - 1500;
      double size() => rnd.nextInt(30) == 0
          ? 1500 + rnd.nextDouble() * 2000
          : 5 + rnd.nextDouble() * 300;
      String order() =>
          String.fromCharCode(0x41 + rnd.nextInt(26)) +
          String.fromCharCode(0x61 + rnd.nextInt(26));

      NodeId contentParent() {
        final parents = nodesWhere(
          (n) =>
              n is LayerNode ||
              n is GroupNode ||
              (n is ShapeNode && n.shape == 't.container'),
        );
        return pick(parents).id;
      }

      Endpoint endpoint() {
        final boxed = nodesWhere((n) => n is ShapeNode || n is ImageNode);
        if (boxed.isEmpty || rnd.nextInt(4) == 0) {
          return FreeEndpoint(Vec2(coord(), coord()));
        }
        final Anchor anchor = rnd.nextBool()
            ? const AutoAnchor()
            : FixedAnchor(rnd.nextDouble(), rnd.nextDouble());
        final target = rnd.nextInt(10) == 0
            ? const NodeId('ghost')
            : pick(boxed).id;
        return BoundEndpoint(
          target,
          anchor: anchor,
          fallback: Vec2(coord(), coord()),
        );
      }

      Op createOp() {
        final id = fresh();
        final parent = contentParent();
        switch (rnd.nextInt(10)) {
          case 0:
            return CreateOp(
              id,
              NodeKind.group,
              Props(GroupNode.createProps(parent: parent, order: order())),
            );
          case 1:
          case 2:
            return connectorOp(
              id.value,
              parent: parent,
              order: order(),
              from: endpoint(),
              to: endpoint(),
              route: pick(RouteKind.values),
              endMarker: rnd.nextBool() ? Marker.arrow : Marker.none,
              text: rnd.nextInt(4) == 0 ? 'label' : '',
            );
          case 3:
            return CreateOp(
              id,
              NodeKind.ink,
              Props(
                InkNode.createProps(
                  parent: parent,
                  order: order(),
                  x: coord(),
                  y: coord(),
                  w: size(),
                  h: size(),
                  rotation: rnd.nextInt(4) * 30.0,
                  samples: [
                    for (var i = 0; i < 5; i++)
                      InkSample(rnd.nextDouble() * 100, rnd.nextDouble() * 100),
                  ],
                ),
              ),
            );
          case 4:
            return CreateOp(
              id,
              NodeKind.image,
              Props(
                ImageNode.createProps(
                  parent: parent,
                  order: order(),
                  x: coord(),
                  y: coord(),
                  w: size(),
                  h: size(),
                  rotation: rnd.nextInt(8) * 45.0,
                ),
              ),
            );
          case 5:
            return CreateOp(
              id,
              'future',
              Props({
                K.parent: parent.value,
                K.order: order(),
                K.x: coord(),
                K.y: coord(),
                K.w: size(),
                K.h: size(),
              }),
            );
          default:
            return shapeOp(
              id.value,
              parent: parent,
              order: order(),
              shape: pick(const [
                't.rect',
                't.ellipse',
                't.diamond',
                't.container',
                't.bracket',
                't.art',
                't.round',
              ]),
              x: coord(),
              y: coord(),
              w: size(),
              h: size(),
              rotation: rnd.nextInt(3) == 0 ? rnd.nextInt(360).toDouble() : 0,
              flipH: rnd.nextInt(5) == 0,
              flipV: rnd.nextInt(5) == 0,
              hidden: rnd.nextInt(15) == 0,
              stroke: StrokeSpec(width: rnd.nextDouble() * 6),
              text: rnd.nextInt(3) == 0 ? 'some text here' : '',
            );
        }
      }

      Op? updateOp() {
        final content = nodesWhere(
          (n) =>
              n is ShapeNode ||
              n is ConnectorNode ||
              n is InkNode ||
              n is ImageNode ||
              n is GroupNode ||
              n is UnknownNode,
        );
        if (content.isEmpty) return null;
        final n = pick(content);
        switch (rnd.nextInt(9)) {
          case 0:
            if (n is ConnectorNode) {
              return UpdateOp(n.id, {
                rnd.nextBool() ? K.from : K.to: endpoint().toJson(),
              });
            }
            return UpdateOp(n.id, {K.w: size(), K.h: size()});
          case 1:
            return UpdateOp(n.id, {
              K.rot: rnd.nextInt(360),
              K.flipH: rnd.nextBool(),
            });
          case 2:
            final target = contentParent();
            final ancestors = {for (final a in doc.ancestorsOf(target)) a.id};
            if (target == n.id || ancestors.contains(n.id)) return null;
            return UpdateOp(n.id, {K.parent: target.value});
          case 3:
            return DeleteOp(n.id);
          case 4:
            final any = pick(
              nodesWhere((x) => x is! DocNode && x is! PageNode),
            );
            return UpdateOp(any.id, {K.hidden: rnd.nextBool()});
          case 5:
            return UpdateOp(n.id, {K.order: order()});
          case 6:
            return UpdateOp(n.id, {K.text: 'changed ${rnd.nextInt(99)}'});
          case 7:
            return UpdateOp(n.id, {K.fill: '#FFAA00'});
          default:
            return UpdateOp(n.id, {K.x: coord(), K.y: coord()});
        }
      }

      void check(int step) {
        final oracle = sceneOf(doc, router: router());
        try {
          for (final n in doc.allNodes) {
            expect(
              scene.boundsOf(n.id),
              oracle.boundsOf(n.id),
              reason: 'step $step bounds of ${n.id.value}',
            );
            expect(
              scene.frameOf(n.id),
              oracle.frameOf(n.id),
              reason: 'step $step frame of ${n.id.value}',
            );
          }
          for (final page in doc.pages) {
            final candidates = [
              for (final n in doc.descendantsOf(page.id))
                if ((n is ShapeNode ||
                        n is ConnectorNode ||
                        n is InkNode ||
                        n is ImageNode ||
                        (n is UnknownNode && oracle.boxOf(n.id) != null)) &&
                    !doc.isHidden(n.id))
                  n.id,
            ];
            for (var k = 0; k < 3; k++) {
              final probe = Rect2.fromLTWH(
                coord(),
                coord(),
                rnd.nextDouble() * 1500,
                rnd.nextDouble() * 1500,
              );
              for (final full in [false, true]) {
                final expected = [
                  for (final id in candidates)
                    if (full
                        ? probe.containsRect(oracle.boundsOf(id))
                        : probe.overlaps(oracle.boundsOf(id)))
                      id,
                ]..sort(doc.compareZ);
                expect(
                  scene.nodesInRect(page.id, probe, fullyContained: full),
                  expected,
                  reason: 'step $step page ${page.id.value} $probe full $full',
                );
                found += expected.length;
              }
              final point = Vec2(coord() / 3, coord() / 3);
              final hit = oracle.hitTestAll(page.id, point);
              expect(
                scene.hitTestAll(page.id, point),
                hit,
                reason: 'step $step hit at $point',
              );
              hits += hit.length;
            }
          }
        } finally {
          oracle.dispose();
        }
      }

      for (var step = 0; step < 2000; step++) {
        final ops = <Op>[];
        final count = 1 + rnd.nextInt(3);
        final crowded = doc.nodeCount > 260;
        for (var i = 0; i < count; i++) {
          final r = rnd.nextInt(10);
          if (!crowded && r < 4) {
            ops.add(createOp());
          } else {
            final op = updateOp();
            if (op != null) ops.add(op);
          }
        }
        if (rnd.nextInt(25) == 0) {
          final parent = fresh();
          pendingParents.add(parent);
          doc.apply(
            Transaction([
              shapeOp(fresh().value, parent: parent, x: coord(), y: coord()),
            ], origin: TxOrigin.remote),
          );
        } else if (pendingParents.isNotEmpty && rnd.nextInt(10) == 0) {
          final parent = pendingParents.removeLast();
          attachedLate++;
          doc.apply(
            Transaction([
              CreateOp(
                parent,
                NodeKind.group,
                Props(
                  GroupNode.createProps(
                    parent: contentParent(),
                    order: order(),
                  ),
                ),
              ),
            ], origin: TxOrigin.remote),
          );
        }
        if (ops.isNotEmpty) {
          try {
            doc.apply(Transaction(ops, interim: rnd.nextBool()));
            applied++;
          } on DocumentError {
            rejected++;
          }
        }
        check(step);
      }
      scene.dispose();
      expect(applied, greaterThan(1500), reason: 'rejected $rejected');
      expect(doc.nodeCount, greaterThan(150));
      expect(found, greaterThan(5000));
      expect(hits, greaterThan(200));
      expect(attachedLate, greaterThan(10));
    }, timeout: const Timeout(Duration(minutes: 5)));
  }
}
