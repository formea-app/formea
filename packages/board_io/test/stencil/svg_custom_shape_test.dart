import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

Uint8List _svg(String body, {String view = '0 0 24 24'}) => Uint8List.fromList(
  utf8.encode(
    '<svg xmlns="http://www.w3.org/2000/svg" '
    'xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="$view">$body</svg>',
  ),
);

SvgShapeResult _convert(String body, {String view = '0 0 24 24'}) =>
    const SvgCustomShapeConverter().convert(
      _svg(body, view: view),
      name: 'Bolt',
    );

void main() {
  test('keeps only path geometry from a hostile file', () {
    final r = _convert(
      '<script>alert(1)</script>'
      '<foreignObject width="24" height="24"><div>hi</div></foreignObject>'
      '<image href="https://example.com/track.png" width="24" height="24"/>'
      '<use xlink:href="https://example.com/remote.svg#x"/>'
      '<text x="2" y="20">evil</text>'
      '<a href="javascript:alert(1)"><path d="M13 2 L3 14 H12 L11 22 L21 10 H12 Z" '
      'fill="#000" onclick="alert(1)"/></a>',
    );
    final spec = r.spec!;
    expect(r.dropped, isTrue);
    expect(spec.name, 'Bolt');
    expect(spec.parts, hasLength(1));
    final stored = utf8.decode(spec.encode());
    for (final banned in [
      'script',
      'alert',
      'http',
      'javascript',
      'evil',
      '<',
    ]) {
      expect(stored, isNot(contains(banned)), reason: banned);
    }
    expect(
      spec.parts.single.d,
      matches(RegExp(r'^[MmLlHhVvCcSsQqTtAaZz0-9eE.,+\-\s]+$')),
    );
  });

  test('colours decide how each path follows the node style', () {
    final spec = _convert(
      '<rect x="2" y="2" width="20" height="20" fill="white" stroke="black"/>'
      '<path d="M4 12 H20" fill="none" stroke="#333" stroke-width="2"/>'
      '<circle cx="12" cy="12" r="2" fill="#111"/>'
      '<circle cx="6" cy="6" r="1" fill="#eee"/>'
      '<path d="M1 1 H2" fill="none" stroke="none"/>',
    ).spec!;
    expect(spec.parts.map((p) => p.paint), [
      CustomPartPaint.body,
      CustomPartPaint.line,
      CustomPartPaint.solid,
      CustomPartPaint.fill,
    ]);
    expect(spec.width, 24);
    expect(spec.height, 24);
  });

  test('a file with nothing drawable is refused', () {
    expect(
      _convert('<text>Just words</text>').problem,
      SvgShapeProblem.noDrawing,
    );
    expect(
      const SvgCustomShapeConverter()
          .convert(Uint8List.fromList(utf8.encode('not svg at all')), name: 'x')
          .problem,
      SvgShapeProblem.unreadable,
    );
  });

  test('a file with too many parts is refused', () {
    final many = [
      for (var i = 0; i <= CustomShapeLimits.maxParts; i++)
        '<path d="M0 0 H${i % 20 + 1}" stroke="black"/>',
    ].join();
    expect(_convert(many).problem, SvgShapeProblem.tooLarge);
  });

  test('a document using a custom shape carries its drawing', () {
    final spec = _convert('<path d="M2 2 H22 V22 H2 Z" stroke="black"/>').spec!;
    final blob = AssetBlob.fromBytes(spec.encode(), mime: customShapeMime);
    final doc = Document.fromNodes([
      Node.decode(
        const NodeId('root'),
        NodeKind.doc,
        Props(const {K.title: 'D'}),
      ),
      Node.decode(
        const NodeId('p'),
        NodeKind.page,
        Props(const {K.order: 'V'}),
      ),
      Node.decode(
        const NodeId('l'),
        NodeKind.layer,
        Props(const {K.parent: 'p', K.order: 'V'}),
      ),
      Node.decode(
        const NodeId('s'),
        NodeKind.shape,
        Props({
          K.parent: 'l',
          K.order: 'V',
          K.shape: customShapeIdOf(blob.id),
          K.w: 64,
          K.h: 84,
        }),
      ),
    ]);
    expect(referencedAssetIds(doc), [blob.id]);
    final bytes = BoardCodec.encode(
      doc,
      assets: {blob.id: blob},
      modifiedAt: DateTime.utc(2026, 12, 14),
    );
    final back = BoardCodec.decode(bytes);
    final kept = back.assets[blob.id]!;
    expect(kept.mime, customShapeMime);
    expect(CustomShapeSpec.decode(kept.bytes).encode(), spec.encode());
  });
}
