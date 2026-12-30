import 'dart:math';

import 'package:test/test.dart';

import 'gen.dart';
import 'support.dart';

void touchAll(Node n) {
  final common = [
    n.parent,
    n.order,
    n.name,
    n.locked,
    n.hidden,
    n.link,
    n.data,
    n.hashCode,
    n.toString(),
  ];
  expect(common, hasLength(9));
  if (n is BoxedNode) {
    final BoxedNode b = n;
    [b.x, b.y, b.w, b.h, b.rotation, b.flipH, b.flipV, b.opacity, b.box];
    b.toPage.apply(const Vec2(1, 1));
  }
  switch (n) {
    case DocNode():
      [n.title, n.profile];
    case PageNode():
      [n.background, n.grid, n.gridSize, n.snap];
    case ShapeNode():
      [
        n.shape,
        n.params,
        n.fill,
        n.stroke,
        n.shadow,
        n.text.plainText,
        n.textStyle,
        n.textAlign,
        n.textVAlign,
        n.textPadding,
        n.textFit,
      ];
    case ConnectorNode():
      [
        n.from,
        n.to,
        n.route,
        n.points,
        n.startMarker,
        n.endMarker,
        n.stroke,
        n.text,
        n.textStart,
        n.textEnd,
        n.textStyle,
        n.opacity,
        n.boundNodes,
      ];
    case InkNode():
      [n.brush, n.color, n.size, n.bw, n.bh, n.samples.length];
    case ImageNode():
      [n.asset, n.crop, n.alt, n.corner];
    default:
  }
}

void main() {
  group('garbage tolerance and round trips (seeded)', () {
    test('every typed getter of every kind survives garbage; toJson/fromJson '
        'is the identity', () {
      final random = Random(7);
      final gen = OpGen(random);
      const keys = [
        K.parent,
        K.order,
        K.name,
        K.locked,
        K.hidden,
        K.link,
        K.data,
        K.x,
        K.y,
        K.w,
        K.h,
        K.rot,
        K.flipH,
        K.flipV,
        K.opacity,
        K.title,
        K.profile,
        K.bg,
        K.grid,
        K.gridSize,
        K.snap,
        K.shape,
        K.params,
        K.fill,
        K.stroke,
        K.strokeW,
        K.dash,
        K.shadow,
        K.text,
        K.font,
        K.fontSize,
        K.tColor,
        K.bold,
        K.italic,
        K.underline,
        K.strike,
        K.tAlign,
        K.tVAlign,
        K.tPad,
        K.tFit,
        K.from,
        K.to,
        K.route,
        K.points,
        K.startMarker,
        K.endMarker,
        K.textStart,
        K.textEnd,
        K.brush,
        K.color,
        K.size,
        K.bw,
        K.bh,
        K.pts,
        K.prs,
        K.tlt,
        K.tms,
        K.asset,
        K.crop,
        K.alt,
        K.corner,
        'future',
      ];
      const kinds = [
        NodeKind.doc,
        NodeKind.page,
        NodeKind.layer,
        NodeKind.group,
        NodeKind.shape,
        NodeKind.connector,
        NodeKind.ink,
        NodeKind.image,
        NodeKind.scene,
        'hologram',
      ];
      for (var i = 0; i < 3000; i++) {
        final props = <String, Object?>{
          for (var k = 0; k < 1 + random.nextInt(12); k++)
            gen.pick(keys): switch (random.nextInt(6)) {
              0 => [
                for (var j = 0; j < random.nextInt(9); j++)
                  gen.pick<Object?>([1e308, -1e308, 7, -3, double.nan, 'x']),
              ],
              1 => {
                'node': gen.pick(['a', 'bad id', 42]),
                'x': gen.json(1),
              },
              _ => gen.json(0),
            },
        };
        final node = Node.decode(
          const NodeId('g1'),
          gen.pick(kinds),
          Props(props),
        );
        expect(() => touchAll(node), returnsNormally, reason: '$props');
        final back = Node.fromJson(node.toJson());
        expect(back, node);
        expect(back.runtimeType, node.runtimeType);
      }
    });

    test('Op JSON round trip with garbage values', () {
      final random = Random(8);
      final gen = OpGen(random);
      final d = blankDoc();
      for (var i = 0; i < 500; i++) {
        final op = gen.garbage(d);
        final back = Op.fromJson(op.toJson());
        expect(back, op);
        expect(back.hashCode, op.hashCode);
      }
    });

    test('jsonHash is consistent with jsonEquals', () {
      final random = Random(9);
      final gen = OpGen(random);
      final values = [
        for (var i = 0; i < 400; i++) gen.json(0),
        0,
        -0.0,
        0.0,
        1,
        1.0,
        double.nan,
        [1, 2],
        [1.0, 2.0],
        {'a': 1, 'b': 2},
        {'b': 2.0, 'a': 1.0},
      ];
      for (final a in values) {
        for (final b in values) {
          if (jsonEquals(a, b)) {
            expect(jsonHash(a), jsonHash(b), reason: '$a vs $b');
          }
        }
      }
    });
  });

  group('immutability', () {
    test('Props copies its input and exposes frozen values', () {
      final list = <Object?>[1, 2];
      final inner = <String, Object?>{'k': 'v'};
      final input = <String, Object?>{'l': list, 'm': inner, K.x: 1};
      final p = Props(input);
      list.add(3);
      inner['k'] = 'changed';
      input[K.x] = 99;
      expect(p['l'], [1, 2]);
      expect(p.map('m'), {'k': 'v'});
      expect(p.real(K.x), 1);
      expect(() => p.toJson()['new'] = 1, throwsUnsupportedError);
      expect(() => p.list('l')!.add(1), throwsUnsupportedError);
      expect(() => p.map('m')!['k'] = 1, throwsUnsupportedError);
    });

    test('ops copy their patch; nodes and change sets expose unmodifiable '
        'collections', () {
      final patch = <String, Object?>{
        K.data: {'a': 'b'},
        K.x: 1,
      };
      final op = UpdateOp(const NodeId('s'), patch);
      patch[K.x] = 2;
      (patch[K.data]! as Map<String, Object?>)['a'] = 'z';
      expect(op.patch[K.x], 1);
      expect(op.patch[K.data], {'a': 'b'});
      expect(() => op.patch[K.y] = 1, throwsUnsupportedError);

      final d = blankDoc();
      final cs = applyLocal(d, [
        mk(
          's',
          NodeKind.shape,
          rLayer,
          extra: {
            K.data: {'a': 'b'},
            K.params: {'r': 4},
          },
        ),
        mk(
          'k',
          NodeKind.connector,
          rLayer,
          order: 'W',
          extra: {
            K.points: [
              [1, 2],
            ],
          },
        ),
      ]);
      final s = d.nodeAs<ShapeNode>(const NodeId('s'))!;
      expect(() => s.data['x'] = 'y', throwsUnsupportedError);
      expect(() => s.params['x'] = 1, throwsUnsupportedError);
      final k = d.nodeAs<ConnectorNode>(const NodeId('k'))!;
      expect(() => k.points.clear(), throwsUnsupportedError);
      expect(cs.inverse.clear, throwsUnsupportedError);
      expect(cs.created.clear, throwsUnsupportedError);
      expect(() => d.childrenOf(rLayer).clear(), throwsUnsupportedError);
      expect(() => d.pages.clear(), throwsUnsupportedError);
      final list = d.toNodeList()..clear();
      expect(list, isEmpty);
      expect(d.nodeCount, 5);
    });

    test('a caller cannot change document props behind apply: a '
        'caller-owned map in a patch is copied, and the frozen marker is '
        'internal (not exported by the barrel)', () {
      final d = blankDoc();
      applyLocal(d, [mk('s', NodeKind.shape, rLayer)]);
      final mine = <String, Object?>{'owner': 'me'};
      final ops = <Op>[
        UpdateOp(const NodeId('s'), {K.data: mine}),
      ];
      List<Op>? seenOps;
      d.changes.listen((c) => seenOps = c.transaction.ops);
      d.apply(Transaction(ops));
      final rev = d.revision;
      mine['owner'] = 'someone else';
      ops.clear();
      expect(d.revision, rev);
      expect(d.node(const NodeId('s'))!.props.map(K.data), {'owner': 'me'});
      expect(seenOps, hasLength(1));
      expect(() => seenOps!.clear(), throwsUnsupportedError);
    });
  });
}
