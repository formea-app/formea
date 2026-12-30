import 'dart:convert';

import 'package:board_app/pdf/pdf_engine.dart';
import 'package:board_app/search/document_words.dart';
import 'package:board_app/search/library_search.dart';
import 'package:board_app/storage/library_store.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pdf/fake_pdf_engine.dart';

typedef TestSheet = ({
  List<String> texts,
  int? pdf,
  String? name,
  String? title,
  InkBrush? ink,
});

TestSheet sheet(
  List<String> texts, {
  int? pdf,
  String? name,
  String? title,
  InkBrush? ink,
}) => (texts: texts, pdf: pdf, name: name, title: title, ink: ink);

final AssetBlob pdfAsset = AssetBlob.fromBytes(
  fakePdfBytes,
  mime: 'application/pdf',
);

Uint8List documentBytes(List<TestSheet> sheets, {bool notebook = true}) {
  final nodes = <Node>[
    DocNode(
      NodeId.root,
      Props(DocNode.createProps(profile: BoardProfile.notebook)),
    ),
  ];
  for (final (i, s) in sheets.indexed) {
    nodes.add(
      PageNode(
        NodeId('p$i'),
        Props({
          ...PageNode.createProps(
            order: 'V${String.fromCharCode(65 + i)}',
            name: s.name,
            paperSize: notebook ? const Vec2(400, 600) : null,
            paperAsset: s.pdf == null ? null : pdfAsset.id,
            paperAssetPage: s.pdf ?? 0,
          ),
          K.pageTitle: ?s.title,
        }),
      ),
    );
    if (s.ink case final brush?) {
      nodes.add(
        InkNode(
          NodeId('p${i}ink'),
          Props(
            InkNode.createProps(
              parent: NodeId('p$i'),
              order: 'U',
              y: 300,
              w: 60,
              h: 10,
              brush: brush,
              samples: const [InkSample(0, 0), InkSample(60, 10)],
            ),
          ),
        ),
      );
    }
    for (final (j, text) in s.texts.indexed) {
      nodes.add(
        ShapeNode(
          NodeId('p${i}t$j'),
          Props({
            ...ShapeNode.createProps(
              parent: NodeId('p$i'),
              order: 'V${String.fromCharCode(65 + j)}',
              shape: 'basic.rect',
              x: 0,
              y: 50.0 * j,
              w: 100,
              h: 40,
            ),
            K.text: RichText.plain(text).toJson(),
          }),
        ),
      );
    }
  }
  return BoardCodec.encode(
    Document.fromNodes(nodes),
    assets: {if (sheets.any((s) => s.pdf != null)) pdfAsset.id: pdfAsset},
    modifiedAt: DateTime.utc(2026),
  );
}

void main() {
  late MemoryStorageFs fs;
  late DateTime now;
  late LibraryStore library;
  late FakePdfEngine engine;
  late LibrarySearch search;
  late int decoded;

  LibrarySearch newSearch({int maxCharacters = 8 << 20}) => LibrarySearch(
    library: library,
    engine: engine,
    maxCharacters: maxCharacters,
    read: (r) async {
      decoded++;
      return readWords(r);
    },
  );

  setUp(() async {
    fs = MemoryStorageFs();
    now = DateTime.utc(2026, 3, 1, 10);
    library = await LibraryStore.open(fs, '/lib', now: () => now);
    engine = FakePdfEngine([
      for (var i = 0; i < 3; i++) (width: 400, height: 600, quarterTurns: 0),
    ]);
    decoded = 0;
    search = newSearch();
  });

  Future<void> put(
    String id,
    List<TestSheet> sheets, {
    bool notebook = true,
  }) async {
    now = now.add(const Duration(minutes: 1));
    await library.save(
      id,
      documentBytes(sheets, notebook: notebook),
      title: id,
      profile: BoardProfile.notebook,
    );
  }

  Future<List<DocumentMatch>> find(String typed) =>
      search.find(typed, library.documents).toList();

  group('finds', () {
    test('typed text, whatever the accents and the case', () async {
      await put('bio', [
        sheet(['Nothing here']),
        sheet(['La circulación menor', 'otra circulación']),
      ]);
      final m = (await find('CIRCULACION')).single;
      expect(m.entry.id, 'bio');
      expect(m.pageCount, 1);
      final p = m.pages.single;
      expect((p.page, p.index, p.isSheet), (const NodeId('p1'), 1, true));
      expect(
        p.excerpt.before + p.excerpt.match + p.excerpt.after,
        'La circulación menor',
      );
      expect(p.excerpt.match, 'circulación');
    });

    test('the words of the PDF behind a sheet, scanned pages aside', () async {
      engine.words = {0: 'Chapter one', 2: 'The mitral valve\ncloses first'};
      await put('handout', [
        sheet([], pdf: 0),
        sheet([], pdf: 1),
        sheet(['my note'], pdf: 2),
      ]);
      final m = (await find('valve closes')).single;
      expect(m.pages.single.index, 2);
      expect(m.pages.single.excerpt.match, 'valve closes');
      expect((await find('my note')).single.pages.single.index, 2);
      expect(engine.opened, 1);
      expect(engine.closed, 1);
    });

    test('documents in the order given, three pages of each', () async {
      await put('old', [
        for (var i = 0; i < 5; i++) sheet(['ion $i']),
      ]);
      await put('new', [
        sheet(['an ion']),
      ]);
      final found = await find('ion');
      expect(found.map((m) => m.entry.id), ['new', 'old']);
      expect(found.last.pages.map((p) => p.index), [0, 1, 2]);
      expect(found.last.pageCount, 5);
    });

    test('a canvas page, with its name', () async {
      await put('flow', [
        sheet(['Start'], name: 'Login'),
      ], notebook: false);
      final p = (await find('start')).single.pages.single;
      expect((p.name, p.isSheet), ('Login', false));
    });

    test('the title of a sheet, also from what was kept, and never the name '
        'it was born with', () async {
      await put('notes', [
        sheet(['one'], name: 'Página 1'),
        sheet(['wave after wave'], name: 'Página 2', title: 'Óptica: waves'),
      ]);
      expect(await find('página'), isEmpty);
      for (final s in [search, newSearch()]) {
        final m = await s.find('optica', library.documents).toList();
        final p = m.single.pages.single;
        expect(
          (p.index, p.title, p.excerpt.match),
          (1, 'Óptica: waves', 'Óptica'),
        );
      }
      expect(decoded, 1);
      final m = (await find('after')).single.pages.single;
      expect((m.title, m.excerpt.match), ('Óptica: waves', 'after'));
    });

    test('nothing for a query of spaces, or one that is nowhere', () async {
      await put('a', [
        sheet(['words']),
      ]);
      expect(await find('  '), isEmpty);
      expect(decoded, 0);
      expect(await find('absent'), isEmpty);
    });
  });

  group('reads each document once', () {
    test('until it changes', () async {
      await put('a', [
        sheet(['alpha']),
      ]);
      await put('b', [
        sheet(['beta']),
      ]);
      await find('alpha');
      await find('beta');
      expect(decoded, 2);
      await put('a', [
        sheet(['gamma']),
      ]);
      expect(await find('alpha'), isEmpty);
      expect(await find('gamma'), hasLength(1));
      expect(decoded, 3);
    });

    test('also after the app starts again', () async {
      engine.words = {0: 'printed'};
      await put('a', [
        sheet(['alpha'], pdf: 0),
      ]);
      await find('alpha');
      search = newSearch();
      expect(await find('alpha'), hasLength(1));
      expect(await find('printed'), hasLength(1));
      expect((decoded, engine.opened), (1, 1));
    });

    test('and a PDF once, however often its notebook changes', () async {
      engine.words = {0: 'printed'};
      await put('a', [
        sheet(['alpha'], pdf: 0),
      ]);
      await find('alpha');
      await put('a', [
        sheet(['beta'], pdf: 0),
      ]);
      search = newSearch();
      expect(await find('printed'), hasLength(1));
      expect(await find('beta'), hasLength(1));
      expect((decoded, engine.opened), (2, 1));
    });

    test('with little memory, from what it kept on disk', () async {
      search = newSearch(maxCharacters: 4);
      await put('a', [
        sheet(['alpha']),
      ]);
      await put('b', [
        sheet(['beta alpha']),
      ]);
      expect(await find('alpha'), hasLength(2));
      expect(await find('alpha'), hasLength(2));
      expect(decoded, 2);
    });

    test('two searches at once share the reading', () async {
      await put('a', [
        sheet(['alpha']),
      ]);
      final both = await Future.wait([find('alpha'), find('alp')]);
      expect(both.map((m) => m.length), [1, 1]);
      expect(decoded, 1);
    });
  });

  group('goes on', () {
    test('past a document and a PDF that cannot be read', () async {
      engine.problem = PdfProblem.password;
      await put('locked', [
        sheet(['note on it'], pdf: 0),
      ]);
      now = now.add(const Duration(minutes: 1));
      await library.save(
        'broken',
        Uint8List.fromList(utf8.encode('not a document')),
        profile: BoardProfile.board,
      );
      expect((await find('note')).single.entry.id, 'locked');
    });

    test('when the disk is full', () async {
      await put('a', [
        sheet(['alpha']),
      ]);
      fs.failure = StateError('disk full');
      expect(await find('alpha'), hasLength(1));
    });

    test('past what it kept, when that is damaged', () async {
      await put('a', [
        sheet(['alpha']),
      ]);
      await find('alpha');
      await fs.writeAtomic(
        library.wordsPath('a'),
        Uint8List.fromList(utf8.encode('{"version": 1, "pages": 3}')),
      );
      search = newSearch();
      expect(await find('alpha'), hasLength(1));
    });
  });

  group('handwriting', () {
    Future<bool> missed() => search.handwritingIn(library.documents);

    test('is known of the documents searched, and a highlighter is not '
        'writing', () async {
      await put('typed', [
        sheet(['alpha']),
      ]);
      await put('marked', [
        sheet(['alpha'], ink: InkBrush.highlighter),
      ]);
      expect(await find('omega'), isEmpty);
      expect(await missed(), isFalse);
      await put('written', [sheet([], ink: InkBrush.pen)]);
      expect(await find('omega'), isEmpty);
      expect(await missed(), isTrue);
      expect(decoded, 3);
      search = newSearch();
      expect(await missed(), isTrue);
      expect(decoded, 3);
    });

    test('is looked for once in what an older version kept, without opening '
        'the PDF again', () async {
      engine.words = {0: 'printed'};
      await put('a', [
        sheet(['alpha'], pdf: 0, ink: InkBrush.pen),
      ]);
      await find('alpha');
      final path = library.wordsPath('a');
      final kept =
          jsonDecode(utf8.decode((await fs.read(path))!))
                as Map<String, Object?>
            ..remove('handwriting');
      await fs.writeAtomic(path, utf8.encode(jsonEncode(kept)));
      search = newSearch();
      expect(await missed(), isTrue);
      expect(await find('printed'), hasLength(1));
      expect((decoded, engine.opened), (2, 1));
      search = newSearch();
      expect(await missed(), isTrue);
      expect(decoded, 2);
    });
  });

  test('the words kept go away with the document', () async {
    await put('a', [
      sheet(['secret']),
    ]);
    await find('secret');
    expect(await fs.exists(library.wordsPath('a')), isTrue);
    await library.moveToTrash('a');
    expect(await find('secret'), isEmpty);
    await library.deleteForever('a');
    expect(await fs.exists(library.wordsPath('a')), isFalse);
  });

  test('the words of a document read back as they were written', () {
    final words = DocumentWords(
      modifiedAt: DateTime.utc(2026, 1, 2, 3, 4, 5, 6, 7),
      pages: const [
        PageWords(
          page: NodeId('p'),
          name: 'Uno',
          texts: ['a', 'b\nc'],
          isSheet: true,
          pdf: (asset: 'x', page: 4),
        ),
      ],
      pdfs: const {
        'x': ['', 'one', '', '', 'five'],
      },
      handwriting: true,
    );
    final back = DocumentWords.decode(words.encode())!;
    expect(back.modifiedAt, words.modifiedAt);
    expect(back.handwriting, isTrue);
    expect(back.pages.single.toJson(), words.pages.single.toJson());
    expect(back.textsOf(back.pages.single), ['five', 'a', 'b\nc']);
    expect(DocumentWords.decode(Uint8List.fromList([1, 2, 3])), isNull);
  });
}
