library;

import 'dart:io';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_io/src/drawio/drawio_model.dart';
import 'package:board_io/src/drawio/drawio_original.dart';
import 'package:board_io/src/drawio/drawio_reader.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

final ShapeRegistry _shapes = StandardShapes.registry();

ImportResult _open(String xml) =>
    DrawioImporter.import(xml, shapes: _shapes, ids: SequentialIdGenerator());

String _write(ImportResult r, [List<Op> ops = const []]) {
  final file = BoardCodec.decode(
    BoardCodec.encode(
      r.document,
      assets: r.assets,
      modifiedAt: DateTime.utc(2026),
    ),
  );
  if (ops.isNotEmpty) file.document.apply(Transaction(ops));
  return DrawioExporter.export(
    SceneGeometry(
      file.document,
      _shapes,
      textMeasurer: const FakeTextMeasurer(),
      router: const StandardConnectorRouter(),
    ),
    assets: file.assets,
  );
}

List<Map<String, Map<String, Object?>>> _cells(String xml) => [
  for (final page in readDrawio(xml, WarningSink()))
    {for (final c in page.cells) c.id: _all(c)},
];

Map<String, Object?> _all(RawCell c) {
  final g = c.geometry;
  return {
    'parent': c.parent,
    'value': c.value,
    'style': c.style,
    'vertex': c.vertex,
    'edge': c.edge,
    'source': c.source,
    'target': c.target,
    'visible': c.visible,
    'collapsed': c.collapsed,
    'placeholders': c.placeholders,
    'attributes': c.attributes,
    if (g != null) ...{
      'box': [g.x, g.y, g.width, g.height],
      'relative': g.relative,
      'points': g.points,
      'ends': [g.sourcePoint, g.targetPoint, g.offset],
    },
  };
}

Map<String, Set<String>> _changes(String was, String now, [int page = 0]) {
  final a = _cells(was)[page], b = _cells(now)[page];
  return {
    for (final id in {...a.keys, ...b.keys})
      if (!a.containsKey(id))
        id: {'new'}
      else if (!b.containsKey(id))
        id: {'gone'}
      else if ([
            for (final key in {...a[id]!.keys, ...b[id]!.keys})
              if ('${a[id]![key]}' != '${b[id]![key]}') key,
          ]
          case final fields when fields.isNotEmpty)
        id: fields.toSet(),
  };
}

String _file(String cells, {String more = ''}) =>
    '<mxfile host="app.diagrams.net"><diagram id="p1" name="One">'
    '<mxGraphModel grid="1" gridSize="10" pageWidth="850"><root>'
    '<mxCell id="0"/><mxCell id="1" parent="0"/>$cells'
    '</root></mxGraphModel></diagram>$more</mxfile>';

String _box(
  String id,
  String value,
  String style, {
  String parent = '1',
  int x = 0,
  int y = 0,
  int w = 120,
  int h = 60,
  String more = '',
}) =>
    '<mxCell id="$id" value="$value" style="$style" vertex="1" '
    'parent="$parent" $more><mxGeometry x="$x" y="$y" width="$w" height="$h" '
    'as="geometry"/></mxCell>';

String _edge(String id, String from, String to, [String style = '']) =>
    '<mxCell id="$id" style="$style" edge="1" parent="1" source="$from" '
    'target="$to"><mxGeometry relative="1" as="geometry"/></mxCell>';

Node _node(ImportResult r, String cell) => r.document
    .descendantsOf(NodeId.root)
    .firstWhere((n) => OriginalCell.of(n)?.id == cell);

void main() {
  group('nothing touched, nothing changed:', () {
    for (final name in const [
      'aws',
      'basic',
      'c4',
      'compressed',
      'erd',
      'groups',
      'pages',
      'shapes',
    ]) {
      test(name, () {
        final was = File('test/fixtures/$name.drawio').readAsStringSync();
        final now = _write(_open(was));
        final pages = _cells(was).length;
        expect(_cells(now), hasLength(pages));
        for (var i = 0; i < pages; i++) {
          if (_cells(was)[i].isEmpty) continue;
          expect(_changes(was, now, i), isEmpty, reason: 'page $i');
        }
      });
    }
  });

  test('a colour changes the colour, and the rest of the style stays', () {
    const style =
        'shape=mxgraph.aws4.resourceIcon;resIcon=mxgraph.aws4.s3;'
        'sketch=1;fillColor=#7AA116;gradientColor=#FFFFFF;custom=1;';
    final was = _file(_box('a', 'Files', style) + _box('b', '', style, x: 200));
    final r = _open(was);
    final now = _write(r, [
      UpdateOp(_node(r, 'a').id, {
        K.fill: const SolidFill(ColorValue.rgb(1, 2, 3)).toJson(),
      }),
    ]);
    expect(_changes(was, now), {
      'a': {'style'},
    });
    final a = '${_cells(now).single['a']!['style']}';
    expect(a, contains('fillColor=#010203;'));
    expect(a, isNot(contains('gradientColor')));
    expect(a, contains('resIcon=mxgraph.aws4.s3;sketch=1;'));
    expect(a, contains('custom=1;'));
  });

  test('moving a box moves its cell, and what it holds goes along', () {
    final was = _file(
      _box('zone', 'Zone', 'rounded=1;container=1;', w: 400, h: 300) +
          _box('in', 'In', 'rounded=0;', parent: 'zone', x: 40, y: 50) +
          _box('out', 'Out', 'rounded=0;', x: 600, y: 50) +
          _edge(
            'e',
            'in',
            'out',
            'edgeStyle=orthogonalEdgeStyle;jumpStyle=arc;',
          ),
    );
    final r = _open(was);
    UpdateOp by(String cell, double dx, double dy) {
      final n = _node(r, cell) as ShapeNode;
      return UpdateOp(n.id, {K.x: n.x + dx, K.y: n.y + dy});
    }

    final now = _write(r, [by('zone', 30, 20), by('in', 30, 20)]);
    expect(_changes(was, now), {
      'zone': {'box'},
    });
    expect(_cells(now).single['zone']!['box'], [30, 20, 400, 300]);
  });

  test('a turned drawing, its label beside it and its line stay together', () {
    final was = _file(
      _box(
            'cyl',
            'Data',
            'shape=cylinder3;direction=south;labelPosition=right;align=left;',
            x: 100,
            y: 100,
            h: 40,
          ) +
          _box('b', 'B', '', x: 400, y: 100) +
          _edge('e', 'cyl', 'b'),
    );
    final r = _open(was);
    final n = _node(r, 'cyl') as ShapeNode;
    final label = r.document.childrenOf(n.id).single as ShapeNode;
    final now = _write(r, [
      UpdateOp(n.id, {K.x: n.x + 10}),
      UpdateOp(label.id, {
        K.x: label.x + 10,
        K.text: RichText.plain('Cold <data>').toJson(),
      }),
    ]);
    expect(_changes(was, now), {
      'cyl': {'box', 'value', 'style'},
    });
    final cell = _cells(now).single['cyl']!;
    expect(cell['box'], [110, 100, 120, 40]);
    expect(cell['value'], 'Cold &lt;data&gt;');
    expect(cell['style'], contains('labelPosition=right;'));

    final gone = _write(r, [DeleteOp(label.id)]);
    expect(_changes(was, gone), {
      'cyl': {'value'},
    });
  });

  test('a line tied elsewhere is written anew and comes back the same', () {
    final was = _file(
      _box('a', 'A', 'triangle;direction=south;flipV=1;', w: 80, h: 80) +
          _box('b', 'B', '', x: 400) +
          _box('c', 'C', 'shape=cube;direction=north;', x: 400, y: 300) +
          _edge(
            'e',
            'a',
            'b',
            'endArrow=block;strokeColor=#FF0000;flowAnimation=1;',
          ),
    );
    final r = _open(was);
    final e = _node(r, 'e') as ConnectorNode;
    final to = BoundEndpoint(
      _node(r, 'c').id,
      anchor: const FixedAnchor(0.25, 0),
      fallback: Vec2.zero,
    );
    final now = _write(r, [
      UpdateOp(e.id, {K.to: to.toJson()}),
    ]);
    expect(_changes(was, now).keys, {'e'});
    final cell = _cells(now).single['e']!;
    expect((cell['source'], cell['target']), ('a', 'c'));
    expect(cell['style'], contains('strokeColor=#FF0000;flowAnimation=1;'));

    final back = _open(now);
    final again = _node(back, 'e') as ConnectorNode;
    final end = again.to as BoundEndpoint;
    expect(end.node, _node(back, 'c').id);
    final anchor = end.anchor as FixedAnchor;
    expect(anchor.u, closeTo(0.25, 0.001));
    expect(anchor.v, closeTo(0, 0.001));
    expect(
      (again.from as BoundEndpoint).anchor,
      (e.from as BoundEndpoint).anchor,
    );
    expect(_changes(now, _write(back)), isEmpty);
  });

  group('a class made of rows', () {
    final was = _file(
      '${_box('k', 'User', 'swimlane;fontStyle=1;childLayout=stackLayout;startSize=26;', w: 160, h: 86)}'
      '${_box('r1', '+ id: int', 'text;strokeColor=none;', parent: 'k', y: 26, w: 160, h: 26)}'
      '${_box('r2', '+ name: String', 'text;strokeColor=none;', parent: 'k', y: 52, w: 160, h: 26)}'
      '${_box('b', 'B', '', x: 400)}'
      '${_edge('e', 'r2', 'b')}',
    );

    test('keeps them, and the line tied to one', () {
      final r = _open(was);
      expect(_node(r, 'k'), isA<ShapeNode>());
      final n = _node(r, 'k') as ShapeNode;
      final now = _write(r, [
        UpdateOp(n.id, {K.x: n.x + 10}),
      ]);
      expect(_changes(was, now), {
        'k': {'box'},
      });
    });

    test('is one cell once its text changes, and the line goes to it', () {
      final r = _open(was);
      final now = _write(r, [
        UpdateOp(_node(r, 'k').id, {
          K.text: RichText.plain('User\n---\n+ id: long').toJson(),
        }),
      ]);
      final cells = _cells(now).single;
      expect(cells.keys, isNot(contains('r1')));
      final k = cells.values.singleWhere(
        (c) => '${c['value']}'.contains('long'),
      );
      expect(cells[cells['e']!['source']], same(k));
    });
  });

  test('what draw.io had hidden goes back hidden; what is hidden here does '
      'not go', () {
    final was = _file(
      '<mxCell id="notes" value="Notes" parent="0" visible="0"/>'
      '${_box('n', 'Draft', '', parent: 'notes')}'
      '${_box('h', 'Off', '', more: 'visible="0"')}'
      '${_box('a', 'Secret', '', x: 300)}',
    );
    final r = _open(was);
    expect(_changes(was, _write(r)), isEmpty);
    final now = _write(r, [
      UpdateOp(_node(r, 'a').id, const {K.hidden: true}),
      UpdateOp(_node(r, 'h').id, const {K.hidden: null}),
    ]);
    expect(_changes(was, now), {
      'a': {'gone'},
      'h': {'visible'},
    });
    expect(now, isNot(contains('Secret')));
  });

  test('a link to a page is one here, and goes back', () {
    String link(String id, String to) =>
        '<UserObject id="$id" label="Go" link="data:page/id,$to" owner="me">'
        '<mxCell style="" vertex="1" parent="1"><mxGeometry width="40" '
        'height="20" as="geometry"/></mxCell></UserObject>';
    final was = _file(
      link('a', 'p2') + link('b', 'nowhere'),
      more: '<diagram id="p2" name="Two"/>',
    );
    final r = _open(was);
    expect(_node(r, 'a').linkedPage, r.document.pages[1].id);
    expect(_node(r, 'a').link, isNull);
    expect(_node(r, 'b').linkedPage, isNull);
    expect(
      [
        for (final w in r.warnings)
          if (w.kind == ImportWarningKind.droppedLink) w.detail,
      ],
      ['data:page/id,nowhere'],
    );
    final now = _write(r);
    expect(_changes(was, now), isEmpty);
    expect(now, contains('<diagram id="p2" name="Two">'));
  });

  test('a copy gets an id of its own, and its label', () {
    final was = _file(
      _box('a', 'Under', 'shape=cloud;verticalLabelPosition=top;') +
          _edge('e', 'a', 'a'),
    );
    final r = _open(was);
    final n = _node(r, 'a');
    final label = r.document.childrenOf(n.id).single;
    final now = _write(r, [
      CreateOp(
        const NodeId('copy'),
        n.kind,
        n.props.merged({K.x: 500, K.order: 'zz'}),
      ),
      CreateOp(
        const NodeId('copyLabel'),
        label.kind,
        label.props.merged({
          K.parent: 'copy',
          K.x: (label as ShapeNode).x + 500 - (n as ShapeNode).x,
        }),
      ),
    ]);
    expect(_changes(was, now), {
      'copy': {'new'},
    });
    expect(_cells(now).single['copy']!['value'], 'Under');
  });

  test('a record that cannot be read is no obstacle', () {
    final r = _open(_file(_box('a', 'A', 'rounded=1;')));
    for (final bad in const [
      '',
      '{',
      '[]',
      '{"i":3}',
      '{"i":"a","x":"<"}',
      '{"i":"a","x":"<mxCell/>","n":[1]}',
    ]) {
      final xml = _write(r, [
        UpdateOp(_node(r, 'a').id, {
          K.data: {originalCellKey: bad},
        }),
      ]);
      expect(_cells(xml).single.values.map((c) => c['value']), contains('A'));
      expect(xml, isNot(contains('drawio.cell')));
    }
  });
}
