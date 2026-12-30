import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_io/src/drawio/drawio_aws.dart';
import 'package:test/test.dart';

import 'support.dart';

String _cells(String cells) =>
    '<mxGraphModel><root><mxCell id="0"/><mxCell id="1" parent="0"/>'
    '$cells</root></mxGraphModel>';

String _vertex(String id, String style, {String value = '', int x = 0}) =>
    '<mxCell id="$id" value="$value" style="$style" vertex="1" parent="1">'
    '<mxGeometry x="$x" y="0" width="60" height="60" as="geometry"/></mxCell>';

Vec2 _at(Document doc, Endpoint e) {
  final bound = e as BoundEndpoint;
  final node = doc.node(bound.node)! as ShapeNode;
  final a = bound.anchor as FixedAnchor;
  return node.toPage.apply(Vec2(a.u * node.w, a.v * node.h));
}

void main() {
  group('AWS', () {
    ImportResult import({bool installed = false}) => importFixture(
      'aws.drawio',
      iconIds: awsIds,
      shapes: installed ? {...allMappedIds, ...awsIds} : null,
    );

    test('every icon keeps its place, its size and its name', () {
      final doc = import(installed: true).document;
      expect(
        {
          for (final n in doc.all<ShapeNode>())
            if (n.shape.startsWith('aws.') && !n.text.isEmpty)
              n.text.plainText: n.shape,
        },
        {
          'Users': 'aws.users',
          'Application Load Balancer':
              'aws.elasticLoadBalancingApplicationLoadBalancer',
          'NAT gateway': 'aws.vpcNATGateway',
          'Orders API': 'aws.elasticContainerService',
          'Orders': 'aws.rds',
          'Receipts': 'aws.simpleStorageService',
          'Send receipt': 'aws.lambda',
        },
      );
      final db = doc.shapeWithText('Orders');
      expect(db.h, closeTo(60 * 88 / 64, 1e-3));
      expect(db.x + db.w / 2, closeTo(160 + 40 + 30 + 320 + 30, 1e-3));
      expect(db.y, closeTo(40 + 50 + 240 + 40, 1e-3));
      expect(db.textVAlign, VAlign.top);
    });

    test('a long name stays on one line, with the icon in the middle', () {
      final doc = import().document;
      final alb = doc.shapeWithText('Application Load Balancer');
      expect(alb.w, greaterThan(150));
      expect(alb.x + alb.w / 2, closeTo(160 + 40 + 30 + 60 + 30, 1e-3));
      expect(alb.h, closeTo(82.5, 1e-3), reason: 'the icon keeps its size');
    });

    test('frames are containers that hold what they held', () {
      final doc = import().document;
      final cloud = doc.shapeWithText('AWS Cloud');
      final vpc = doc.shapeWithText('VPC');
      final public = doc.shapeWithText('Public subnet');
      for (final n in [cloud, vpc, public]) {
        expect(n.shape, 'net.zone');
        expect(n.textAlign, HAlign.left);
        expect(n.textVAlign, VAlign.top);
        expect(n.textPadding, awsFramePadding, reason: 'off the border');
      }
      expect(vpc.parent, cloud.id);
      expect(public.parent, vpc.id);
      expect(doc.shapeWithText('NAT gateway').parent, public.id);
      expect(doc.shapeWithText('Receipts').parent, cloud.id);
      expect(vpc.stroke.color, ColorValue.fromJson('#8C4FFF'));
      expect(public.fill, SolidFill(ColorValue.fromJson('#F2F6E8')!));
    });

    test('the icon of a frame sits in its corner', () {
      final doc = import().document;
      String? cornerOf(String title) {
        final frame = doc.shapeWithText(title);
        final icons = [
          for (final n in doc.childrenOf(frame.id))
            if (n is ShapeNode && n.w == 25) n,
        ];
        expect(icons, hasLength(1), reason: title);
        expect(icons.single.x + 25, closeTo(frame.x + frame.w, 1e-6));
        expect(icons.single.y, frame.y);
        return icons.single.shape;
      }

      expect(cornerOf('AWS Cloud'), 'aws.cloudLogo');
      expect(cornerOf('VPC'), 'aws.virtualPrivateCloudVPC');
      expect(cornerOf('Public subnet'), 'aws.publicSubnet');
      expect(cornerOf('Private subnet'), 'aws.privateSubnet');
    });

    test('a connector ends where it did on the artwork', () {
      final doc = import().document;
      final link = doc.all<ConnectorNode>().firstWhere(
        (n) =>
            n.from is BoundEndpoint &&
            (n.from as BoundEndpoint).node ==
                doc.shapeWithText('Orders API').id,
      );
      expect(_at(doc, link.from).x, closeTo(350, 0.05));
      expect(_at(doc, link.from).y, closeTo(400, 0.05));
      expect(_at(doc, link.to).x, closeTo(550, 0.05));
      expect(_at(doc, link.to).y, closeTo(400, 0.05));
    });

    test('without the library, the icons wait and the report says so', () {
      final missing = warningsOf(import(), ImportWarningKind.missingIcons);
      expect(missing.single.detail, 'aws');
      expect(missing.single.count, 7 + 4);
      expect(
        warningsOf(import(installed: true), ImportWarningKind.missingIcons),
        isEmpty,
      );
      expect(
        import().document.toNodeList(),
        import(installed: true).document.toNodeList(),
      );
    });

    test('an icon the library lacks is a box with its name', () {
      final result = import();
      final gone = result.document.shapeWithText('Worklink');
      expect(gone.shape, 'basic.rect');
      expect(originalOf(gone), contains('mxgraph.aws4.worklink'));
      expect(
        hasWarning(
          result,
          ImportWarningKind.unknownShape,
          'mxgraph.aws4.worklink',
        ),
        isTrue,
      );
      expect(
        warningsOf(result, ImportWarningKind.unknownShape),
        hasLength(1),
        reason: 'and it is the only one',
      );
    });

    test('a product icon keeps the box that already holds its name', () {
      final doc = importXml(
        _cells(
          _vertex(
            'p',
            'shape=mxgraph.aws4.productIcon;prIcon=mxgraph.aws4.s3;html=1;',
            value: 'Files',
          ),
        ),
        iconIds: awsIds,
      ).document;
      final p = doc.shapeWithText('Files');
      expect(p.shape, 'aws.simpleStorageService');
      expect((p.w, p.h), (60, 60));
    });

    test('a turned icon stays where it was', () {
      final doc = importXml(
        _cells(
          _vertex(
            't',
            'shape=mxgraph.aws4.resourceIcon;resIcon=mxgraph.aws4.lambda;'
                'rotation=90;',
          ),
        ),
        iconIds: awsIds,
      ).document;
      final t = doc.all<ShapeNode>().single;
      expect(t.rotation, 90);
      final middle = t.toPage.apply(Vec2(t.w / 2, 30));
      expect(middle.x, closeTo(30, 1e-3));
      expect(middle.y, closeTo(30, 1e-3));
    });
  });

  group('AWS names', () {
    final names = AwsIconNames(awsIds);

    test('every id the table leads to exists', () {
      expect(awsRenamedIds.difference(awsIds), isEmpty);
    });

    const expected = {
      'lambda': 'aws.lambda',
      'lambda_function': 'aws.lambdaLambdaFunction',
      'ec2': 'aws.ec2',
      'instance2': 'aws.ec2Instance',
      'api_gateway': 'aws.apiGateway',
      'cloudfront': 'aws.cloudfront',
      'route_53': 'aws.route53',
      'cloudwatch_2': 'aws.cloudwatch',
      'certificate_manager_3': 'aws.certificateManager',
      'internet_gateway': 'aws.vpcInternetGateway',
      'application_load_balancer':
          'aws.elasticLoadBalancingApplicationLoadBalancer',
      'bucket_with_objects': 'aws.simpleStorageServiceBucketWithObjects',
      'container_2': 'aws.elasticContainerServiceContainer2',
      'managed_streaming_for_kafka': 'aws.managedStreamingForApacheKafka',
      'elastic_file_system': 'aws.efs',
      'table': 'aws.dynamodbTable',
      'traditional_server': 'aws.server',
    };
    for (final MapEntry(key: name, value: id) in expected.entries) {
      test(name, () => expect(names.find(name), id));
    }

    test('a name several icons end with, or none, is not guessed', () {
      expect(names.find('gateway'), isNull);
      expect(names.find('codestar'), isNull);
      expect(names.find(''), isNull);
    });
  });

  group('C4', () {
    late ImportResult result;
    late Document doc;
    setUpAll(() {
      result = importFixture('c4.drawio');
      doc = result.document;
    });

    ShapeNode named(String name) => doc.all<ShapeNode>().singleWhere(
      (n) => n.text.plainText.startsWith(name),
    );

    test('each element is the shape of what it is', () {
      expect(named('Customer\n').shape, 'c4.person');
      expect(named('Online shop').shape, 'c4.boundary');
      expect(named('Web shop').shape, 'c4.container');
      expect(named('Orders API').shape, 'c4.container');
      expect(named('Orders\n').shape, 'c4.database');
      expect(named('Prices').shape, 'c4.component');
      expect(named('Payments').shape, 'c4.externalSystem');
      expect(named('Customer care').shape, 'c4.system');
      expect(warningsOf(result, ImportWarningKind.unknownShape), isEmpty);
      expect(
        doc.all<ShapeNode>().where((n) => n.shape.startsWith('basic.')),
        isEmpty,
      );
    });

    test('labels are written with the properties they name', () {
      expect(
        named('Orders API').text.plainText,
        'Orders API\n[Container: Dart]\n\nTakes the orders.',
      );
      final texts = [
        for (final n in doc.all<ConnectorNode>()) n.text.plainText,
      ];
      expect(texts, contains('Sends orders to\n[JSON]'));
      for (final n in doc.all<ShapeNode>()) {
        expect(n.text.plainText, isNot(contains('%')));
      }
    });

    test('the browser window is reported as different', () {
      expect(
        warningsOf(
          result,
          ImportWarningKind.approximatedShape,
        ).map((w) => w.detail),
        ['mxgraph.c4.webBrowserContainer2'],
      );
    });
  });

  test(
    'placeholders: the nearest cell that has the property, or as written',
    () {
      final doc = importXml(
        '<mxfile><diagram name="Plan"><mxGraphModel><root>'
        '<object id="0" owner="Ops" team="Core"><mxCell/></object>'
        '<mxCell id="1" parent="0"/>'
        '<object id="a" label="%owner% %team% %page% %nobody% 100%" '
        'placeholders="1" owner="Ana"><mxCell style="" vertex="1" parent="1">'
        '<mxGeometry width="80" height="40" as="geometry"/></mxCell></object>'
        '<object id="b" label="%owner%" owner="Ana"><mxCell style="" vertex="1" '
        'parent="1"><mxGeometry width="80" height="40" as="geometry"/></mxCell>'
        '</object></root></mxGraphModel></diagram></mxfile>',
      ).document;
      expect(doc.all<ShapeNode>().map((n) => n.text.plainText), [
        'Ana Core Plan %nobody% 100%',
        '%owner%',
      ]);
    },
  );

  group('entity tables', () {
    late ImportResult result;
    late Document doc;
    setUpAll(() {
      result = importFixture('erd.drawio');
      doc = result.document;
    });

    ShapeNode entity(String name) => doc.all<ShapeNode>().singleWhere(
      (n) => n.shape == 'er.entity' && n.text.plainText.startsWith('$name\n'),
    );

    test('a titled table is one entity with a line per row', () {
      expect(
        doc.all<ShapeNode>().where((n) => n.shape == 'er.entity'),
        hasLength(3),
      );
      expect(
        entity('Customer').text.plainText,
        'Customer\n---\nPK id\n---\nname\nemail',
      );
      expect(
        entity('Order').text.plainText,
        'Order\n---\nPK id uuid\n---\nFK customer_id uuid\nplaced_at date\n'
        'total numeric',
      );
      expect(result.warnings, isEmpty);
    });

    test('every row starts at the left, under a centred title', () {
      for (final name in ['Customer', 'Order', 'Order line']) {
        expect(entity(name).textAlign, HAlign.left, reason: name);
      }
    });

    test('it keeps its place, its width and its colour', () {
      final c = entity('Customer');
      expect((c.x, c.y, c.w), (40, 40, 180));
      expect(c.fill, SolidFill(ColorValue.fromJson('#DAE8FC')!));
      final key = c.text.runs.firstWhere((r) => r.text == 'id');
      expect(key.underline, isTrue);
    });

    test('a connector bound to a row ends at the line of that row', () {
      final link = doc.connectorWithText('places');
      expect(link.startMarker, Marker.crowOne);
      expect(link.endMarker, Marker.crowZeroOrMany);
      final from = entity('Customer'), to = entity('Order');
      expect((link.from as BoundEndpoint).node, from.id);
      expect((link.to as BoundEndpoint).node, to.id);
      final a = _at(doc, link.from), b = _at(doc, link.to);
      expect(a.x, closeTo(from.x + from.w, 0.05));
      expect(b.x, closeTo(to.x, 0.05));

      double lineOf(ShapeNode n, String text) {
        final layout = const FakeTextMeasurer().layout(
          TextLayoutRequest(
            text: n.text,
            style: n.textStyle,
            maxWidth: n.w - 2 * n.textPadding,
          ),
        );
        final line = layout.lines.firstWhere(
          (l) => l.runs.map((r) => r.text).join() == text,
        );
        return n.y + n.textPadding + line.top + line.height / 2;
      }

      expect(a.y, closeTo(lineOf(from, 'PK id'), 0.1));
      expect(b.y, closeTo(lineOf(to, 'FK customer_id uuid'), 0.1));
    });

    test('the text fills the box it is given', () {
      for (final name in ['Customer', 'Order', 'Order line']) {
        final n = entity(name);
        final layout = const FakeTextMeasurer().layout(
          TextLayoutRequest(
            text: n.text,
            style: n.textStyle,
            maxWidth: n.w - 2 * n.textPadding,
          ),
        );
        expect(n.h, closeTo(layout.height + 2 * n.textPadding, 0.01));
      }
    });

    test('an exact end of a row keeps its side', () {
      final link = doc.all<ConnectorNode>().singleWhere(
        (n) => n.text.plainText == 'holds',
      );
      final from = entity('Order line');
      expect(_at(doc, link.from).x, closeTo(from.x + from.w, 0.05));
    });

    test('a grid without a title stays a grid of cells', () {
      final cells = [
        for (final n in doc.all<ShapeNode>())
          if (RegExp(r'^[A-D][12]$').hasMatch(n.text.plainText)) n,
      ];
      expect(cells, hasLength(8));
      final d2 = doc.shapeWithText('D2');
      expect(d2.shape, 'basic.rect');
      expect((d2.x, d2.y, d2.w, d2.h), (40 + 180, 300 + 40, 60, 40));
      expect(d2.stroke.isVisible, isTrue, reason: 'the lines of the table');
      expect({for (final c in cells) c.parent}, hasLength(1));
    });

    test('without the entity shape in the registry, nothing is lost', () {
      final plain = importFixture(
        'erd.drawio',
        shapes: allMappedIds.difference({'er.entity'}),
      );
      expect(plain.document.shapeWithText('customer_id').shape, 'basic.rect');
    });
  });
}
