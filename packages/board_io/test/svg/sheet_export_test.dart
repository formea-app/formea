import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_io/src/svg/draw_ops.dart';
import 'package:board_io/src/svg/draw_page.dart';
import 'package:test/test.dart';

import 'support.dart';

final String pdfId = 'a' * 64;

const NodeId _a4 = NodeId('a4');
const NodeId _wide = NodeId('wide');
const NodeId _canvas = NodeId('canvas');

Node _n(String id, String kind, Map<String, Object?> props) =>
    Node.decode(NodeId(id), kind, Props(props));

Document sheetsDocument() => Document.fromNodes([
  _n('root', NodeKind.doc, {K.profile: 'notebook'}),
  _n(
    'a4',
    NodeKind.page,
    PageNode.createProps(
      order: 'V',
      paperSize: const Vec2(595.28, 841.89),
      paper: 'dots',
      background: const ColorValue(0xFFFFF8E1),
    ),
  ),
  _n(
    'wide',
    NodeKind.page,
    PageNode.createProps(
      order: 'W',
      paperSize: const Vec2(842, 595),
      paper: 'dots',
      paperAsset: pdfId,
      paperAssetPage: 1,
    ),
  ),
  _n('canvas', NodeKind.page, PageNode.createProps(order: 'X')),
  _n('l1', NodeKind.layer, {K.parent: 'a4', K.order: 'V'}),
  _n('l2', NodeKind.layer, {K.parent: 'wide', K.order: 'V'}),
  _n('l3', NodeKind.layer, {K.parent: 'canvas', K.order: 'V'}),
  _n(
    's1',
    NodeKind.shape,
    ShapeNode.createProps(
      parent: const NodeId('l1'),
      order: 'V',
      x: 500,
      y: 100,
      w: 200,
      h: 80,
    ),
  ),
  _n(
    's2',
    NodeKind.shape,
    ShapeNode.createProps(
      parent: const NodeId('l3'),
      order: 'V',
      x: 10,
      y: 10,
      w: 100,
      h: 50,
    ),
  ),
]);

String _inspect(Uint8List pdf) {
  final raw = latin1.decode(pdf);
  final out = StringBuffer(raw);
  var from = 0;
  while (true) {
    final m = RegExp('stream\r?\n').firstMatch(raw.substring(from));
    if (m == null) break;
    final s = from + m.end;
    final e = raw.indexOf('endstream', s);
    if (e < 0) break;
    try {
      out
        ..write('\n')
        ..write(
          latin1.decode(const ZLibDecoder().decodeBytes(pdf.sublist(s, e))),
        );
    } on Object {}
    from = e + 9;
  }
  return out.toString();
}

final RegExp _image = RegExp(r'/Subtype\s*/Image');

List<List<double>> _mediaBoxes(String text) => [
  for (final m in RegExp(r'/MediaBox\s*\[([^\]]*)\]').allMatches(text))
    m.group(1)!.trim().split(RegExp(r'\s+')).map(double.parse).toList(),
];

void main() {
  final scene = sceneOf(sheetsDocument());
  final backdrops = {BackdropRef(pdfId, 1): tinyPng};

  group('display list', () {
    test('a sheet: its paper, its template, its content clipped', () {
      final p = buildDrawPage(scene, const ExportRegion(_a4));
      expect(p.area, const Rect2.fromLTWH(0, 0, 595.28, 841.89));
      expect(p.background, isNull);
      expect(p.clip, p.area);
      final first = p.paper.first as FillOp;
      expect(first.path.bounds, p.area);
      expect((first.paint as ArtColor).color, const ColorValue(0xFFFFF8E1));
      expect(p.paper.length, greaterThan(1));
      expect(p.paper.whereType<ImageOp>(), isEmpty);
      expect(p.nodes.map((n) => n.node.id), [const NodeId('s1')]);
    });

    test('a backdrop wins over the template, contained in the paper', () {
      final p = buildDrawPage(
        scene,
        const ExportRegion(_wide),
        backdrops: backdrops,
      );
      expect(p.paper, hasLength(2));
      final image = p.paper.last as ImageOp;
      expect(image.dst, const Rect2.fromLTWH(123.5, 0, 595, 595));
      expect(image.asset.mime, 'image/png');
      final plain = buildDrawPage(scene, const ExportRegion(_wide));
      expect(plain.paper, hasLength(1));
    });

    test('a canvas page and a selection on a sheet are unchanged', () {
      final c = buildDrawPage(scene, const ExportRegion(_canvas));
      expect(c.paper, isEmpty);
      expect(c.clip, isNull);
      expect(c.background, ColorValue.white);
      final sel = buildDrawPage(
        scene,
        const ExportRegion(_a4, only: [NodeId('s1')]),
      );
      expect(sel.paper, isEmpty);
      expect(sel.clip, isNull);
      expect(sel.area.right, greaterThan(595.28));
    });
  });

  group('SVG', () {
    test('a sheet is its paper, clipped', () {
      final svg = SvgExporter.export(scene, _a4);
      expect(svg, contains('width="595.28" height="841.89"'));
      expect(svg, contains('<clipPath id="board-clip'));
      expect(svg, contains('<g clip-path="url(#board-clip'));
      final again = SvgExporter.export(scene, _a4);
      expect(again, svg);
    });

    test('the backdrop is embedded when supplied', () {
      final svg = SvgExporter.export(scene, _wide, backdrops: backdrops);
      expect(svg, contains('data:image/png;base64,${base64.encode(tinyPng)}'));
      expect(SvgExporter.export(scene, _wide), isNot(contains('<image')));
    });

    test('a canvas page has no clip and no paper', () {
      final svg = SvgExporter.export(scene, _canvas);
      expect(svg, isNot(contains('clipPath')));
    });
  });

  group('PDF', () {
    test('one page per sheet at its own size, the backdrop embedded', () async {
      final pdf = await PdfExporter.export(scene, backdrops: backdrops);
      final text = _inspect(pdf);
      final boxes = _mediaBoxes(text);
      expect(boxes, hasLength(3));
      final sizes = [
        for (final b in boxes)
          '${(b[2] - b[0]).toStringAsFixed(2)}x'
              '${(b[3] - b[1]).toStringAsFixed(2)}',
      ];
      expect(sizes, containsAll(['595.28x841.89', '842.00x595.00']));
      expect(text, contains(_image));
      expect(await PdfExporter.export(scene, backdrops: backdrops), pdf);
    });

    test('without backdrops nothing is embedded', () async {
      final pdf = await PdfExporter.export(scene);
      expect(_inspect(pdf), isNot(contains(_image)));
    });
  });
}
