library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_io/src/drawio/drawio_aws.dart';
import 'package:board_io/src/drawio/drawio_style.dart';
import 'package:board_io/src/drawio/export/drawio_aws_looks.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';
import 'package:xml/xml.dart';

import 'support.dart' show awsIds;

final ShapeRegistry _shapes = StandardShapes.registry();

final class _Doc {
  _Doc() {
    page = doc.pages.single.id;
    layer = doc.childrenOf(page).first.id;
  }

  final Document doc = Document.blank(ids: SequentialIdGenerator());
  late NodeId page, layer;
  var _n = 0;

  NodeId add(
    String kind,
    Map<String, Object?> props, {
    NodeId? id,
    NodeId? parent,
  }) {
    final node = id ?? NodeId('cell${_n++}');
    doc.apply(
      Transaction([
        CreateOp(
          node,
          kind,
          Props({
            ...props,
            K.parent: (parent ?? layer).value,
            K.order: 'a${_n.toString().padLeft(4, '0')}x',
          }),
        ),
      ]),
    );
    return node;
  }

  NodeId shape(
    String id,
    double x,
    double y, {
    double w = 120,
    double h = 60,
    String text = '',
    NodeId? parent,
    Map<String, Object?> more = const {},
  }) => add(NodeKind.shape, {
    ...ShapeNode.createProps(
      x: x,
      y: y,
      w: w,
      h: h,
      shape: id,
      text: RichText.plain(text),
    ),
    ...more,
  }, parent: parent);

  NodeId line(Endpoint from, Endpoint to, {String text = '', NodeId? parent}) =>
      add(
        NodeKind.connector,
        ConnectorNode.createProps(
          from: from,
          to: to,
          text: RichText.plain(text),
        ),
        parent: parent,
      );

  void turnPage(String name) {
    page = add(
      NodeKind.page,
      PageNode.createProps(name: name),
      parent: NodeId.root,
    );
    layer = add(NodeKind.layer, LayerNode.createProps(), parent: page);
  }

  SceneGeometry get scene => SceneGeometry(
    doc,
    _shapes,
    textMeasurer: const FakeTextMeasurer(),
    router: const StandardConnectorRouter(),
  );

  String export({Map<String, AssetBlob> assets = const {}}) =>
      DrawioExporter.export(scene, assets: assets);
}

ImportResult _import(String xml) =>
    DrawioImporter.import(xml, shapes: _shapes, ids: SequentialIdGenerator());

Endpoint _bound(NodeId id, [double? u, double? v]) => BoundEndpoint(
  id,
  anchor: u == null ? const AutoAnchor() : FixedAnchor(u, v!),
  fallback: Vec2.zero,
);

extension on Document {
  List<T> all<T extends Node>([int page = 0]) =>
      descendantsOf(pages[page].id).whereType<T>().toList();

  ShapeNode named(String text, [int page = 0]) =>
      all<ShapeNode>(page).singleWhere((n) => n.text.plainText == text);
}

void main() {
  test('every page comes back with its name, its zone and its lines tied', () {
    final d = _Doc();
    d.doc.apply(
      Transaction([
        UpdateOp(d.page, const {K.name: 'Production & "test"'}),
      ]),
    );
    final zone = d.shape('net.zone', 100, 100, w: 400, h: 300, text: 'Private');
    final inner = d.shape(
      'net.zone',
      140,
      160,
      w: 300,
      h: 200,
      text: 'Subnet',
      parent: zone,
    );
    final db = d.shape(
      'flow.database',
      200,
      200,
      text: 'Orders',
      parent: inner,
    );
    final api = d.shape('c4.container', 700, 200, text: 'API');
    d
      ..line(_bound(api), _bound(db, 1, 0.5), text: 'reads')
      ..line(_bound(db, 0.5, 0), _bound(zone), parent: zone)
      ..turnPage('Fallas <2>');
    final a = d.shape('flow.decision', 0, 0, text: '¿Ok?');
    final b = d.shape('flow.terminator', 300, 0, text: 'Fin');
    d.line(_bound(a, 1, 0.5), _bound(b, 0, 0.5));

    final r = _import(d.export());
    final doc = r.document;
    expect(r.warnings, isEmpty);
    expect(
      [for (final p in doc.pages) p.name],
      ['Production & "test"', 'Fallas <2>'],
    );

    final z = doc.named('Private'),
        s = doc.named('Subnet'),
        o = doc.named('Orders');
    expect(
      (z.shape, s.shape, o.shape),
      ('net.zone', 'net.zone', 'flow.database'),
    );
    expect((s.parent, o.parent), (z.id, s.id));
    expect((s.x, s.y, s.w, s.h), (140, 160, 300, 200));
    expect((o.x, o.y), (200, 200));

    final reads = doc.all<ConnectorNode>().singleWhere(
      (c) => c.text.plainText == 'reads',
    );
    expect((reads.from as BoundEndpoint).node, doc.named('API').id);
    expect((reads.from as BoundEndpoint).anchor, const AutoAnchor());
    expect((reads.to as BoundEndpoint).node, o.id);
    expect((reads.to as BoundEndpoint).anchor, const FixedAnchor(1, 0.5));
    final inside = doc.all<ConnectorNode>().singleWhere(
      (c) => c.id != reads.id,
    );
    expect(inside.parent, z.id);
    expect((inside.to as BoundEndpoint).node, z.id);

    final second = doc.all<ConnectorNode>(1).single;
    expect((second.from as BoundEndpoint).node, doc.named('¿Ok?', 1).id);
    expect((second.to as BoundEndpoint).node, doc.named('Fin', 1).id);
  });

  test('every shape of the library comes back as itself, where it was', () {
    final d = _Doc();
    final ids = [
      for (final l in _shapes.libraries) ...l.shapes.map((s) => s.id),
    ];
    for (final (i, id) in ids.indexed) {
      final def = _shapes.resolve(id);
      d.shape(
        id,
        (i % 20) * 700,
        (i ~/ 20) * 500,
        w: def.defaultWidth,
        h: def.defaultHeight,
        text: def.hasText ? 'Name $i' : '',
        more: {
          ...def.initialProps,
          K.fill: '#FFEEDD',
          K.stroke: '#112233',
          K.strokeW: 2,
          K.rot: i % 3 * 30,
          if (i.isEven) K.flipH: true,
        },
      );
    }
    final watch = Stopwatch()..start();
    final xml = d.export();
    final ms = watch.elapsedMilliseconds;
    final r = _import(xml);
    // ignore: avoid_print, the
    print('${ids.length} shapes: ${xml.length ~/ 1024} KB in $ms ms');
    expect(r.warnings, isEmpty);
    final before = d.doc.all<ShapeNode>(), after = r.document.all<ShapeNode>();
    expect([for (final n in after) n.shape], [for (final n in before) n.shape]);
    for (final (i, n) in before.indexed) {
      final m = after[i];
      expect(
        (m.x, m.y, m.w, m.h, m.rotation, m.flipH, m.fill, m.stroke),
        (n.x, n.y, n.w, n.h, n.rotation, n.flipH, n.fill, n.stroke),
        reason: n.shape,
      );
      expect(m.text.plainText, n.text.plainText, reason: n.shape);
      if (n.textFitMax == null) {
        expect(m.textStyle, n.textStyle, reason: n.shape);
      }
    }
  });

  test(
    'lines keep their way, their heads, their bends and their three texts',
    () {
      final d = _Doc();
      var y = 0.0;
      for (final marker in Marker.values) {
        for (final route in RouteKind.values) {
          d.add(NodeKind.connector, {
            ...ConnectorNode.createProps(
              from: FreeEndpoint(Vec2(0, y)),
              to: FreeEndpoint(Vec2(300, y + 40)),
              route: route,
              points: [Vec2(150, y + 90)],
              startMarker: marker,
              endMarker: marker,
              stroke: StrokeSpec(
                color: const ColorValue(0x80336699),
                width: 3,
                dash: Dash.values[marker.index % Dash.values.length],
              ),
              text: RichText.plain('m$y'),
              textStart: RichText.plain('1'),
              textEnd: RichText.plain('0..*'),
              corner: 6,
            ),
          });
          y += 100;
        }
      }
      final r = _import(d.export());
      expect(r.warnings, isEmpty);
      final before = d.doc.all<ConnectorNode>(),
          after = r.document.all<ConnectorNode>();
      expect(after, hasLength(before.length));
      for (final (i, n) in before.indexed) {
        final m = after[i];
        expect(
          (m.from, m.to, m.route, m.corner),
          (n.from, n.to, n.route, n.corner),
        );
        expect(m.points, n.points);
        expect(
          (m.text, m.textStart, m.textEnd),
          (n.text, n.textStart, n.textEnd),
        );
        expect(
          (m.stroke.width, m.stroke.dash),
          (n.stroke.width, n.stroke.dash),
        );
        expect(m.stroke.color!.alpha, closeTo(0x80, 1));
        expect((m.startMarker, m.endMarker), (n.startMarker, n.endMarker));
      }
    },
  );

  test('a line is written the way it goes, and found again on its own', () {
    final d = _Doc();
    final zone = d.shape('net.zone', 100, 0, w: 700, h: 500);
    final api = d.shape('basic.rect', 150, 100, text: 'API', parent: zone);
    final db = d.shape('basic.rect', 500, 300, text: 'DB', parent: zone);
    final id = d.line(_bound(api), _bound(db), text: 'reads', parent: zone);
    d.doc.apply(
      Transaction([
        UpdateOp(id, const {K.route: 'elbow'}),
      ]),
    );
    final route = d.scene.routeOf(id);
    final xml = d.export();
    final cell = XmlDocument.parse(xml)
        .findAllElements('mxCell')
        .singleWhere((c) => c.getAttribute('edge') == '1');
    final style = {
      for (final p in cell.getAttribute('style')!.split(';'))
        p.split('=').first: p.split('=').last,
    };
    expect(150 + 120 * double.parse(style['exitX']!), route.start.x);
    expect(300 + 60 * double.parse(style['entryY']!), route.end.y);
    final bends = [
      for (final p in cell.findAllElements('Array').single.childElements)
        (
          double.parse(p.getAttribute('x')!) + 100,
          double.parse(p.getAttribute('y')!),
        ),
    ];
    expect(bends, [
      for (final p in route.points.sublist(1, route.points.length - 1))
        (p.x, p.y),
    ]);

    ConnectorNode back(String xml) =>
        _import(xml).document.all<ConnectorNode>().single;
    final same = back(xml);
    expect((same.from as BoundEndpoint).anchor, const AutoAnchor());
    expect((same.to as BoundEndpoint).anchor, const AutoAnchor());
    expect(same.points, isEmpty);

    final first = '<mxPoint x="${(bends.first.$1 - 100).toInt()}"';
    expect(xml, contains(first));
    final other = back(
      xml
          .replaceFirst(first, '<mxPoint x="310"')
          .replaceFirst(
            RegExp('exitX=[^;]+;exitY=[^;]+;'),
            'exitX=0.5;exitY=1;',
          ),
    );
    expect((other.from as BoundEndpoint).anchor, const FixedAnchor(0.5, 1));
    expect((other.to as BoundEndpoint).anchor, const AutoAnchor());
    expect(other.points, hasLength(bends.length));
    expect(other.points.first.x, 410);

    for (final way in ['', '|||', 'x', '|||NaN,1', '||a|b,c']) {
      final odd = back(
        xml.replaceFirst(RegExp('formeaWay=[^;]*;'), 'formeaWay=$way;'),
      );
      expect(odd.points, hasLength(bends.length), reason: way);
    }
  });

  test('the dot of a circuit goes with its wire and stays out of ours', () {
    final d = _Doc();
    final v = d.shape('elec.battery', 0, 0, w: 60, h: 42);
    final wires = <NodeId>[];
    for (final y in const [-200.0, 200.0]) {
      final r = d.shape('elec.resistor', 200, y, w: 60, h: 32);
      wires.add(d.line(_bound(v, 1, 0.5), _bound(r, 0, 0.5)));
    }
    d.doc.apply(
      Transaction([
        for (final w in wires)
          UpdateOp(w, const {K.route: 'elbow', K.endMarker: 'none'}),
      ]),
    );
    expect(d.scene.wireJoints(d.page), hasLength(1));
    final xml = d.export();
    final dot = XmlDocument.parse(xml)
        .findAllElements('mxCell')
        .singleWhere(
          (c) => c.getAttribute('style')?.contains('=joint;') ?? false,
        );
    expect(dot.getAttribute('parent'), wires.last.value);
    final r = _import(xml);
    expect(r.warnings, isEmpty);
    expect(r.document.all<ShapeNode>(), hasLength(3));
    expect(
      [for (final c in r.document.all<ConnectorNode>()) c.text.plainText],
      ['', ''],
    );
  });

  test('no text over the notch of a chevron or the rules of a storage', () {
    final d = _Doc();
    d.shape('flow.internalStorage', 0, 0, w: 100, h: 50, text: 'Orders');
    d.shape('basic.chevron', 200, 0, w: 200, h: 60, text: 'Pack');
    final xml = d.export();
    expect(xml, contains('spacingLeft=16;spacingTop=8;'));
    expect(xml, contains('spacingLeft=30;spacingRight=30;'));
    final back = _import(xml);
    expect(back.warnings, isEmpty);
    expect(back.document.named('Orders').shape, 'flow.internalStorage');
    expect(back.document.named('Pack').shape, 'basic.chevron');
  });

  test('a mirrored triangle keeps its lines where they were', () {
    for (final flips in const [
      {K.flipH: true},
      {K.flipV: true},
      {K.flipH: true, K.flipV: true, K.rot: 40},
    ]) {
      final d = _Doc();
      final t = d.shape('basic.triangle', 0, 0, more: flips);
      final id = d.line(_bound(t, 1, 1), const FreeEndpoint(Vec2(400, 50)));
      final m = _import(d.export()).document.all<ConnectorNode>().single;
      expect((m.from as BoundEndpoint).anchor, const FixedAnchor(1, 1));
      expect(
        (m.from as BoundEndpoint).fallback.distanceTo(
          d.scene.routeOf(id).start,
        ),
        lessThan(0.01),
      );
    }
  });

  test('the sections of a class, bold words, links and data survive', () {
    final d = _Doc();
    d.shape(
      'uml.class',
      0,
      0,
      more: {
        K.text: [
          {'t': 'Order\n---\n+ id: '},
          {'t': 'int', 'b': true},
          {'t': '\n+ a < b & c\n---\n+ pay()'},
        ],
        K.link: 'https://example.com/?a=1&b=2',
        K.data: {'owner': 'Ana "A"', 'bad name': 'x', 'link': 'javascript:1'},
      },
    );
    final xml = d.export();
    final m = _import(xml).document.all<ShapeNode>().single;
    expect(
      m.text.plainText,
      'Order\n---\n+ id: int\n+ a < b & c\n---\n+ pay()',
    );
    expect(
      m.text.runs.any((r) => r.text == 'int' && (r.bold ?? false)),
      isTrue,
    );
    expect(m.link, 'https://example.com/?a=1&b=2');
    expect(m.data, {'owner': 'Ana "A"'});
    expect(xml, contains('&lt;hr size='));
  });

  test('an AWS icon goes out as an icon, its name under it, and comes '
      'back to its box and its line', () {
    final names = AwsIconNames(awsIds);
    var known = 0;
    for (final id in awsIds) {
      final look = awsLook(id);
      if (look == null) continue;
      known++;
      final s = DrawioStyle.parse(look);
      final icon = awsIconOf(s['shape']!, s)!;
      expect(names.find(icon.name), id);
    }
    expect(known, greaterThan(650));

    final d = _Doc();
    final fn = d.shape('aws.lambda', 100, 50, w: 80, h: 88, text: 'Orders');
    final box = d.shape('basic.rect', 400, 50, text: 'Out');
    d
      ..shape(
        'aws.simpleStorageServiceBucket',
        100,
        300,
        w: 64,
        h: 88,
        text: 'Files',
        more: {K.rot: 30, K.flipH: true},
      )
      ..line(_bound(fn, 1, 0.5), _bound(box, 0, 0.5));
    final xml = d.export();
    final cell = XmlDocument.parse(xml)
        .findAllElements('mxCell')
        .firstWhere((c) => c.getAttribute('value') == 'Orders');
    expect(
      cell.getAttribute('style'),
      allOf(
        contains('resIcon=mxgraph.aws4.lambda;'),
        contains('verticalLabelPosition=bottom;'),
        contains('fillColor=#ED7100;'),
        isNot(contains('image=')),
      ),
    );
    final g = cell.getElement('mxGeometry')!;
    expect(
      [
        for (final k in ['x', 'y', 'width', 'height']) g.getAttribute(k),
      ],
      ['108', '50', '64', '64'],
    );
    final r = DrawioImporter.import(
      xml,
      shapes: _shapes,
      ids: SequentialIdGenerator(),
      iconIds: awsIds,
    );
    for (final (was, now) in [
      for (final (i, n) in d.doc.all<ShapeNode>().indexed)
        (n, r.document.all<ShapeNode>()[i]),
    ]) {
      expect(
        (now.shape, now.x, now.y, now.w, now.h, now.rotation, now.flipH),
        (was.shape, was.x, was.y, was.w, was.h, was.rotation, was.flipH),
      );
      expect(now.text, was.text);
    }
    final from = r.document.all<ConnectorNode>().single.from as BoundEndpoint;
    expect(from.node, r.document.named('Orders').id);
    expect(from.anchor, const FixedAnchor(1, 0.5));
  });

  test(
    'what draw.io lacks goes as a picture of itself with its text apart',
    () {
      final d = _Doc();
      d.shape('elec.resistor', 10, 20, w: 60, h: 32, text: 'R1 220 Ω');
      final cell = XmlDocument.parse(d.export())
          .findAllElements('mxCell')
          .singleWhere((c) => c.getAttribute('vertex') == '1');
      final style = cell.getAttribute('style')!;
      expect(cell.getAttribute('value'), 'R1 220 Ω');
      expect(style, startsWith('shape=image;'));
      final picture = utf8.decode(
        base64.decode(
          RegExp('image=data:image/svg.xml,([^;]+);').firstMatch(style)![1]!,
        ),
      );
      expect(picture, contains('viewBox="10 20 60 32"'));
      expect(picture, isNot(contains('R1')));
      expect(style, contains('spacingTop=12;'));
    },
  );

  test(
    'handwriting comes back as strokes and a picture as a picture, in place',
    () {
      final d = _Doc();
      final png = AssetBlob.fromBytes(
        Uint8List.fromList(
          base64.decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
          ),
        ),
        mime: 'image/png',
      );
      d.add(
        NodeKind.image,
        ImageNode.createProps(x: 50, y: 60, w: 70, h: 80, asset: png.id),
      );
      for (final x in const [300.0, 340.0]) {
        d.add(
          NodeKind.ink,
          InkNode.createProps(
            x: x,
            y: 10,
            w: 30,
            h: 30,
            samples: const [
              InkSample(0, 0),
              InkSample(20, 30),
              InkSample(30, 0),
            ],
          ),
        );
      }
      final xml = d.export(assets: {png.id: png});
      final r = _import(xml);
      expect(r.warnings, isEmpty);
      final image = r.document.all<ImageNode>().single;
      expect(image.asset, png.id);
      expect((image.x, image.y, image.w), (50, 60, 70));
      final before = d.doc.all<InkNode>(), after = r.document.all<InkNode>();
      expect(after, hasLength(2));
      for (final (i, n) in before.indexed) {
        expect(after[i].samples, n.samples);
        expect(after[i].x, closeTo(n.x, 1e-3));
        expect(after[i].w, n.w);
      }
      final cell = RegExp(
        '<mxGeometry x="([^"]+)" y="([^"]+)" width="([^"]+)" ',
      ).allMatches(xml).last;
      final wide = _import(
        xml.replaceRange(
          cell.start,
          cell.end,
          '<mxGeometry x="0" y="0" width="${double.parse(cell[3]!) * 2}" ',
        ),
      ).document.all<InkNode>();
      expect(wide.first.w, closeTo(before.first.w * 2, 1e-3));
      expect(wide.last.x - wide.first.x, closeTo(80, 0.01));
    },
  );

  test('groups and layers stay; what is hidden is not in the file', () {
    final d = _Doc();
    d.doc.apply(
      Transaction([
        UpdateOp(d.layer, const {K.name: 'Red', K.locked: true}),
      ]),
    );
    final g = d.add(NodeKind.group, GroupNode.createProps());
    final a = d.shape('basic.rect', 100, 100, text: 'in', parent: g);
    d.shape('basic.rect', 300, 100, text: 'too', parent: g);
    final gone = d.shape(
      'basic.rect',
      500,
      500,
      text: 'secret',
      more: {K.hidden: true},
    );
    d.line(_bound(a), _bound(gone));
    final layer = d.add(
      NodeKind.layer,
      LayerNode.createProps(name: 'Draft', hidden: true),
      parent: d.page,
    );
    d.shape('basic.rect', 0, 0, text: 'draft', parent: layer);

    final xml = d.export();
    expect(xml, isNot(contains('secret')));
    expect(xml, isNot(contains('raft')));
    final doc = _import(xml).document;
    final red = doc.all<LayerNode>().single;
    expect((red.name, red.locked), ('Red', true));
    final group = doc.all<GroupNode>().single;
    expect(
      (doc.named('in').parent, doc.named('too').parent),
      (group.id, group.id),
    );
    expect((doc.named('too').x, doc.named('too').y), (300, 100));
    final line = doc.all<ConnectorNode>().single;
    expect((line.from as BoundEndpoint).node, doc.named('in').id);
    expect(line.to, isA<FreeEndpoint>());
  });

  test('the style that names a shape of ours is read as data', () {
    const file =
        '<mxGraphModel><root><mxCell id="0"/><mxCell id="1" parent="0"/>'
        '<mxCell id="2" parent="1" vertex="1" value="x" style="ellipse;'
        'formea=../../etc;formeaParams=corner:NaN,:3,a:b:c,x"><mxGeometry '
        'width="10" height="10" as="geometry"/></mxCell></root></mxGraphModel>';
    final n = _import(file).document.all<ShapeNode>().single;
    for (final ink in ['%%%', 'e30=', 'W251bGwsMSxbXSx7fV0=']) {
      final doc = _import(
        file.replaceFirst('ellipse;', 'shape=image;formeaInk=$ink;'),
      ).document;
      expect(doc.all<InkNode>(), isEmpty, reason: ink);
      expect(doc.all<ShapeNode>(), hasLength(1), reason: ink);
    }
    expect(n.shape, 'basic.ellipse');
    expect(n.params, isEmpty);
  });

  test('a note goes with its text at the size it is read', () {
    final d = _Doc();
    d.shape(
      'note.sticky',
      0,
      0,
      w: 200,
      h: 200,
      text: 'Hi',
      more: _shapes.resolve('note.sticky').initialProps,
    );
    final n = _import(d.export()).document.all<ShapeNode>().single;
    expect(n.textStyle.fontSize, greaterThan(20));
  });

  test('the same document always gives the same text', () {
    final d = _Doc()..shape('elec.led', 0, 0, text: 'D1');
    expect(d.export(), d.export());
  });
}
