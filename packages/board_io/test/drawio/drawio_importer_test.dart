import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:test/test.dart';

import 'support.dart';

Matcher _at(double x, double y) => isA<Vec2>()
    .having((p) => p.x, 'x', closeTo(x, 1e-6))
    .having((p) => p.y, 'y', closeTo(y, 1e-6));

void _box(BoxedNode n, double x, double y, double w, double h) {
  expect(n.x, closeTo(x, 1e-6), reason: 'x');
  expect(n.y, closeTo(y, 1e-6), reason: 'y');
  expect(n.w, closeTo(w, 1e-6), reason: 'w');
  expect(n.h, closeTo(h, 1e-6), reason: 'h');
}

ColorValue _hex(String hex) => ColorValue.fromJson(hex)!;

void main() {
  group('basic.drawio', () {
    late ImportResult result;
    late Document doc;
    setUpAll(() {
      result = importFixture('basic.drawio');
      doc = result.document;
    });

    test('profile, pages and page look', () {
      expect(doc.root.profile, BoardProfile.diagram);
      expect(doc.pages.map((p) => p.name), ['Overview', 'Details']);
      final one = doc.pages[0];
      expect(one.background, _hex('#FFF8E7'));
      expect(one.grid, GridKind.lines);
      expect(one.gridSize, 10);
      expect(one.snap, isTrue);
      final two = doc.pages[1];
      expect(two.background, isNull);
      expect(two.grid, GridKind.none);
      expect(two.snap, isFalse);
    });

    test('a vertex keeps its box and its style', () {
      final start = doc.shapeWithText('Start');
      expect(start.shape, 'basic.rect');
      _box(start, 40, 60, 120, 60);
      expect(start.fill, SolidFill(_hex('#DAE8FC')));
      expect(start.stroke.color, _hex('#6C8EBF'));
      expect(start.stroke.width, 2);
      expect(start.stroke.dash, Dash.solid);
      expect(start.textStyle.fontSize, 14);
      expect(start.textStyle.color, _hex('#333333'));
      expect(start.textStyle.bold, isTrue);
    });

    test('an HTML label becomes styled runs', () {
      final check = doc.shapeWithText('Bold and italic\nline & two');
      expect(check.shape, 'basic.roundRect');
      final runs = check.text.runs;
      expect(runs.first.text, 'Bold');
      expect(runs.first.bold, isTrue);
      final italic = runs.singleWhere((r) => r.text == 'italic');
      expect(italic.italic, isTrue);
      expect(italic.bold, isNull);
    });

    test('dashes, opacity, rotation and flips', () {
      final done = doc.shapeWithText('Done');
      expect(done.shape, 'basic.ellipse');
      expect(done.stroke.dash, Dash.dashed);
      expect(done.opacity, closeTo(0.5, 1e-9));
      final turned = doc.shapeWithText('Turned');
      expect(turned.rotation, 30);
      expect(turned.flipH, isTrue);
      expect(turned.flipV, isFalse);
      _box(turned, 600, 400, 100, 40);
    });

    test('a connector binds both ends at the constraint points', () {
      final start = doc.shapeWithText('Start');
      final check = doc.shapeWithText('Bold and italic\nline & two');
      final e1 = doc.all<ConnectorNode>().singleWhere(
        (c) => c.textStart.plainText == 'go',
      );
      expect(e1.text.isEmpty, isTrue);
      expect(
        e1.from,
        isA<BoundEndpoint>()
            .having((e) => e.node, 'node', start.id)
            .having((e) => e.anchor, 'anchor', const FixedAnchor(1, 0.5)),
      );
      expect(
        e1.to,
        isA<BoundEndpoint>()
            .having((e) => e.node, 'node', check.id)
            .having((e) => e.anchor, 'anchor', const FixedAnchor(0, 0.5)),
      );
      expect(e1.route, RouteKind.elbow);
      expect(e1.endMarker, Marker.triangle);
      expect(e1.startMarker, Marker.none);
    });

    test('rounded edges get half the arc size as corner', () {
      final e1 = doc.all<ConnectorNode>().singleWhere(
        (c) => c.textStart.plainText == 'go',
      );
      expect(e1.corner, 10, reason: 'default arcSize 20');
      final e2 = doc.connectorWithText('next');
      expect(e2.corner, 15, reason: 'arcSize 30');
      final e3 = doc.all<ConnectorNode>().singleWhere(
        (c) => c.from is FreeEndpoint,
      );
      expect(e3.corner, 0, reason: 'not rounded');
      expect(e3.props.toJson().containsKey(K.corner), isFalse);
    });

    test('waypoints, auto anchors and the default arrow', () {
      final e2 = doc.connectorWithText('next');
      expect(e2.points, [_at(400, 90), _at(400, 160), _at(480, 160)]);
      expect(
        e2.from,
        isA<BoundEndpoint>().having(
          (e) => e.anchor,
          'anchor',
          const AutoAnchor(),
        ),
      );
      expect(e2.endMarker, Marker.arrow);
    });

    test('a free edge: dash-dot, open oval start, curve', () {
      final e3 = doc.all<ConnectorNode>().singleWhere(
        (c) => c.from is FreeEndpoint,
      );
      expect((e3.from as FreeEndpoint).point, _at(40, 300));
      expect((e3.to as FreeEndpoint).point, _at(240, 300));
      expect(e3.stroke.dash, Dash.dashDot);
      expect(e3.startMarker, Marker.circleOpen);
      expect(e3.endMarker, Marker.arrowOpen);
      expect(e3.route, RouteKind.curve);
    });

    test('an unknown shape is a rectangle that keeps its style', () {
      final lambda = doc.shapeWithText('Lambda');
      expect(lambda.shape, 'basic.rect');
      expect(originalOf(lambda), contains('mxgraph.aws4.lambda'));
      expect(lambda.fill, SolidFill(_hex('#FF9900')));
    });

    test('wrapper properties, safe links and dropped links', () {
      final docs = doc.shapeWithText('Docs');
      expect(docs.link, 'https://example.com/docs');
      expect(docs.data, containsPair('owner', 'team-a'));
      final bad = doc.shapeWithText('Bad');
      expect(bad.link, isNull);
    });

    test('layers keep their name, visibility and lock', () {
      final layers = doc.childrenOf(doc.pages[1].id).cast<LayerNode>();
      expect(layers.map((l) => l.name), ['Background', 'Notes']);
      expect(layers.first.hidden, isFalse);
      expect(layers.last.hidden, isTrue);
      expect(layers.last.locked, isTrue);
      final b = doc.shapeWithText('On layer two', page: 1);
      expect(b.parent, layers.last.id);
      expect(b.shape, 'basic.text');
      expect(b.fill, const NoFill());
      expect(b.stroke.color, isNull);
    });

    test('the report lists exactly what was approximated', () {
      expect(
        {for (final w in result.warnings) (w.kind, w.detail, w.page)},
        {
          (ImportWarningKind.unknownShape, 'mxgraph.aws4.lambda', 'Overview'),
          (ImportWarningKind.droppedLink, 'javascript:alert(1)', 'Overview'),
          (ImportWarningKind.hiddenContent, '', 'Details'),
        },
      );
      expect(
        warningsOf(result, ImportWarningKind.unknownShape).single.cellIds,
        ['lambda'],
      );
    });

    test('no embedded pictures, no assets', () {
      expect(result.assets, isEmpty);
    });
  });

  group('groups.drawio', () {
    late ImportResult result;
    late Document doc;
    setUpAll(() {
      result = importFixture('groups.drawio');
      doc = result.document;
    });

    test('nested groups become groups with absolute children', () {
      final a = doc.shapeWithText('A');
      _box(a, 110, 110, 50, 40);
      final g1 = doc.node(a.parent!)! as GroupNode;
      final b = doc.shapeWithText('B');
      _box(b, 180, 170, 40, 40);
      final g2 = doc.node(b.parent!)! as GroupNode;
      expect(g2.parent, g1.id);
    });

    test('relative geometry is a fraction of the parent plus an offset', () {
      final a = doc.shapeWithText('A');
      final port = doc.all<ShapeNode>().singleWhere((s) => s.parent == a.id);
      expect(port.shape, 'basic.ellipse');
      _box(port, 125, 145, 20, 10);
    });

    test('an empty group leaves nothing', () {
      expect(doc.all<GroupNode>(), hasLength(2));
    });

    test('a swimlane becomes a container with its title in a strip', () {
      final title = doc.shapeWithText('Lane');
      final lane = doc.node(title.parent!)! as ShapeNode;
      expect(lane.shape, 'net.zone');
      expect(lane.fill, SolidFill(_hex('#FFFFFF')));
      expect(lane.params['r'], 0, reason: 'sharp corners');
      expect(title.fill, SolidFill(_hex('#F5F5F5')));
      expect((title.x, title.y, title.w), (lane.x, lane.y, lane.w));
      expect(title.h, lessThan(lane.h));
      final c = doc.shapeWithText('C');
      expect(c.parent, lane.id);
      _box(c, 420, 140, 80, 40);
    });

    test('a UML class drawn as a swimlane becomes one class shape', () {
      final cls = doc.all<ShapeNode>().singleWhere(
        (s) => s.shape == 'uml.class',
      );
      expect(
        cls.text.plainText,
        'Person\n---\n+ name: String\n---\n+ greet(): void',
      );
      _box(cls, 700, 100, 160, 120);
      final greet = cls.text.runs.singleWhere(
        (r) => r.text == '+ greet(): void',
      );
      expect(greet.italic, isTrue);
      expect(doc.all<ShapeNode>().where((s) => s.parent == cls.id), isEmpty);
    });

    test('an end bound to a class row binds to the class at that row', () {
      final cls = doc.all<ShapeNode>().singleWhere(
        (s) => s.shape == 'uml.class',
      );
      final c = doc.shapeWithText('C');
      final toRow = doc.all<ConnectorNode>().singleWhere(
        (e) => e.endMarker == Marker.crowMany,
      );
      expect(toRow.startMarker, Marker.bar);
      expect((toRow.from as BoundEndpoint).node, c.id);
      final to = toRow.to as BoundEndpoint;
      expect(to.node, cls.id);
      final anchor = to.anchor as FixedAnchor;
      expect(anchor.u, closeTo(1, 1e-4));
      expect(anchor.v, closeTo(39 / 120, 1e-4));
    });

    test('ends on a group or a missing cell are left free and reported', () {
      final c = doc.shapeWithText('C');
      final b = doc.shapeWithText('B');
      final edges = doc.all<ConnectorNode>();
      final toGroup = edges.singleWhere(
        (e) =>
            e.to is BoundEndpoint &&
            (e.to as BoundEndpoint).node == c.id &&
            e.from is FreeEndpoint,
      );
      expect((toGroup.from as FreeEndpoint).point, _at(220, 190));
      final toNothing = edges.singleWhere(
        (e) =>
            e.from is BoundEndpoint &&
            (e.from as BoundEndpoint).node == b.id &&
            e.to is FreeEndpoint,
      );
      expect((toNothing.to as FreeEndpoint).point, _at(900, 400));
      expect(
        hasWarning(result, ImportWarningKind.unresolvedEndpoint, 'group'),
        isTrue,
      );
      expect(
        hasWarning(result, ImportWarningKind.unresolvedEndpoint, 'missing'),
        isTrue,
      );
    });

    test('an edge inside a group has absolute waypoints', () {
      final inner = doc.all<ConnectorNode>().singleWhere(
        (e) => e.endMarker == Marker.none,
      );
      expect(doc.node(inner.parent!), isA<GroupNode>());
      expect(inner.points, [_at(130, 200)]);
    });

    test('the report', () {
      expect(
        {for (final w in result.warnings) (w.kind, w.detail)},
        {
          (ImportWarningKind.unresolvedEndpoint, 'group'),
          (ImportWarningKind.unresolvedEndpoint, 'missing'),
        },
      );
    });

    test('without a class definition the swimlane keeps its rows', () {
      final r = importFixture(
        'groups.drawio',
        shapes: {...allMappedIds}..remove('uml.class'),
      );
      final title = r.document.shapeWithText('Person');
      final person = r.document.node(title.parent!)! as ShapeNode;
      expect(person.shape, 'net.zone');
      final rows = r.document
          .all<Node>()
          .where((n) => n.parent == person.id && n.id != title.id)
          .toList();
      expect(rows, hasLength(3));
    });
  });

  group('shapes.drawio', () {
    late ImportResult result;
    late Document doc;
    setUpAll(() {
      result = importFixture('shapes.drawio');
      doc = result.document;
    });

    const expected = {
      'rectangle': 'basic.rect',
      'rounded': 'basic.roundRect',
      'ellipse': 'basic.ellipse',
      'rhombus': 'basic.diamond',
      'hexagon': 'basic.hexagon',
      'parallelogram': 'basic.parallelogram',
      'trapezoid': 'basic.trapezoid',
      'cylinder': 'basic.cylinder',
      'cylinder3': 'basic.cylinder',
      'cloud': 'basic.cloud',
      'step': 'basic.chevron',
      'process': 'flow.predefinedProcess',
      'document': 'flow.document',
      'note': 'uml.note',
      'card': 'flow.card',
      'callout': 'basic.callout',
      'text': 'basic.text',
      'umlActor': 'uml.actor',
      'umlLifeline': 'uml.lifeline',
      'umlFrame': 'uml.frame',
      'component': 'uml.component',
      'folder': 'uml.package',
      'cube': 'basic.cube',
      'dataStorage': 'flow.storedData',
      'internalStorage': 'flow.internalStorage',
      'delay': 'flow.delay',
      'display': 'flow.display',
      'manualInput': 'flow.manualInput',
      'offPageConnector': 'flow.offPage',
      'orEllipse': 'flow.or',
      'sumEllipse': 'flow.summing',
      'flowchart.process': 'flow.process',
      'flowchart.decision': 'flow.decision',
      'flowchart.terminator': 'flow.terminator',
      'flowchart.data': 'flow.data',
      'flowchart.document': 'flow.document',
      'flowchart.database': 'flow.database',
      'flowchart.predefined_process': 'flow.predefinedProcess',
    };

    test('every mapped shape lands on its id', () {
      for (final MapEntry(key: label, value: id) in expected.entries) {
        expect(doc.shapeWithText(label).shape, id, reason: label);
      }
    });

    test('a label in the middle of a symbol is a box of its own there', () {
      final label = doc.shapeWithText('actor');
      final actor = doc.node(label.parent!)! as ShapeNode;
      expect((label.shape, actor.shape), ('basic.text', 'net.user'));
    });

    test('a triangle pointing east is ours turned a quarter', () {
      final triangle = doc.all<ShapeNode>().singleWhere(
        (s) => s.shape == 'basic.triangle',
      );
      expect(triangle.rotation, 90);
      _box(triangle, 620, 20, 60, 100);
    });

    test('every arrow type', () {
      const arrows = {
        'none': Marker.none,
        'classic': Marker.arrow,
        'block': Marker.triangle,
        'open': Marker.arrowOpen,
        'oval': Marker.circle,
        'diamond': Marker.diamond,
        'dash': Marker.slash,
        'ERone': Marker.bar,
        'ERmany': Marker.crowMany,
        'ERoneToMany': Marker.crowOneOrMany,
        'ERzeroToOne': Marker.crowZeroOrOne,
        'ERzeroToMany': Marker.crowZeroOrMany,
      };
      for (final MapEntry(key: label, value: marker) in arrows.entries) {
        expect(doc.connectorWithText(label).endMarker, marker, reason: label);
      }
    });

    test('nothing is left to report', () {
      expect(result.warnings, isEmpty);
    });

    test('a mapped id the registry lacks falls back to a rectangle', () {
      final r = importFixture(
        'shapes.drawio',
        shapes: {...allMappedIds}..remove('basic.cloud'),
      );
      final cloud = r.document.shapeWithText('cloud');
      expect(cloud.shape, 'basic.rect');
      expect(originalOf(cloud), contains('shape=cloud'));
      expect(hasWarning(r, ImportWarningKind.unknownShape, 'cloud'), isTrue);
    });
  });

  group('compressed.drawio', () {
    test('a compressed page imports; a damaged one is empty and reported', () {
      final r = importFixture('compressed.drawio');
      final doc = r.document;
      expect(doc.pages.map((p) => p.name), ['Compressed', 'Broken']);
      final x = doc.shapeWithText('Café & té');
      expect(x.fill, SolidFill(_hex('#D5E8D4')));
      _box(x, 10, 20, 120, 60);
      final y = doc.shapeWithText('Second');
      expect(y.shape, 'basic.hexagon');
      final edge = doc.all<ConnectorNode>().single;
      expect((edge.from as BoundEndpoint).node, x.id);
      expect((edge.to as BoundEndpoint).node, y.id);
      expect(edge.endMarker, Marker.diamondOpen);
      expect(doc.pages[0].gridSize, 20);
      expect(doc.onPage(1).whereType<ShapeNode>(), isEmpty);
      expect(
        {for (final w in r.warnings) (w.kind, w.page)},
        {(ImportWarningKind.unreadablePage, 'Broken')},
      );
    });
  });

  group('determinism', () {
    for (final name in [
      'basic.drawio',
      'groups.drawio',
      'shapes.drawio',
      'compressed.drawio',
    ]) {
      test('$name imports to the same nodes every time', () {
        final a = importFixture(name).document.toNodeList();
        final b = importFixture(name).document.toNodeList();
        expect(
          [for (final n in a) n.toJson()],
          [for (final n in b) n.toJson()],
        );
      });
    }

    test('every number in the result is finite', () {
      for (final name in ['basic.drawio', 'groups.drawio', 'shapes.drawio']) {
        for (final n in importFixture(name).document.allNodes) {
          if (n is BoxedNode) {
            for (final v in [n.x, n.y, n.w, n.h, n.rotation]) {
              expect(v.isFinite, isTrue, reason: '${n.id} in $name');
            }
          }
        }
      }
    });
  });

  test('a connection point turns and mirrors with its shape', () {
    Vec2 at(String style) {
      final xml =
          '<mxGraphModel><root><mxCell id="0"/><mxCell id="1" parent="0"/>'
          '<mxCell id="a" parent="1" vertex="1" style="$style"><mxGeometry '
          'width="100" height="40" as="geometry"/></mxCell>'
          '<mxCell id="e" parent="1" edge="1" source="a" style="exitX=1;'
          'exitY=0.25;$style"><mxGeometry relative="1" as="geometry">'
          '<mxPoint x="300" y="300" as="targetPoint"/></mxGeometry></mxCell>'
          '</root></mxGraphModel>';
      final doc = importXml(xml).document;
      return (doc.all<ConnectorNode>().single.from as BoundEndpoint).fallback;
    }

    const fixed = 'exitPerimeter=0;';
    expect(at(fixed), const Vec2(100, 10));
    expect(at('$fixed;flipH=1'), const Vec2(0, 10));
    expect(at('$fixed;direction=south'), const Vec2(75, 40));
    expect(at('$fixed;direction=north'), const Vec2(25, 0));
    expect(at('$fixed;direction=west'), const Vec2(0, 30));
    expect(at('$fixed;direction=south;flipH=1'), const Vec2(25, 40));
    expect(
      at('$fixed;direction=north;flipH=1;anchorPointDirection=0'),
      const Vec2(100, 30),
    );
    expect(at('flipH=1'), const Vec2(100, 10));
  });
}
