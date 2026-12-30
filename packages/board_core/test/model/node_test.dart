import 'dart:convert';

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

Node viaText(Node n) =>
    Node.fromJson(jsonDecode(jsonEncode(n.toJson())) as Map<String, Object?>);

Node make(String kind, [Map<String, Object?> props = const {}]) =>
    Node.decode(const NodeId('n1'), kind, Props(props));

void main() {
  group('defaults for every key', () {
    void expectCommon(Node n) {
      expect(n.name, isNull);
      expect(n.locked, isFalse);
      expect(n.hidden, isFalse);
      expect(n.link, isNull);
      expect(n.data, isEmpty);
      expect(n.parent, isNull);
      expect(n.order, '');
    }

    void expectBox(BoxedNode n) {
      expect([n.x, n.y, n.w, n.h, n.rotation], [0, 0, 100, 100, 0]);
      expect([n.flipH, n.flipV], [false, false]);
      expect(n.opacity, 1);
      expect(n.box, const Rect2.fromLTWH(0, 0, 100, 100));
      expect(n.toPage, Affine2.identity);
    }

    test('doc', () {
      final n = make(NodeKind.doc) as DocNode;
      expectCommon(n);
      expect(n.title, isNull);
      expect(n.profile, BoardProfile.board);
    });

    test('page, layer, group', () {
      final p = make(NodeKind.page) as PageNode;
      expectCommon(p);
      expect(p.background, isNull);
      expect(p.grid, GridKind.dots);
      expect(p.gridSize, 20);
      expect(p.snap, isFalse);
      expectCommon(make(NodeKind.layer) as LayerNode);
      expectCommon(make(NodeKind.group) as GroupNode);
    });

    test('shape', () {
      final s = make(NodeKind.shape) as ShapeNode;
      expectCommon(s);
      expectBox(s);
      expect(s.shape, 'basic.rect');
      expect(s.params, isEmpty);
      expect(s.fill, const NoFill());
      expect(s.stroke.color, const ColorValue(0xFF1F2328));
      expect(s.stroke.width, 1.5);
      expect(s.stroke.dash, Dash.solid);
      expect(s.shadow, isFalse);
      expect(s.text, RichText.empty);
      expect(s.textStyle.font, 'Inter');
      expect(s.textStyle.fontSize, 14);
      expect(s.textStyle.color, const ColorValue(0xFF1F2328));
      expect([
        s.textStyle.bold,
        s.textStyle.italic,
        s.textStyle.underline,
        s.textStyle.strike,
      ], everyElement(isFalse));
      expect(s.textAlign, HAlign.center);
      expect(s.textVAlign, VAlign.middle);
      expect(s.textPadding, 8);
      expect(s.textFit, TextFit.none);
    });

    test('connector', () {
      final c = make(NodeKind.connector) as ConnectorNode;
      expectCommon(c);
      expect(c.from, const FreeEndpoint(Vec2(0, 0)));
      expect(c.to, const FreeEndpoint(Vec2(100, 0)));
      expect(c.route, RouteKind.straight);
      expect(c.points, isEmpty);
      expect(c.startMarker, Marker.none);
      expect(c.endMarker, Marker.arrow);
      expect(c.stroke, StrokeSpec.defaults);
      expect(
        c.text.isEmpty && c.textStart.isEmpty && c.textEnd.isEmpty,
        isTrue,
      );
      expect(c.textStyle.font, 'Inter');
      expect(c.textStyle.fontSize, 12);
      expect(c.textStyle.color, ColorValue.ink);
      expect(c.textStyle.bold || c.textStyle.italic, isFalse);
      expect(c.opacity, 1);
      expect(c.corner, 0);
      expect(c.boundNodes, isEmpty);
    });

    test('connector corner and bound nodes', () {
      ConnectorNode c(Object? corner) =>
          make(NodeKind.connector, {K.corner: corner}) as ConnectorNode;
      expect(c(8).corner, 8);
      expect(c(2.5).corner, 2.5);
      for (final bad in <Object?>[-3, 'x', null, true]) {
        expect(c(bad).corner, 0, reason: '$bad');
      }
      expect(ConnectorNode.createProps().containsKey(K.corner), isFalse);
      expect(
        ConnectorNode.createProps(corner: -1).containsKey(K.corner),
        isFalse,
      );
      expect(ConnectorNode.createProps(corner: 6)[K.corner], 6);
      expect(
        ConnectorNode.createProps(corner: double.nan).containsKey(K.corner),
        isFalse,
      );
      final bound =
          make(NodeKind.connector, {
                K.from: const BoundEndpoint(NodeId('a')).toJson(),
                K.to: const BoundEndpoint(NodeId('b')).toJson(),
              })
              as ConnectorNode;
      expect(bound.boundNodes, {const NodeId('a'), const NodeId('b')});
      expect(() => bound.boundNodes.clear(), throwsUnsupportedError);
    });

    test('ink', () {
      final i = make(NodeKind.ink, {K.w: 40, K.h: 30}) as InkNode;
      expectCommon(i);
      expect(i.brush, InkBrush.pen);
      expect(i.color, ColorValue.ink);
      expect(i.size, 3);
      expect(i.bw, 40);
      expect(i.bh, 30);
      expect(i.samples, isEmpty);
      expectBox(make(NodeKind.ink) as InkNode);
    });

    test('image and scene', () {
      final i = make(NodeKind.image) as ImageNode;
      expectCommon(i);
      expectBox(i);
      expect(i.asset, isNull);
      expect(i.crop, const Rect2.fromLTRB(0, 0, 1, 1));
      expect(i.alt, isNull);
      expect(i.corner, 0);
      final s = make(NodeKind.scene) as SceneNode;
      expectCommon(s);
      expectBox(s);
    });

    test('malformed values read as defaults; raw values stay', () {
      final s =
          make(NodeKind.shape, {
                K.x: 'left',
                K.w: [1],
                K.locked: 'yes',
                K.fill: {'gradient': 'linear'},
                K.tPad: -4,
                K.link: 'javascript:alert(1)',
                K.data: {'a': 'b', 'n': 3},
                K.params: {'r': 4, 'bad': 'x'},
              })
              as ShapeNode;
      expect(s.x, 0);
      expect(s.w, 100);
      expect(s.locked, isFalse);
      expect(s.fill, const NoFill());
      expect(s.textPadding, 8);
      expect(s.link, isNull);
      expect(s.data, {'a': 'b'});
      expect(s.params, {'r': 4.0});
      expect(s.props[K.fill], {'gradient': 'linear'});
      expect(s.props[K.link], 'javascript:alert(1)');
    });
  });

  group('typed getters', () {
    test('common and boxed values decode', () {
      final s =
          make(NodeKind.shape, {
                K.parent: 'L1',
                K.order: 'V',
                K.name: 'Box',
                K.locked: true,
                K.hidden: true,
                K.link: 'https://example.com',
                K.x: 10,
                K.y: 20,
                K.w: 30,
                K.h: 40,
                K.rot: 90,
                K.opacity: 3,
              })
              as ShapeNode;
      expect(s.parent, const NodeId('L1'));
      expect(s.order, 'V');
      expect(s.name, 'Box');
      expect(s.locked && s.hidden, isTrue);
      expect(s.link, 'https://example.com');
      expect(s.box, const Rect2.fromLTWH(10, 20, 30, 40));
      expect(s.opacity, 1);
      expect(s.toPage.apply(Vec2.zero), const Vec2(45, 25));
    });

    test('ink samples encode and decode', () {
      const samples = [
        InkSample(0, 0, pressure: 0.5, altitude: 60, azimuth: 10, timeMs: 0),
        InkSample(
          1.5,
          2.25,
          pressure: 0.75,
          altitude: 61,
          azimuth: 12,
          timeMs: 8,
        ),
        InkSample(-3, 4.1, pressure: 1, altitude: 62, azimuth: 14, timeMs: 20),
      ];
      final patch = InkNode.encodeSamples(samples);
      expect(patch[K.pts], [0, 0, 15, 23, -45, 18]);
      expect(patch[K.prs], [500, 750, 1000]);
      expect(patch[K.tlt], [60, 10, 61, 12, 62, 14]);
      expect(patch[K.tms], [0, 8, 12]);
      final ink = make(NodeKind.ink, patch) as InkNode;
      expect(ink.samples[0], samples[0]);
      expect(ink.samples[1].x, 1.5);
      expect(ink.samples[1].y, 2.3);
      expect(
        ink.samples[2],
        const InkSample(-3, 4.1, altitude: 62, azimuth: 14, timeMs: 20),
      );

      final plain = InkNode.encodeSamples(const [
        InkSample(1, 1),
        InkSample(2, 2),
      ]);
      expect(plain[K.prs], isNull);
      expect(plain[K.tlt], isNull);
      expect(plain[K.tms], isNull);
      expect((make(NodeKind.ink, plain) as InkNode).samples, const [
        InkSample(1, 1),
        InkSample(2, 2),
      ]);
      final bad =
          make(NodeKind.ink, {
                K.pts: [1, 'x', 3],
                K.prs: 'no',
              })
              as InkNode;
      expect(bad.samples, const [InkSample(0.1, 0)]);
      final skipped = InkNode.encodeSamples(const [
        InkSample(1, 1),
        InkSample(double.nan, 2),
        InkSample(3, double.infinity),
        InkSample(4, 4, pressure: double.nan),
        InkSample(5, 5, altitude: double.infinity, azimuth: 1),
        InkSample(1e300, 1),
        InkSample(2, 2),
      ]);
      expect(skipped[K.pts], [10, 10, 10, 10]);
    });
  });

  group('createProps helpers', () {
    test('omit defaults', () {
      expect(ShapeNode.createProps(), isEmpty);
      expect(ConnectorNode.createProps(), isEmpty);
      expect(LayerNode.createProps(), isEmpty);
      expect(GroupNode.createProps(), isEmpty);
      expect(SceneNode.createProps(), isEmpty);
      expect(ImageNode.createProps(), isEmpty);
      expect(DocNode.createProps(), isEmpty);
      expect(PageNode.createProps(), {K.parent: 'root'});
      expect(InkNode.createProps(), {K.bw: 100, K.bh: 100});
    });

    test('write what differs, with typed arguments', () {
      final p = ShapeNode.createProps(
        parent: const NodeId('L'),
        order: 'V',
        x: 1.5,
        shape: 'note.sticky',
        fill: const SolidFill(ColorValue(0xFFFFEE00)),
        stroke: StrokeSpec.none,
        text: RichText.plain('Hi'),
        textFit: TextFit.shrink,
      );
      expect(p, {
        K.parent: 'L',
        K.order: 'V',
        K.x: 1.5,
        K.shape: 'note.sticky',
        K.fill: '#FFEE00',
        K.stroke: 'none',
        K.text: 'Hi',
        K.tFit: 'shrink',
      });
    });
  });

  group('JSON round trip', () {
    final nodes = <Node>[
      DocNode(
        NodeId.root,
        Props(DocNode.createProps(title: 'T', profile: BoardProfile.diagram)),
      ),
      PageNode(
        const NodeId('p'),
        Props(
          PageNode.createProps(
            order: 'V',
            name: 'Page',
            background: const ColorValue(0xFFFAFAFA),
            grid: GridKind.lines,
            gridSize: 10,
            snap: true,
          ),
        ),
      ),
      LayerNode(
        const NodeId('l'),
        Props(LayerNode.createProps(parent: const NodeId('p'), order: 'V')),
      ),
      GroupNode(
        const NodeId('g'),
        Props(
          GroupNode.createProps(
            parent: const NodeId('l'),
            order: 'a',
            locked: true,
            data: {'k': 'v'},
          ),
        ),
      ),
      ShapeNode(
        const NodeId('s'),
        Props(
          ShapeNode.createProps(
            parent: const NodeId('g'),
            order: 'V',
            x: 1,
            y: 2,
            w: 3,
            h: 4,
            rotation: 37,
            flipH: true,
            opacity: 0.5,
            params: {'radius': 6},
            textStyle: const TextStyleSpec(bold: true, fontSize: 20),
            text: RichText(const [TextRun('a'), TextRun('b', italic: true)]),
            link: 'http://example.com',
          ),
        ),
      ),
      ConnectorNode(
        const NodeId('c'),
        Props(
          ConnectorNode.createProps(
            parent: const NodeId('l'),
            order: 'W',
            from: const BoundEndpoint(NodeId('s'), anchor: FixedAnchor(1, 0.5)),
            to: const FreeEndpoint(Vec2(300, 40)),
            route: RouteKind.elbow,
            points: const [Vec2(150, 0), Vec2(150, 40)],
            startMarker: Marker.diamondOpen,
            endMarker: Marker.crowMany,
            textStart: RichText.plain('1'),
          ),
        ),
      ),
      InkNode(
        const NodeId('i'),
        Props(
          InkNode.createProps(
            parent: const NodeId('l'),
            order: 'X',
            brush: InkBrush.highlighter,
            samples: const [InkSample(0, 0), InkSample(5, 5, pressure: 0.2)],
          ),
        ),
      ),
      ImageNode(
        const NodeId('im'),
        Props(
          ImageNode.createProps(
            parent: const NodeId('l'),
            order: 'Y',
            asset: 'sha256-abc',
            crop: const Rect2.fromLTRB(0.1, 0, 1, 0.9),
            alt: 'A cat',
            corner: 4,
          ),
        ),
      ),
      SceneNode(
        const NodeId('sc'),
        Props(
          SceneNode.createProps(
            parent: const NodeId('p'),
            order: 'a',
            w: 1920,
            h: 1080,
          ),
        ),
      ),
      UnknownNode(
        const NodeId('u'),
        'frame',
        Props({
          K.parent: 'l',
          K.order: 'Z',
          'future': {
            'nested': [1, 2],
          },
        }),
      ),
    ];

    test('Node.fromJson(n.toJson()) == n for every kind', () {
      for (final n in nodes) {
        final back = Node.fromJson(n.toJson());
        expect(back, n);
        expect(back.runtimeType, n.runtimeType);
        expect(viaText(n), n);
        expect(viaText(n).hashCode, n.hashCode);
      }
    });

    test('id and kind come first', () {
      final json = nodes[4].toJson();
      expect(json.keys.take(2), [K.id, K.kind]);
    });

    test('unknown kinds and unknown keys survive unchanged', () {
      final u = Node.fromJson({
        'id': 'u1',
        'kind': 'mindmap.branch',
        'parent': 'l',
        'order': 'V',
        'weird': [
          1,
          {'a': null},
        ],
      });
      expect(u, isA<UnknownNode>());
      expect(u.kind, 'mindmap.branch');
      expect(u.toJson(), {
        'id': 'u1',
        'kind': 'mindmap.branch',
        'parent': 'l',
        'order': 'V',
        'weird': [
          1,
          {'a': null},
        ],
      });
      final s = Node.fromJson({
        'id': 's1',
        'kind': 'shape',
        'x': 5,
        'gradientV2': {
          'stops': [0, 1],
        },
      });
      expect(s.toJson()['gradientV2'], {
        'stops': [0, 1],
      });
      expect(s.patched({K.x: 6}).toJson()['gradientV2'], {
        'stops': [0, 1],
      });
    });

    test('fromJson rejects objects that cannot be nodes', () {
      expect(() => Node.fromJson({'kind': 'shape'}), throwsFormatException);
      expect(
        () => Node.fromJson({'id': 'a b', 'kind': 'shape'}),
        throwsFormatException,
      );
      expect(() => Node.fromJson({'id': 'a'}), throwsFormatException);
      expect(Node.tryFromJson({'id': 'a'}), isNull);
    });
  });

  group('immutability and equality', () {
    test('patched returns a new node; null clears', () {
      final s = make(NodeKind.shape, {K.x: 1, K.name: 'a'}) as ShapeNode;
      final t = s.patched({K.x: 2, K.name: null}) as ShapeNode;
      expect(s.x, 1);
      expect(t.x, 2);
      expect(t.name, isNull);
      expect(t.props.has(K.name), isFalse);
      expect(make(NodeKind.shape, {K.x: 1}), make(NodeKind.shape, {K.x: 1.0}));
      expect(
        make(NodeKind.shape, {K.x: 1}) == make(NodeKind.shape, {K.x: 2}),
        isFalse,
      );
    });

    test('canParent', () {
      expect(Node.canParent('doc', 'page'), isTrue);
      expect(Node.canParent('page', 'layer'), isTrue);
      expect(Node.canParent('page', 'scene'), isTrue);
      for (final k in ['group', 'shape', 'connector', 'ink', 'image']) {
        expect(Node.canParent('layer', k), isTrue);
        expect(Node.canParent('group', k), isTrue);
        expect(Node.canParent('shape', k), isTrue);
        expect(Node.canParent('page', k), isFalse);
        expect(Node.canParent('connector', k), isFalse);
      }
      expect(Node.canParent('layer', 'page'), isFalse);
      expect(Node.canParent('doc', 'layer'), isFalse);
      expect(Node.canParent('ink', 'brandNewKind'), isTrue);
      expect(Node.canParent('page', 'doc'), isFalse);
    });
  });

  group('Props', () {
    test('drops nulls, freezes, merges', () {
      final p = Props({
        'a': 1,
        'b': null,
        'c': [1],
      });
      expect(p.keys, ['a', 'c']);
      expect(p.has('b'), isFalse);
      expect(() => p.toJson()['z'] = 1, throwsUnsupportedError);
      final q = p.merged({'a': null, 'd': 'x'});
      expect(q.keys, ['c', 'd']);
      expect(identical(q['c'], p['c']), isTrue);
      expect(p.number('a'), 1);
      expect(p.real('a'), 1.0);
      expect(p.string('a'), isNull);
      expect(q.string('d'), 'x');
      expect(p.list('c'), [1]);
      expect(p.map('c'), isNull);
      expect(Props({'f': true}).flag('f'), isTrue);
      expect(Props.empty.length, 0);
      expect(Props({'a': 1}).sameAs(Props({'a': 1.0})), isTrue);
    });
  });
}
