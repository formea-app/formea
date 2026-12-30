library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_io/src/drawio/drawio_original.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

final ShapeRegistry _shapes = StandardShapes.registry();

SceneGeometry _scene(Document doc) => SceneGeometry(
  doc,
  _shapes,
  textMeasurer: const FakeTextMeasurer(),
  router: const StandardConnectorRouter(),
);

String _cell(
  String id,
  String value,
  String style, {
  String parent = 'front',
  int x = 0,
  int y = 0,
  int w = 120,
  int h = 60,
}) =>
    '<mxCell id="$id" value="$value" style="$style" vertex="1" '
    'parent="$parent"><mxGeometry x="$x" y="$y" width="$w" height="$h" '
    'as="geometry"/></mxCell>';

String _wrapped(String id, String attributes, String style, {int y = 0}) =>
    '<UserObject id="$id" $attributes><mxCell style="$style" vertex="1" '
    'parent="front"><mxGeometry x="600" y="$y" width="120" height="60" '
    'as="geometry"/></mxCell></UserObject>';

String _picture(String word) =>
    'shape=image;image=data:image/svg+xml,'
    '${Uri.encodeComponent('<svg xmlns="http://www.w3.org/2000/svg" width="9" height="9"><desc>$word</desc><rect width="9" height="9"/></svg>')};';

const String _stack = 'swimlane;childLayout=stackLayout;startSize=26;';
const String _beside = 'shape=cylinder3;labelPosition=right;align=left;';

final String _diagram =
    '<mxfile host="app.diagrams.net"><diagram id="p1" name="wasPage">'
    '<mxGraphModel grid="1" gridSize="10"><root><UserObject id="0" label="" '
    'author="wasAuthor" team="kept"><mxCell/></UserObject>'
    '<mxCell id="front" value="wasLayer" parent="0"/>'
    '${_cell('box', 'wasBox', 'rounded=1;custom=1;')}'
    '${_cell('gone', 'wasGone', '', y: 100)}'
    '${_cell('beside', 'wasBeside', _beside, y: 200)}'
    '${_cell('beside2', 'wasDeletedLabel', _beside, y: 300)}'
    '${_cell('class', 'Client', _stack, x: 200)}'
    '${_cell('r1', '+ wasRow: int', 'text;', parent: 'class', y: 26, h: 26)}'
    '${_cell('r2', '+ kept: int', 'text;', parent: 'class', y: 52, h: 26)}'
    '${_cell('table', 'Orders', 'shape=table;startSize=30;', x: 200, y: 200)}'
    '${_cell('tr', '', 'shape=tableRow;', parent: 'table', y: 30, h: 30)}'
    '${_cell('td1', 'PK', 'shape=partialRectangle;', parent: 'tr', w: 30, h: 30)}'
    '${_cell('td2', 'wasColumn', 'shape=partialRectangle;', parent: 'tr', x: 30, w: 90, h: 30)}'
    '${_cell('lane', 'wasLane', 'swimlane;startSize=30;horizontal=0;', x: 200, y: 400, w: 300)}'
    '${_cell('image', 'wasUnder', _picture('wasPicture'), y: 400)}'
    '<mxCell id="line" value="wasLine" style="" edge="1" parent="front" '
    'source="box" target="class"><mxGeometry relative="1" as="geometry"/>'
    '</mxCell>'
    '<mxCell id="end" value="wasEnd" style="edgeLabel;" vertex="1" '
    'connectable="0" parent="line"><mxGeometry x="-0.8" relative="1" '
    'as="geometry"/></mxCell>'
    '${_wrapped('noted', 'label="Noted" link="https://example.com/wasLink" price="wasPrice" owner="kept"', '')}'
    '${_wrapped('filled', 'placeholders="1" label="%system%" system="wasFilled"', '', y: 100)}'
    '${_wrapped('signed', 'placeholders="1" label="By %author%"', '', y: 200)}'
    '${_cell('twin', 'wasTwin', '', y: 500)}'
    '</root></mxGraphModel></diagram></mxfile>';

const List<String> _words = [
  'wasPage',
  'wasLayer',
  'wasBox',
  'wasGone',
  'wasBeside',
  'wasDeletedLabel',
  'wasRow',
  'wasColumn',
  'wasLane',
  'wasPicture',
  'wasLine',
  'wasEnd',
  'wasLink',
  'wasPrice',
  'wasFilled',
  'wasTwin',
  'wasUnder',
  'wasAuthor',
];

Document _opened(Map<String, AssetBlob> assets) {
  final r = DrawioImporter.import(
    _diagram,
    shapes: _shapes,
    ids: SequentialIdGenerator(),
  );
  assets.addAll(r.assets);
  return r.document;
}

NodeId _of(Document doc, String cell) => doc
    .descendantsOf(NodeId.root)
    .firstWhere((n) => OriginalCell.of(n)?.id == cell)
    .id;

NodeId _label(Document doc, String cell) => doc
    .descendantsOf(NodeId.root)
    .firstWhere((n) => OriginalPart.of(n)?.cell == cell)
    .id;

void _edit(Document doc, Map<String, AssetBlob> assets) {
  final text = RichText.plain('New').toJson();
  final picture = Uint8List.fromList(utf8.encode('<svg/>'));
  final id = assetIdOf(picture);
  assets[id] = AssetBlob(id: id, mime: 'image/svg+xml', bytes: picture);
  final noted = doc.node(_of(doc, 'noted'))!;
  doc.apply(
    Transaction([
      UpdateOp(doc.pages.first.id, const {K.name: 'New'}),
      UpdateOp(_of(doc, 'front'), const {K.name: null}),
      UpdateOp(_of(doc, 'box'), {K.text: text}),
      DeleteOp(_of(doc, 'gone')),
      UpdateOp(_label(doc, 'beside'), {K.text: text}),
      DeleteOp(_label(doc, 'beside2')),
      UpdateOp(_of(doc, 'class'), {
        K.text: RichText.plain('Client\n---\n+ kept: int').toJson(),
      }),
      UpdateOp(_of(doc, 'table'), {
        K.text: RichText.plain('Orders\n---\nPK').toJson(),
      }),
      UpdateOp(_of(doc, 'lane'), {K.text: text}),
      UpdateOp(_of(doc, 'image'), {K.asset: id}),
      UpdateOp(_label(doc, 'image'), {K.text: text}),
      UpdateOp(_of(doc, 'signed'), {K.text: text}),
      UpdateOp(_of(doc, 'line'), {K.text: text, K.textStart: null}),
      UpdateOp(noted.id, {
        K.link: null,
        K.data: {...noted.data}..remove('price'),
      }),
      UpdateOp(_of(doc, 'filled'), {K.text: text}),
      UpdateOp(_of(doc, 'twin'), {K.text: text}),
    ]),
  );
  final twin = doc.node(_of(doc, 'twin'))!;
  doc.apply(
    Transaction([
      CreateOp(
        const NodeId('twin-copy'),
        twin.kind,
        twin.props.merged(const {K.y: 600, K.order: 'zz'}),
      ),
    ]),
  );
}

Map<String, AssetBlob> _used(Document doc, Map<String, AssetBlob> assets) =>
    usedAssetBlobs(doc, assets);

final Map<String, Uint8List Function(Document, Map<String, AssetBlob>)>
_exits = {
  'a saved file': (doc, assets) => BoardCodec.encode(
    doc,
    assets: _used(doc, assets),
    modifiedAt: DateTime.utc(2026),
  ),
  'an editable SVG': (doc, assets) => utf8.encode(
    SvgExporter.export(
      _scene(doc),
      doc.pages.first.id,
      assets: assets,
      carry: true,
    ),
  ),
  'an SVG with its data': (doc, assets) => utf8.encode(
    SvgExporter.export(
      _scene(doc),
      doc.pages.first.id,
      assets: assets,
      metadata: const ExportMetadata(names: true, links: true, data: true),
    ),
  ),
  'an SVG with its names': (doc, assets) => utf8.encode(
    SvgExporter.export(
      _scene(doc),
      doc.pages.first.id,
      assets: assets,
      metadata: const ExportMetadata(names: true),
    ),
  ),
  'an editable PNG': (doc, assets) => pngWithDocument(
    base64.decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGBgAAAABQABh6FO1AAAAABJRU5ErkJggg==',
    ),
    carriedPage(_scene(doc), doc.pages.first.id, assets: assets)!,
  ),
  'a draw.io file': (doc, assets) =>
      utf8.encode(DrawioExporter.export(_scene(doc), assets: assets)),
  'the clipboard': (doc, assets) => utf8.encode(
    jsonEncode([
      for (final n in withoutReplaced(doc.descendantsOf(doc.pages.first.id)))
        n.toJson(),
    ]),
  ),
};

String _everything(Uint8List bytes, [int depth = 0]) {
  final out = StringBuffer(latin1.decode(bytes));
  if (depth > 5) return '$out';
  for (var i = 0; i + 4 <= bytes.length; i++) {
    if (bytes[i] != 0x50 || bytes[i + 1] != 0x4B || bytes[i + 2] != 3) continue;
    var end = i;
    while (bytes[end] != 0x50 ||
        bytes[end + 1] != 0x4B ||
        bytes[end + 2] != 5) {
      end++;
    }
    final dir = ZipDirectory.parse(
      Uint8List.sublistView(bytes, i, end + 22),
      maxEntries: BoardCodec.maxEntries,
      maxTotalSize: BoardCodec.maxUncompressedSize,
    );
    for (final e in dir.entries.values) {
      out.write(_everything(dir.read(e), depth + 1));
    }
    break;
  }
  final text = '$out';
  for (final m in RegExp('[A-Za-z0-9+/]{24,}={0,2}').allMatches(text)) {
    try {
      out.write(_everything(base64.decode(m[0]!), depth + 1));
    } on FormatException {
      continue;
    }
  }
  return '$out';
}

Set<String> _found(Uint8List bytes) {
  final all = _everything(bytes);
  return {
    for (final w in _words)
      if (all.contains(w)) w,
  };
}

void main() {
  for (final MapEntry(key: name, value: leave) in _exits.entries) {
    test('$name says nothing of what was replaced', () {
      final assets = <String, AssetBlob>{};
      final doc = _opened(assets);
      final before = _found(leave(doc, assets));
      expect(
        before,
        containsAll(switch (name) {
          'an SVG with its data' => {'wasBox', 'wasPrice', 'wasFilled'},
          'an SVG with its names' => {'wasUnder'},
          'the clipboard' => {..._words}..removeAll(['wasPage', 'wasAuthor']),
          _ => _words,
        }),
      );
      _edit(doc, assets);
      expect(_found(leave(doc, assets)), isEmpty);
      final file = BoardCodec.decode(_exits['a saved file']!(doc, assets));
      expect(_found(leave(file.document, file.assets)), isEmpty);
    });
  }

  test('undoing it gives back the cell as it was', () {
    final assets = <String, AssetBlob>{};
    final doc = _opened(assets);
    final was = DrawioExporter.export(_scene(doc), assets: assets);
    final undo = doc
        .apply(
          Transaction([
            UpdateOp(_of(doc, 'box'), {K.text: RichText.plain('New').toJson()}),
            DeleteOp(_label(doc, 'beside')),
          ]),
        )
        .inverse;
    _exits['a saved file']!(doc, assets);
    expect(DrawioExporter.export(_scene(doc), assets: assets), isNot(was));
    doc.apply(Transaction(undo));
    expect(DrawioExporter.export(_scene(doc), assets: assets), was);
  });

  test('a file goes back to draw.io the same, saved or not', () {
    final assets = <String, AssetBlob>{};
    final doc = _opened(assets);
    _edit(doc, assets);
    final file = BoardCodec.decode(_exits['a saved file']!(doc, assets));
    expect(
      DrawioExporter.export(_scene(file.document), assets: file.assets),
      DrawioExporter.export(_scene(doc), assets: assets),
    );
  });

  test('what nobody touched stays word for word', () {
    final assets = <String, AssetBlob>{};
    final doc = _opened(assets);
    final nodes = doc.toNodeList();
    final out = withoutReplaced(nodes);
    for (final (i, n) in nodes.indexed) {
      expect(out[i], same(n));
    }
    final box = doc.node(_of(doc, 'box'))!;
    doc.apply(
      Transaction([
        UpdateOp(box.id, {K.text: RichText.plain('New').toJson()}),
      ]),
    );
    final clean = withoutReplaced(doc.toNodeList());
    expect(
      [
        for (final (i, n) in doc.toNodeList().indexed)
          if (!identical(n, clean[i])) n.id,
      ],
      [box.id],
    );
    final record = OriginalCell.of(clean.firstWhere((n) => n.id == box.id))!;
    expect(record.xml, contains('style="rounded=1;custom=1;"'));
    expect(record.xml, contains('value=""'));
    expect(
      withoutReplaced(clean).indexed.every((e) => identical(e.$2, clean[e.$1])),
      isTrue,
    );
  });

  test('a property another label still shows is not taken out', () {
    final was =
        '<mxfile><diagram id="p"><mxGraphModel><root><mxCell id="0"/>'
        '<mxCell id="1" parent="0"/>'
        '<UserObject id="g" label="" team="Blue"><mxCell style="" vertex="1" '
        'parent="1"><mxGeometry width="300" height="200" as="geometry"/>'
        '</mxCell></UserObject>'
        '${[
          for (final id in ['a', 'b']) '<UserObject id="$id" label="%team%" placeholders="1"><mxCell style="" vertex="1" parent="g"><mxGeometry width="60" height="20" as="geometry"/></mxCell></UserObject>',
        ].join()}'
        '</root></mxGraphModel></diagram></mxfile>';
    final doc = DrawioImporter.import(
      was,
      shapes: _shapes,
      ids: SequentialIdGenerator(),
    ).document;
    final text = {K.text: RichText.plain('Red').toJson()};
    String saved() => _everything(_exits['a saved file']!(doc, const {}));
    doc.apply(Transaction([UpdateOp(_of(doc, 'a'), text)]));
    expect(saved(), contains('Blue'));
    doc.apply(Transaction([UpdateOp(_of(doc, 'b'), text)]));
    expect(saved(), isNot(contains('Blue')));
  });

  test('a label that was away and came back is written again', () {
    final assets = <String, AssetBlob>{};
    var doc = _opened(assets);
    final label = _label(doc, 'beside');
    final home = doc.node(label)!.parent!;
    doc.apply(
      Transaction([
        UpdateOp(label, {K.parent: _of(doc, 'front').value}),
      ]),
    );
    doc = BoardCodec.decode(_exits['a saved file']!(doc, assets)).document;
    doc.apply(
      Transaction([
        UpdateOp(label, {K.parent: home.value}),
      ]),
    );
    expect(
      DrawioExporter.export(_scene(doc), assets: assets),
      contains('wasBeside'),
    );
  });

  test('a page link that was taken off does not come back', () {
    const was =
        '<mxfile><diagram id="p"><mxGraphModel><root><mxCell id="0"/>'
        '<mxCell id="1" parent="0"/><UserObject id="a" label="Go" '
        'link="data:page/id,q"><mxCell style="" vertex="1" parent="1">'
        '<mxGeometry width="60" height="20" as="geometry"/></mxCell>'
        '</UserObject></root></mxGraphModel></diagram>'
        '<diagram id="q" name="Two"/></mxfile>';
    final doc = DrawioImporter.import(
      was,
      shapes: _shapes,
      ids: SequentialIdGenerator(),
    ).document;
    expect(DrawioExporter.export(_scene(doc)), contains('page/id,q'));
    final a = doc.node(_of(doc, 'a'))!;
    doc.apply(
      Transaction([
        UpdateOp(a.id, {
          K.data: {...a.data}..remove(pageLinkKey),
        }),
      ]),
    );
    expect(DrawioExporter.export(_scene(doc)), isNot(contains('page/id,q')));
  });
}
