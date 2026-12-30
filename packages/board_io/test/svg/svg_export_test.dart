library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/src/svg/draw_page.dart';
import 'package:board_io/src/svg/export_options.dart';
import 'package:board_io/src/svg/svg_exporter.dart';
import 'package:test/test.dart';
import 'package:xml/xml.dart';

import 'support.dart';

const NodeId _p1 = NodeId('p1');

List<String> _groupIds(XmlDocument svg) => [
  for (final g in svg.findAllElements('g')) ?g.getAttribute('data-id'),
];

XmlElement _group(XmlDocument svg, String id) =>
    svg.findAllElements('g').firstWhere((g) => g.getAttribute('data-id') == id);

String _export(
  SceneGeometry scene, {
  Rect2? area,
  Iterable<NodeId>? only,
  ExportMetadata metadata = ExportMetadata.none,
  List<ExportFont> fonts = const [],
  bool background = true,
}) => SvgExporter.export(
  scene,
  _p1,
  area: area,
  only: only,
  assets: goldenAssets,
  metadata: metadata,
  fonts: fonts,
  background: background,
);

void main() {
  group('structure', () {
    test('is well-formed XML with one <g data-id> per node in paint order', () {
      final scene = sceneOf(goldenDocument());
      final svg = XmlDocument.parse(_export(scene));
      final expected = [
        for (final id in scene.nodesInRect(_p1, scene.boundsOf(_p1))) id.value,
      ];
      expect(_groupIds(svg), expected);
      expect(expected, hasLength(greaterThan(30)));
      final root = svg.rootElement;
      expect(root.name.local, 'svg');
      expect(root.getAttribute('xmlns'), 'http://www.w3.org/2000/svg');
    });

    test('leaves out hidden nodes and nodes on hidden layers', () {
      final svg = _export(sceneOf(goldenDocument()));
      final ids = _groupIds(XmlDocument.parse(svg));
      expect(ids, isNot(contains('hiddenShape')));
      expect(ids, isNot(contains('onHiddenLayer')));
      expect(svg, isNot(contains('Hidden node')));
      expect(svg, isNot(contains('Hidden layer')));
    });

    test('every standard shape exports with finite numbers', () {
      final scene = sceneOf(everyShapeDocument());
      final svg = _export(scene);
      final doc = XmlDocument.parse(svg);
      final count = scene.document.allNodes.whereType<ShapeNode>().length;
      expect(_groupIds(doc), hasLength(count));
      expect(svg, isNot(contains('NaN')));
      expect(svg, isNot(contains('Infinity')));
      for (final g in doc.findAllElements('g')) {
        if (g.getAttribute('data-id') == null) continue;
        expect(
          g.descendantElements,
          isNotEmpty,
          reason: g.getAttribute('data-id'),
        );
      }
    });

    test('the viewBox is the content bounds plus the margin', () {
      final scene = sceneOf(goldenDocument());
      final root = XmlDocument.parse(_export(scene)).rootElement;
      final ids = scene.nodesInRect(_p1, scene.boundsOf(_p1));
      final b = scene.boundsOfAll(ids)!.inflate(24);
      final box = root.getAttribute('viewBox')!.split(' ').map(double.parse);
      expect(box.elementAt(0), closeTo(b.left, 1e-3));
      expect(box.elementAt(1), closeTo(b.top, 1e-3));
      expect(box.elementAt(2), closeTo(b.width, 1e-3));
      expect(box.elementAt(3), closeTo(b.height, 1e-3));
      expect(double.parse(root.getAttribute('width')!), closeTo(b.width, 1e-3));
    });

    test('an empty page is a blank 1 × 1 picture', () {
      final doc = Document.blank();
      final scene = sceneOf(doc);
      final svg = SvgExporter.export(scene, doc.pages.first.id);
      final root = XmlDocument.parse(svg).rootElement;
      expect(root.getAttribute('viewBox'), '0 0 1 1');
      expect(_groupIds(XmlDocument.parse(svg)), isEmpty);
    });

    test('a node that is not a page is refused', () {
      final scene = sceneOf(goldenDocument());
      expect(
        () => SvgExporter.export(scene, const NodeId('l1')),
        throwsArgumentError,
      );
    });
  });

  group('options', () {
    test('only exports the selection and sizes to it', () {
      final scene = sceneOf(goldenDocument());
      final svg = XmlDocument.parse(
        _export(scene, only: const [NodeId('sticky'), NodeId('image')]),
      );
      expect(_groupIds(svg), ['sticky', 'image']);
      final b = scene.boundsOfAll(const [NodeId('sticky'), NodeId('image')])!;
      final box = svg.rootElement.getAttribute('viewBox')!.split(' ');
      expect(double.parse(box[2]), closeTo(b.width + 48, 1e-3));
    });

    test('only with a container exports its descendants', () {
      final scene = sceneOf(goldenDocument());
      final svg = XmlDocument.parse(_export(scene, only: const [NodeId('l1')]));
      expect(_groupIds(svg), hasLength(greaterThan(30)));
    });

    test('area cuts the picture to the rectangle and keeps what overlaps', () {
      final scene = sceneOf(goldenDocument());
      const area = Rect2.fromLTWH(0, 0, 200, 120);
      final svg = XmlDocument.parse(_export(scene, area: area));
      expect(svg.rootElement.getAttribute('viewBox'), '0 0 200 120');
      final ids = _groupIds(svg);
      expect(ids, [for (final id in scene.nodesInRect(_p1, area)) id.value]);
      expect(ids, contains('libbasic'));
      expect(ids, isNot(contains('imageMissing')));
    });

    test('background false leaves the page colour out', () {
      final scene = sceneOf(goldenDocument());
      final rect = XmlDocument.parse(_export(scene)).findAllElements('rect');
      expect(rect.single.getAttribute('fill'), '#FAFAF7');
      final none = XmlDocument.parse(_export(scene, background: false));
      expect(none.findAllElements('rect'), isEmpty);
    });

    test('a saved viewport exports the area it shows', () {
      final doc = goldenDocument();
      final scene = sceneOf(doc);
      final viewport = Node.decode(
        const NodeId('view'),
        NodeKind.scene,
        Props(const {
          K.parent: 'p1',
          K.order: 'Z',
          K.x: 10,
          K.y: 10,
          K.w: 300,
          K.h: 200,
        }),
      );
      final withView = Document.fromNodes([...doc.allNodes, viewport]);
      final region = ExportRegion.scene(withView, const NodeId('view'));
      expect(region.page, _p1);
      expect(region.area, const Rect2.fromLTWH(10, 10, 300, 200));
      expect(
        () => ExportRegion.scene(withView, const NodeId('sticky')),
        throwsArgumentError,
      );
      scene.dispose();
    });

    test('fonts are embedded only for the families the text uses', () {
      final scene = sceneOf(goldenDocument());
      final inter = ExportFont(
        family: 'Inter',
        bytes: Uint8List.fromList([1, 2, 3]),
      );
      final caveat = ExportFont(
        family: 'Caveat',
        bytes: Uint8List.fromList([4, 5, 6]),
      );
      final svg = _export(scene, fonts: [inter, caveat]);
      XmlDocument.parse(svg);
      expect(svg, contains('@font-face{font-family:"Inter"'));
      expect(svg, contains(base64Encode([1, 2, 3])));
      expect(svg, isNot(contains('"Caveat"')));
    });
  });

  group('privacy', () {
    const secrets = [
      'Secret name',
      'secret-owner',
      'example.com/secret',
      'Secret alt text',
      'secret-file-name',
      'Confidential plan',
    ];

    test('by default no name, link, data, alt text or title is written', () {
      final svg = _export(sceneOf(goldenDocument()));
      for (final s in secrets) {
        expect(svg, isNot(contains(s)), reason: s);
      }
      expect(svg, isNot(contains('data-name')));
      expect(svg, isNot(contains('data-node-data')));
      expect(svg, isNot(contains('<a ')));
    });

    test('each metadata option adds only its own kind', () {
      final scene = sceneOf(goldenDocument());
      final names = _export(scene, metadata: const ExportMetadata(names: true));
      expect(names, contains('data-name="Secret name basic"'));
      expect(names, contains('aria-label="Secret alt text"'));
      expect(names, isNot(contains('secret-owner')));
      expect(names, isNot(contains('example.com')));

      final links = _export(scene, metadata: const ExportMetadata(links: true));
      final a = XmlDocument.parse(links).findAllElements('a').single;
      expect(a.getAttribute('xlink:href'), 'https://example.com/secret');
      expect((a.parent! as XmlElement).getAttribute('data-id'), 'libbasic');
      expect(links, isNot(contains('Secret name')));

      final data = _export(scene, metadata: const ExportMetadata(data: true));
      final g = _group(XmlDocument.parse(data), 'libbasic');
      expect(jsonDecode(g.getAttribute('data-node-data')!), {
        'owner': 'secret-owner',
      });
      expect(data, isNot(contains('Secret name')));

      for (final s in [names, links, data]) {
        expect(s, isNot(contains('Confidential plan')));
        expect(s, isNot(contains('secret-file-name')));
      }
    });
  });

  group('determinism', () {
    test('the same document gives the same bytes every time', () {
      final a = _export(sceneOf(goldenDocument()));
      final b = _export(sceneOf(goldenDocument()));
      expect(a, b);
    });

    test('ids of definitions are prefixed and sequential', () {
      final scene = sceneOf(goldenDocument());
      final svg = SvgExporter.export(
        scene,
        _p1,
        assets: goldenAssets,
        idPrefix: 'x',
      );
      final ids = [
        for (final e in XmlDocument.parse(svg).descendantElements)
          ?e.getAttribute('id'),
      ];
      expect(ids, isNotEmpty);
      expect(ids.every((id) => id.startsWith('x-')), isTrue);
      expect(ids.toSet(), hasLength(ids.length));
    });
  });

  group('content', () {
    late XmlDocument svg;
    late String text;
    setUpAll(() {
      text = _export(sceneOf(goldenDocument()));
      svg = XmlDocument.parse(text);
    });

    test('every dash style is written as its dash array', () {
      String? dashOf(String id) => _group(svg, id)
          .findAllElements('path')
          .map((p) => p.getAttribute('stroke-dasharray'))
          .firstWhere((d) => d != null, orElse: () => null);
      expect(dashOf('dashsolid'), isNull);
      expect(dashOf('dashdashed'), isNotNull);
      expect(dashOf('dashdotted'), isNotNull);
      expect(dashOf('dashdashDot')!.split(' '), hasLength(4));
    });

    test('every marker but none draws a head', () {
      final plain = _group(svg, 'markernone').findAllElements('path').length;
      for (final m in Marker.values) {
        if (m == Marker.none) continue;
        final n = _group(svg, 'marker${m.id}').findAllElements('path').length;
        expect(n, greaterThan(plain), reason: m.id);
      }
    });

    test('text is one <text> per laid-out line, never a run per glyph', () {
      final sticky = _group(svg, 'sticky');
      final lines = sticky.findAllElements('text').toList();
      expect(lines.length, greaterThan(1));
      for (final t in lines) {
        expect(t.getAttribute('y'), isNotNull);
        expect(t.getAttribute('xml:space'), 'preserve');
      }
      expect(
        sticky
            .findAllElements('g')
            .any((g) => g.getAttribute('clip-path') != null),
        isTrue,
      );
      expect(text, contains('&lt;escaped&gt; &amp;'));
    });

    test('turned text is drawn under its quarter-turn frame', () {
      final lane = _group(svg, 'turned');
      final t = lane.findAllElements('text').single;
      final framed = t.ancestorElements.firstWhere(
        (e) => RegExp(
          r'^matrix\(0 -?1 -?1 0 ',
        ).hasMatch(e.getAttribute('transform') ?? ''),
      );
      expect(framed, isNotNull);
      expect(t.innerText, 'Lane title');
    });

    test('rotated and flipped nodes are drawn under their transform', () {
      final rotated = _group(svg, 'rotated');
      final m = rotated.findElements('g').first.getAttribute('transform')!;
      expect(m, startsWith('matrix(0.866 0.5 -0.5 0.866'));
      expect(rotated.findElements('g').first.getAttribute('opacity'), isNull);
      expect(
        rotated
            .findAllElements('g')
            .any((g) => g.getAttribute('opacity') == '0.6'),
        isTrue,
      );
      final flipped = _group(svg, 'flipped');
      expect(
        flipped.findElements('g').first.getAttribute('transform'),
        startsWith('matrix(-1 0 0 -1'),
      );
    });

    test('images are embedded and a missing one is a placeholder', () {
      final image = _group(svg, 'image').findAllElements('image').single;
      expect(
        image.getAttribute('xlink:href'),
        'data:image/png;base64,${base64Encode(tinyPng)}',
      );
      expect(image.getAttribute('aria-label'), isNull);
      expect(
        _group(svg, 'imageCropped').findAllElements('image'),
        hasLength(1),
      );
      final missing = _group(svg, 'imageMissing');
      expect(missing.findAllElements('image'), isEmpty);
      expect(missing.findAllElements('path'), isNotEmpty);
    });

    test('stencil artwork brings its own gradients', () {
      final stencil = _group(svg, 'stencil');
      final fills = stencil
          .findAllElements('path')
          .map((p) => p.getAttribute('fill'))
          .whereType<String>()
          .toList();
      expect(fills.any((f) => f.startsWith('url(#')), isTrue);
      expect(svg.findAllElements('linearGradient'), isNotEmpty);
      expect(svg.findAllElements('radialGradient'), isNotEmpty);
      expect(
        stencil
            .findAllElements('path')
            .any((p) => p.getAttribute('fill-rule') == 'evenodd'),
        isTrue,
      );
    });

    test('ink is filled outlines; the highlighter multiplies', () {
      for (final b in InkBrush.values) {
        expect(_group(svg, 'ink${b.id}').findAllElements('path'), isNotEmpty);
      }
      expect(
        _group(svg, 'inkhighlighter')
            .findAllElements('g')
            .any((g) => (g.getAttribute('style') ?? '').contains('multiply')),
        isTrue,
      );
    });

    test('shadows use one shared blur filter', () {
      expect(svg.findAllElements('filter'), hasLength(1));
      expect(
        _group(
          svg,
          'libbasic',
        ).findAllElements('path').first.getAttribute('filter'),
        startsWith('url(#'),
      );
    });

    test('unknown kinds and unregistered shapes draw their placeholder', () {
      expect(_group(svg, 'table').findAllElements('path'), isNotEmpty);
      final pack = _group(svg, 'unregistered');
      expect(
        pack
            .findAllElements('path')
            .any((p) => p.getAttribute('stroke-dasharray') != null),
        isTrue,
      );
      expect(
        pack.findAllElements('text').map((t) => t.innerText).join(),
        contains('Pack'),
      );
    });

    test('a missing icon is a square with its name, and its text below', () {
      final doc = goldenDocument();
      final scene = sceneOf(doc);
      const id = NodeId('unregistered');
      ShapeNode node() => doc.nodeAs<ShapeNode>(id)!;
      expect(missingShapeBox(node(), scene).label, '', reason: 'too narrow');
      doc.apply(
        Transaction([
          UpdateOp(id, {K.w: 120, K.h: 120}),
        ]),
      );
      final (:box, :label, :centred) = missingShapeBox(node(), scene);
      expect((label, centred), ('Missing', true));
      expect(
        box.width,
        closeTo(box.height, 1e-6),
        reason: 'the place of the artwork',
      );
      final texts = [
        for (final t in _group(
          XmlDocument.parse(_export(scene)),
          'unregistered',
        ).findAllElements('text'))
          t.innerText,
      ];
      expect(texts.join(' '), contains('Missing'));
      expect(texts.join(' '), contains('Pack'));
      expect(
        scene.textLayout(node())!.localBox.top,
        greaterThanOrEqualTo(box.bottom),
      );
    });
  });
}
