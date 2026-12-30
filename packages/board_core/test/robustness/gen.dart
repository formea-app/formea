import 'dart:math';

import 'support.dart';

final class OpGen {
  OpGen(this.random, {this.prefix = 'g'});

  final Random random;

  final String prefix;

  final Set<NodeId> exclude = {};

  int _counter = 0;

  NodeId fresh() => NodeId('$prefix${++_counter}');

  T pick<T>(List<T> items) => items[random.nextInt(items.length)];

  bool chance(int percent) => random.nextInt(100) < percent;

  List<Node> _nodes(Document d, bool Function(Node n) test) => [
    for (final n in d.allNodes)
      if (!exclude.contains(n.id) && test(n)) n,
  ];

  static const _drawableKinds = {
    NodeKind.group,
    NodeKind.shape,
    NodeKind.connector,
    NodeKind.ink,
    NodeKind.image,
    'widget',
  };

  List<Node> containers(Document d) => _nodes(
    d,
    (n) =>
        d.isAttached(n.id) &&
        (n.kind == NodeKind.layer ||
            n.kind == NodeKind.group ||
            n.kind == NodeKind.shape ||
            n.kind == 'widget'),
  );

  List<Node> drawables(Document d) =>
      _nodes(d, (n) => _drawableKinds.contains(n.kind));

  String order(Document d, NodeId parent) {
    final kids = d.childrenOf(parent);
    if (kids.isEmpty || chance(40)) return d.orderAtEnd(parent);
    final i = random.nextInt(kids.length + 1);
    final a = i == 0 ? null : kids[i - 1].order;
    final b = i == kids.length ? null : kids[i].order;
    if (a != null && !FractionalIndex.isValid(a)) return d.orderAtEnd(parent);
    if (b != null && !FractionalIndex.isValid(b)) return d.orderAtEnd(parent);
    if (a != null && b != null && a.compareTo(b) >= 0) {
      return d.orderAtEnd(parent);
    }
    return FractionalIndex.between(a, b);
  }

  Object? json(int depth) {
    switch (random.nextInt(depth > 2 ? 7 : 9)) {
      case 0:
        return null;
      case 1:
        return random.nextBool();
      case 2:
        return pick<num>([
          0,
          -0.0,
          1,
          1.0,
          -7.25,
          1e308,
          -1e308,
          double.nan,
          double.infinity,
          9007199254740993,
        ]);
      case 3:
        return pick(['', 'x', '#FF0000', 'none', 'ünï💥', 'root', ' ']);
      case 4:
        return random.nextInt(1000);
      case 5:
        return pick(['V', 'auto', 'https://a.b/', 'javascript:x']);
      case 6:
        return random.nextDouble() * 1000 - 500;
      case 7:
        return [for (var i = 0; i < random.nextInt(4); i++) json(depth + 1)];
      default:
        return {
          for (var i = 0; i < random.nextInt(4); i++)
            pick(['a', 'b', 't', 'node', 'x', 'y', 'anchor']): json(depth + 1),
        };
    }
  }

  Map<String, Object?> propsPatch({required bool garbage}) {
    final patch = <String, Object?>{};
    final n = 1 + random.nextInt(3);
    for (var i = 0; i < n; i++) {
      switch (random.nextInt(9)) {
        case 0:
          patch[K.x] = random.nextInt(500);
        case 1:
          patch[K.y] = random.nextDouble() * 100;
        case 2:
          patch[K.name] = chance(30) ? null : 'n${random.nextInt(9)}';
        case 3:
          patch[K.text] = chance(50)
              ? 'hello'
              : [
                  {'t': 'a', 'b': true},
                  {'t': 'b'},
                ];
        case 4:
          patch[K.data] = {'k': 'v${random.nextInt(3)}'};
        case 5:
          patch[K.locked] = chance(50) ? true : null;
        case 6:
          patch['zzUnknown'] = garbage ? json(0) : random.nextInt(5);
        case 7:
          patch[K.w] = garbage ? json(0) : 10 + random.nextInt(90);
        default:
          patch[K.fill] = garbage ? json(0) : '#00FF00';
      }
    }
    return patch;
  }

  Op? create(Document d, {required bool garbage}) {
    final cs = containers(d);
    if (cs.isEmpty) return null;
    final parent = pick(cs).id;
    final kind = pick(_drawableKinds.toList());
    final props = <String, Object?>{
      K.parent: parent.value,
      K.order: order(d, parent),
      ...propsPatch(garbage: garbage),
    };
    if (kind == NodeKind.connector) {
      final ds = drawables(d);
      props[K.from] = BoundEndpoint(
        ds.isEmpty || chance(20) ? const NodeId('ghost') : pick(ds).id,
      ).toJson();
      if (chance(50) && ds.isNotEmpty) {
        props[K.to] = BoundEndpoint(pick(ds).id).toJson();
      }
    }
    props.removeWhere((_, v) => v == null);
    return CreateOp(fresh(), kind, Props(props));
  }

  List<Op> next(Document d, {bool garbage = false}) {
    final roll = random.nextInt(100);
    final ds = drawables(d);
    final pages = _nodes(d, (n) => n is PageNode && d.isAttached(n.id));
    if (containers(d).isEmpty || (roll >= 30 && roll < 34)) {
      if (pages.isNotEmpty && chance(60)) {
        final p = pick(pages).id;
        return [
          CreateOp(
            fresh(),
            NodeKind.layer,
            Props({K.parent: p.value, K.order: d.orderAtEnd(p)}),
          ),
        ];
      }
      final p = fresh();
      final l = fresh();
      return [
        CreateOp(
          p,
          NodeKind.page,
          Props({K.parent: 'root', K.order: d.orderAtEnd(NodeId.root)}),
        ),
        CreateOp(l, NodeKind.layer, Props({K.parent: p.value, K.order: 'V'})),
      ];
    }
    if (roll < 30 || ds.isEmpty) {
      final c = create(d, garbage: garbage);
      return c == null ? const [] : [c];
    }
    if (roll < 55) {
      return [UpdateOp(pick(ds).id, propsPatch(garbage: garbage))];
    }
    if (roll < 70) {
      final target = pick(ds).id;
      final cs = containers(d);
      if (cs.isEmpty) return const [];
      final parent = pick(cs).id;
      return [
        UpdateOp(target, {
          K.parent: parent.value,
          if (chance(70)) K.order: order(d, parent),
          if (chance(30)) K.x: random.nextInt(50),
        }),
      ];
    }
    if (roll < 76) {
      final target = pick(ds);
      final p = target.parent;
      if (p == null) return const [];
      return [
        UpdateOp(target.id, {K.order: order(d, p)}),
      ];
    }
    if (roll < 84) {
      final conns = _nodes(d, (n) => n is ConnectorNode);
      if (conns.isEmpty) return const [];
      return [
        UpdateOp(pick(conns).id, {
          pick([K.from, K.to]): chance(25)
              ? null
              : chance(30)
              ? const FreeEndpoint(Vec2(3, 4)).toJson()
              : BoundEndpoint(pick(ds).id).toJson(),
        }),
      ];
    }
    final candidates = [
      ...ds,
      if (chance(25))
        ..._nodes(
          d,
          (n) => n.kind == NodeKind.layer || n.kind == NodeKind.page,
        ),
    ];
    return [DeleteOp(pick(candidates).id)];
  }

  Op invalid(Document d) {
    final ds = drawables(d);
    switch (random.nextInt(9)) {
      case 0:
        return const DeleteOp(NodeId.root);
      case 1:
        return const DeleteOp(NodeId('missing'));
      case 2:
        return UpdateOp(const NodeId('missing'), {K.x: 1});
      case 3:
        return CreateOp(
          fresh(),
          NodeKind.shape,
          Props({K.parent: 'missing', K.order: 'V'}),
        );
      case 4:
        return CreateOp(
          fresh(),
          NodeKind.shape,
          Props({
            K.parent: rLayerOf(d).value,
            K.order: pick(['', 'V0', '!']),
          }),
        );
      case 5:
        if (ds.isNotEmpty) {
          final n = pick(ds);
          final below = d.descendantsOf(n.id, includeSelf: true).toList();
          return UpdateOp(n.id, {K.parent: pick(below).id.value});
        }
        return const DeleteOp(NodeId.root);
      case 6:
        if (ds.isNotEmpty) {
          return UpdateOp(pick(ds).id, {
            K.order: pick(['', 'a0', '~', 42]),
          });
        }
        return const DeleteOp(NodeId.root);
      case 7:
        return UpdateOp(NodeId.root, {K.parent: rLayerOf(d).value});
      default:
        if (ds.isNotEmpty) {
          return UpdateOp(pick(ds).id, {K.kind: 'page'});
        }
        return CreateOp(fresh(), NodeKind.doc, Props.empty);
    }
  }

  NodeId rLayerOf(Document d) {
    final ls = _nodes(d, (n) => n.kind == NodeKind.layer);
    return ls.isEmpty ? const NodeId('missing') : pick(ls).id;
  }

  Op garbage(Document d) {
    final all = d.allNodes.toList();
    NodeId anyId() => chance(70) && all.isNotEmpty
        ? pick(all).id
        : NodeId(
            pick([
              'missing',
              'g${random.nextInt(_counter + 2)}',
              'bad id',
              'root',
            ]),
          );
    Object? parentValue() => chance(70) && all.isNotEmpty
        ? pick(all).id.value
        : pick<Object?>([null, 42, '', 'missing', 'bad id!', 'root']);
    Object? orderValue() => chance(60)
        ? pick(['V', 'W', 'a', 'zz', 'V1'])
        : pick<Object?>([null, '', 'V0', '~', 7, 'ab0']);
    switch (random.nextInt(4)) {
      case 0:
        final props = <String, Object?>{
          K.parent: parentValue(),
          K.order: orderValue(),
          if (chance(20)) K.id: 'x',
          if (chance(20)) K.kind: 'shape',
          ...propsPatch(garbage: true),
        };
        props.removeWhere((_, v) => v == null);
        return CreateOp(
          chance(80) ? fresh() : anyId(),
          pick([
            NodeKind.shape,
            NodeKind.group,
            NodeKind.layer,
            NodeKind.page,
            NodeKind.connector,
            NodeKind.doc,
            'widget',
            '',
          ]),
          Props(props),
        );
      case 1:
        return UpdateOp(anyId(), {
          if (chance(40)) K.parent: parentValue(),
          if (chance(30)) K.order: orderValue(),
          if (chance(10)) K.kind: 'layer',
          ...propsPatch(garbage: true),
        });
      case 2:
        return DeleteOp(anyId());
      default:
        return next(d, garbage: true).firstOrNull ?? DeleteOp(anyId());
    }
  }
}
