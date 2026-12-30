import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_io/src/drawio/drawio_symbols.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

import 'support.dart';

ImportResult _import(String cells) => DrawioImporter.import(
  '<mxGraphModel><root><mxCell id="0"/><mxCell id="1" parent="0"/>'
  '$cells</root></mxGraphModel>',
  shapes: StandardShapes.registry(),
  ids: SequentialIdGenerator(),
);

String _v(
  String id,
  String style,
  num x,
  num y,
  num w,
  num h, {
  String value = '',
  String parent = '1',
}) =>
    '<mxCell id="$id" value="$value" style="$style" vertex="1" '
    'parent="$parent"><mxGeometry x="$x" y="$y" width="$w" height="$h" '
    'as="geometry"/></mxCell>';

String _e(
  String ends,
  String style, {
  String geometry = '',
  String kids = '',
}) =>
    '<mxCell id="e" style="$style" edge="1" parent="1" $ends><mxGeometry '
    'relative="1" as="geometry">$geometry</mxGeometry></mxCell>$kids';

Vec2 _at(Document doc, Endpoint e) => switch (e) {
  FreeEndpoint(:final point) => point,
  BoundEndpoint(:final node, anchor: final FixedAnchor a) => () {
    final n = doc.node(node)! as ShapeNode;
    return n.toPage.apply(Vec2(a.u * n.w, a.v * n.h));
  }(),
  BoundEndpoint(:final fallback) => fallback,
};

Matcher _near(double x, double y) => isA<Vec2>()
    .having((p) => p.x, 'x', closeTo(x, 0.6))
    .having((p) => p.y, 'y', closeTo(y, 0.6));

void main() {
  test('a symbol of the table is where its definition draws it', () {
    final shapes = StandardShapes.registry();
    for (final MapEntry(key: id, value: art) in symbolArt.entries) {
      expect(shapes.has(id), isTrue, reason: id);
      final def = shapes.resolve(id);
      expect(
        (def.defaultWidth, def.defaultHeight),
        (art.nodeW, art.nodeH),
        reason: id,
      );
      final ports = def
          .build(
            ShapeBuildContext(
              art.nodeW,
              art.nodeH,
              def.resolveParams(const {}),
            ),
          )
          .ports;
      for (final t in art.terminals) {
        expect(
          ports.any(
            (p) => (Vec2(p.u * art.nodeW, p.v * art.nodeH) - t).length < 0.6,
          ),
          isTrue,
          reason: '$id has no port at $t',
        );
      }
    }
  });

  group('labels', () {
    test('one beside, over or upwards is a box of its own held there', () {
      final r = _import(
        _v(
              'a',
              'labelPosition=right;align=left;',
              0,
              0,
              40,
              40,
              value: 'Side',
            ) +
            _v(
              'b',
              'verticalLabelPosition=top;verticalAlign=bottom;',
              100,
              100,
              40,
              40,
              value: 'Over',
            ) +
            _v('c', 'horizontal=0;', 200, 0, 40, 120, value: 'Upwards'),
      );
      final side = r.document.shapeWithText('Side');
      expect(side.shape, 'basic.text');
      expect(side.x, greaterThanOrEqualTo(40));
      final over = r.document.shapeWithText('Over');
      expect(over.y + over.h, lessThanOrEqualTo(100));
      expect(r.document.shapeWithText('Upwards').rotation, 270);
      for (final n in [side, over]) {
        final held = r.document.node(n.parent!)! as ShapeNode;
        expect((held.w, held.h, held.text.isEmpty), (40, 40, true));
      }
    });

    test('a text that does not wrap keeps its line, a word is never cut', () {
      final r = _import(
        _v('a', 'text;html=1;', 0, 0, 10, 20, value: 'Title text') +
            _v(
              'b',
              'text;html=1;whiteSpace=wrap;',
              0,
              50,
              10,
              20,
              value: 'Legend',
            ) +
            _v(
              'c',
              'rhombus;whiteSpace=wrap;html=1;',
              0,
              100,
              60,
              60,
              value: 'Destination?',
            ),
      );
      expect(r.document.shapeWithText('Title text').w, greaterThan(50));
      expect(r.document.shapeWithText('Legend').w, greaterThan(36));
      expect(
        r.document.shapeWithText('Destination?').textStyle.fontSize,
        lessThan(12),
      );
    });

    test('colours, sizes, headings, lists and cells of a table', () {
      final r = _import(
        _v(
          'a',
          'html=1;',
          0,
          0,
          200,
          200,
          value:
              '&lt;h1&gt;Big&lt;/h1&gt;&lt;font color=&quot;#ff0000&quot; '
              'style=&quot;font-size: 9px&quot;&gt;red&lt;/font&gt;'
              '&lt;ul&gt;&lt;li&gt;one&lt;/li&gt;&lt;/ul&gt;'
              '&lt;table&gt;&lt;tr&gt;&lt;td&gt;FK1&lt;br&gt;&lt;/td&gt;'
              '&lt;td&gt;id&lt;br&gt;&lt;/td&gt;&lt;/tr&gt;&lt;tr&gt;&lt;td&gt;'
              '&lt;br&gt;&lt;/td&gt;&lt;td&gt;name&lt;/td&gt;&lt;/tr&gt;'
              '&lt;/table&gt;',
        ),
      );
      final text = r.document.all<ShapeNode>().single.text;
      expect(text.plainText, 'Big\nred\n• one\nFK1 id\nname');
      final big = text.runs.firstWhere((t) => t.text.contains('Big'));
      expect((big.bold, big.size), (true, 24));
      final red = text.runs.firstWhere((t) => t.text.contains('red'));
      expect((red.color, red.size), (const ColorValue.rgb(255, 0, 0), 9));
    });

    test('a line break in the text of an HTML label is one', () {
      final r = _import(
        _v('a', 'html=1;', 0, 0, 80, 80, value: 'User&#10;Pic'),
      );
      expect(r.document.all<ShapeNode>().single.text.plainText, 'User\nPic');
    });

    test('a label pushed back along the line is that of its middle', () {
      final r = _import(
        _v('a', '', 0, 0, 100, 40) +
            _v('b', '', 300, 0, 100, 40) +
            _e(
              'source="a" target="b"',
              'exitX=1;exitY=0.5;entryX=0;entryY=0.5;',
              kids:
                  '<mxCell id="l" value="lives at" style="edgeLabel;" '
                  'vertex="1" connectable="0" parent="e"><mxGeometry x="0.5" '
                  'relative="1" as="geometry"><mxPoint x="-50" as="offset"/>'
                  '</mxGeometry></mxCell>',
            ),
      );
      final line = r.document.all<ConnectorNode>().single;
      expect(line.text.plainText, 'lives at');
      expect(line.textEnd.isEmpty, isTrue);
    });
  });

  group('containers', () {
    test('a lane with its title down the side is a lane of ours', () {
      final r = _import(
        _v(
              'p',
              'swimlane;horizontal=0;startSize=20;',
              0,
              0,
              400,
              200,
              value: 'Pool',
            ) +
            _v(
              'l',
              'swimlane;horizontal=0;startSize=20;',
              20,
              0,
              380,
              100,
              value: 'Lane',
              parent: 'p',
            ),
      );
      final pool = r.document.shapeWithText('Pool');
      final lane = r.document.shapeWithText('Lane');
      expect((pool.shape, lane.shape), ('bpmn.pool', 'bpmn.lane'));
      expect((lane.parent, lane.params['band']), (pool.id, 20));
      expect(r.warnings, isEmpty);
    });

    test('a class written in one cell is a class', () {
      final r = _import(
        _v(
          'a',
          'html=1;overflow=fill;',
          0,
          0,
          160,
          90,
          value:
              '&lt;p&gt;Class&lt;/p&gt;&lt;hr size=&quot;1&quot;/&gt;'
              '&lt;p&gt;+ field&lt;/p&gt;',
        ),
      );
      final n = r.document.all<ShapeNode>().single;
      expect(n.shape, 'uml.class');
      expect(n.text.plainText, 'Class\n$sectionSeparator\n+ field');
    });

    test('a colour is taken from the cell around it', () {
      final r = _import(
        _v('l', 'swimlane;fillColor=#A0522D;', 0, 0, 200, 200) +
            _v(
              't',
              'fillColor=swimlane;strokeColor=inherit;',
              10,
              40,
              80,
              40,
              value: 'Task',
              parent: 'l',
            ),
      );
      expect(
        r.document.shapeWithText('Task').fill,
        const SolidFill(ColorValue.rgb(0xA0, 0x52, 0x2D)),
      );
      expect(r.warnings, isEmpty);
    });
  });

  group('symbols', () {
    const resistor =
        'shape=mxgraph.electrical.resistors.resistor_2;'
        'verticalLabelPosition=bottom;verticalAlign=top;';

    test('one keeps the place and the size of its drawing', () {
      final r = _import(_v('r', resistor, 100, 100, 100, 20, value: 'R1'));
      final n = r.document.shapeWithText('R1');
      final art = symbolArt[n.shape]!;
      final scale = n.w / art.nodeW;
      expect(n.shape, startsWith('elec.resistor'));
      expect(art.w * scale, closeTo(100, 1));
      expect(n.y + (art.y + art.h / 2) * scale, closeTo(110, 0.1));
    });

    test('a wire ends at its lead and stays straight', () {
      final r = _import(
        _v('r', resistor, 100, 100, 100, 40) +
            _e(
              'source="r"',
              'edgeStyle=orthogonalEdgeStyle;exitX=1;exitY=0.5;exitPerimeter=0;',
              geometry: '<mxPoint x="400" y="120" as="targetPoint"/>',
            ),
      );
      final wire = r.document.all<ConnectorNode>().single;
      final a = _at(r.document, wire.from), b = _at(r.document, wire.to);
      expect(a.y, closeTo(b.y, 0.01));
      expect(a, _near(200, 120));
    });

    test('a level line to an event stays level', () {
      final r = _import(
        _v('t', 'rounded=1;', 0, 20, 100, 60) +
            _v(
              'v',
              'shape=mxgraph.bpmn.shape;perimeter=ellipsePerimeter;'
                  'outline=end;symbol=general;',
              200,
              30,
              40,
              40,
            ) +
            _e('source="t" target="v"', 'edgeStyle=none;'),
      );
      final line = r.document.all<ConnectorNode>().single;
      expect(_at(r.document, line.to), _near(200, 50));
    });

    test('a wall with a corner is a wall for each side', () {
      final r = _import(
        _v('w', 'shape=mxgraph.floorplan.wallCorner;', 0, 0, 100, 60) +
            _v('u', 'shape=mxgraph.floorplan.wallU;', 200, 0, 100, 60),
      );
      final groups = r.document.all<GroupNode>();
      expect(groups, hasLength(2));
      final corner = r.document.childrenOf(groups.first.id).cast<ShapeNode>();
      expect({for (final n in corner) n.shape}, {'plan.wall'});
      expect({for (final n in corner) (n.w, n.rotation)}, {(100, 0), (60, 90)});
      expect(r.document.childrenOf(groups.last.id), hasLength(3));
      expect(r.warnings, isEmpty);
    });
  });

  group('lines', () {
    test('the corner of the box of an ellipse is a place of the ellipse', () {
      final r = _import(
        _v('a', 'ellipse;', 0, 0, 100, 100) +
            _e(
              'source="a"',
              'exitX=0;exitY=0;',
              geometry: '<mxPoint x="-90" y="-90" as="targetPoint"/>',
            ),
      );
      final line = r.document.all<ConnectorNode>().single;
      expect(_at(r.document, line.from), _near(14.6, 14.6));
    });

    test('a message goes straight across to an activation', () {
      final r = _import(
        _v('a', 'perimeter=orthogonalPerimeter;', 0, 0, 10, 200) +
            _v('b', 'perimeter=orthogonalPerimeter;', 200, 50, 10, 200) +
            _e('source="a" target="b"', 'entryX=0;entryY=0;'),
      );
      final line = r.document.all<ConnectorNode>().single;
      expect(_at(r.document, line.from), _near(10, 50));
    });

    test('an elbow leaves from the sides that look at each other', () {
      final r = _import(
        _v('a', '', 100, 0, 80, 40) +
            _v('b', '', 0, 100, 80, 40) +
            _e(
              'source="a" target="b"',
              'edgeStyle=elbowEdgeStyle;elbow=vertical;',
            ),
      );
      final line = r.document.all<ConnectorNode>().single;
      expect(_at(r.document, line.from), _near(140, 40));
      expect(_at(r.document, line.to), _near(40, 100));
    });

    test('a line of a mock-up is a line', () {
      final r = _import(
        _v('a', 'shape=mxgraph.mockup.markup.line;', 0, 0, 80, 20),
      );
      final line = r.document.all<ConnectorNode>().single;
      expect(
        (_at(r.document, line.from), _at(r.document, line.to)),
        (const Vec2(0, 10), const Vec2(80, 10)),
      );
    });
  });
}
