library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/src/pdf/pdf_exporter.dart';
import 'package:board_io/src/svg/draw_page.dart';
import 'package:board_io/src/svg/export_options.dart';
import 'package:test/test.dart';

import '../svg/support.dart';

final File _interFile = File('../board_view/assets/fonts/Inter-Regular.ttf');

String _inspect(Uint8List pdf) {
  final raw = latin1.decode(pdf);
  final out = StringBuffer(raw);
  final start = RegExp('stream\r?\n');
  var from = 0;
  while (true) {
    final m = start.firstMatch(raw.substring(from));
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

int _pageCount(String text) =>
    RegExp(r'/Type\s*/Page(?![s\w])').allMatches(text).length;

List<List<double>> _mediaBoxes(String text) => [
  for (final m in RegExp(r'/MediaBox\s*\[([^\]]*)\]').allMatches(text))
    m.group(1)!.trim().split(RegExp(r'\s+')).map(double.parse).toList(),
];

Future<Uint8List> _golden({
  ExportMetadata metadata = ExportMetadata.none,
  List<ExportFont> fonts = const [],
  PdfPaper? paper,
}) => PdfExporter.export(
  sceneOf(goldenDocument()),
  assets: goldenAssets,
  metadata: metadata,
  fonts: fonts,
  paper: paper,
);

void main() {
  test('opens: header, trailer, one page the size of the content', () async {
    final pdf = await _golden();
    final text = _inspect(pdf);
    expect(latin1.decode(pdf.sublist(0, 5)), '%PDF-');
    expect(latin1.decode(pdf.sublist(pdf.length - 6)).trim(), '%%EOF');
    expect(_pageCount(text), 1);
    final box = _mediaBoxes(text).single;
    expect(box[2] - box[0], closeTo(1852, 0.01));
    expect(box[3] - box[1], closeTo(678, 0.01));
    expect(text, contains('/Image'));
    expect(text, contains('/Helvetica'));
  });

  test('default regions are the visible pages, each its own size', () async {
    final pdf = await PdfExporter.export(sceneOf(threePageDocument()));
    final text = _inspect(pdf);
    expect(_pageCount(text), 2);
    final widths = [for (final b in _mediaBoxes(text)) b[2] - b[0]];
    expect(
      widths,
      unorderedEquals([closeTo(149.5, 0.01), closeTo(249.5, 0.01)]),
    );
  });

  test('explicit regions give one page each, at their area', () async {
    final pdf = await PdfExporter.export(
      sceneOf(goldenDocument()),
      regions: const [
        ExportRegion(NodeId('p1'), area: Rect2.fromLTWH(0, 0, 300, 200)),
        ExportRegion(NodeId('p1'), only: [NodeId('sticky')]),
      ],
    );
    final boxes = _mediaBoxes(_inspect(pdf));
    expect(boxes, hasLength(2));
    expect(boxes.map((b) => b[2] - b[0]), [
      closeTo(300, 0.01),
      closeTo(140 + 1.5 + 48, 0.01),
    ]);
  });

  test('a paper fixes the sheet size', () async {
    final pdf = await _golden(paper: PdfPaper.a4.landscape);
    final box = _mediaBoxes(_inspect(pdf)).single;
    expect(box[2] - box[0], closeTo(841.89, 0.01));
    expect(box[3] - box[1], closeTo(595.28, 0.01));
  });

  test('no region still gives a valid one-page file', () async {
    final pdf = await PdfExporter.export(
      sceneOf(goldenDocument()),
      regions: const [],
    );
    final text = _inspect(pdf);
    expect(_pageCount(text), 1);
    expect(_mediaBoxes(text).single, [0, 0, 1, 1]);
  });

  test('a region on a node that is not a page is refused', () {
    expect(
      () => PdfExporter.export(
        sceneOf(goldenDocument()),
        regions: const [ExportRegion(NodeId('l1'))],
      ),
      throwsArgumentError,
    );
  });

  group('determinism', () {
    test('the same document gives the same bytes', () async {
      expect(await _golden(), await _golden());
    });

    test(
      'the identifier comes from the content, and no date is written',
      () async {
        final a = _inspect(await _golden());
        final b = _inspect(
          await PdfExporter.export(sceneOf(threePageDocument())),
        );
        String id(String t) =>
            RegExp(r'/ID\s*\[\s*<([0-9a-fA-F]+)>').firstMatch(t)!.group(1)!;
        expect(id(a), hasLength(32));
        expect(id(a), isNot('0' * 32));
        expect(id(a), isNot(id(b)));
        expect(a, isNot(contains('CreationDate')));
        expect(a, isNot(contains('ModDate')));
      },
    );

    test(
      'embedded fonts are reproducible too',
      () async {
        if (!_interFile.existsSync()) {
          markTestSkipped('Inter not found at ${_interFile.path}');
          return;
        }
        final inter = ExportFont(
          family: 'Inter',
          bytes: _interFile.readAsBytesSync(),
        );
        final a = await _golden(fonts: [inter]);
        final b = await _golden(fonts: [inter]);
        expect(a, b);
        final text = _inspect(a);
        expect(text, contains('/FontFile2'));
        expect(text, isNot(contains('/Helvetica')));
      },
      timeout: const Timeout(Duration(minutes: 2)),
    );
  });

  group('privacy', () {
    const secrets = [
      'Secret name',
      'secret-owner',
      'example.com',
      'Secret alt text',
      'secret-file-name',
      'Confidential plan',
      'Main',
    ];

    test('by default nothing but the drawing is written', () async {
      final text = _inspect(await _golden());
      for (final s in secrets) {
        expect(text, isNot(contains(s)), reason: s);
      }
      expect(text, isNot(contains('/Annots')));
    });

    test('links become link annotations; names and data never', () async {
      final text = _inspect(
        await _golden(
          metadata: const ExportMetadata(names: true, links: true, data: true),
        ),
      );
      expect(text, contains('/URI'));
      expect(text, contains('https://example.com/secret'));
      for (final s in secrets.where((s) => s != 'example.com')) {
        expect(text, isNot(contains(s)), reason: s);
      }
    });
  });

  test('the outline: titles of pages, an imported one nested, and names of '
      'canvas pages', () async {
    Document of(List<Map<String, Object?>> pages) => Document.fromNodes([
      DocNode(NodeId.root, Props(DocNode.createProps())),
      for (final (i, p) in pages.indexed)
        PageNode(
          NodeId('page$i'),
          Props({
            ...PageNode.createProps(
              order: '${i + 1}V',
              name: 'Board $i',
              paperSize: const Vec2(200, 300),
            ),
            ...p,
          }),
        ),
    ]);
    Future<String> text(Document d, {List<ExportRegion>? regions}) async =>
        _inspect(await PdfExporter.export(sceneOf(d), regions: regions));

    final titled = of([
      {K.pageTitle: 'Limits'},
      const {},
      {
        K.data: {
          pageOutlineKey: encodePageOutline([
            (title: 'Rules', depth: 0),
            (title: 'Chain', depth: 1),
          ]),
        },
      },
    ]);
    final out = await text(titled);
    expect(out, contains('/Outlines'));
    expect('/Title'.allMatches(out), hasLength(3));
    expect('/Dest'.allMatches(out), hasLength(3));
    expect(out, contains(RegExp(r'/Count\s*-1\b')));
    expect(await text(titled), out);

    final first = ExportRegion(titled.pages.first.id);
    expect(await text(titled, regions: [first]), isNot(contains('/Outlines')));
    expect(await text(of([const {}, const {}])), isNot(contains('/Outlines')));
    const canvas = {K.paperW: null, K.paperH: null};
    expect('/Title'.allMatches(await text(of([canvas, canvas]))), hasLength(2));
  });

  test('the words of a backdrop are written unseen, any character included, '
      'and only when it has some', () async {
    final c = goldenDocument();
    final page = c.pages.first.id;
    c.apply(
      Transaction([
        UpdateOp(page, const {
          K.paperW: 200.0,
          K.paperH: 100.0,
          K.paperAsset: 'a',
        }),
      ]),
    );
    const ref = BackdropRef('a');
    Future<String> pdf(List<BackdropWord> words) async => _inspect(
      await PdfExporter.export(
        sceneOf(c),
        assets: goldenAssets,
        backdrops: {ref: goldenAssets.values.first.bytes},
        backdropWords: {ref: words},
      ),
    );
    final text = await pdf([
      (text: 'ab😀', box: const Rect2.fromLTWH(.25, .5, .5, .1)),
    ]);
    expect(text, contains('<000100020003>'));
    expect(text, contains(' 3 Tr '));
    expect(text, contains('<0003> <D83DDE00>'));
    expect(await pdf(const []), isNot(contains('HiddenText')));
  });
}
