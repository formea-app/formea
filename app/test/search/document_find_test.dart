import 'package:board_app/pdf/pdf_backdrops.dart';
import 'package:board_app/search/document_find.dart';
import 'package:board_app/search/find_marks.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pdf/fake_pdf_engine.dart';
import 'library_search_test.dart' show TestSheet, documentBytes, sheet;

Future<void> settle() async {
  for (var i = 0; i < 40; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late FakePdfEngine engine;
  late ManualClock clock;
  late EditorController c;
  late PdfBackdrops backdrops;
  late DocumentFind find;
  late int notified;

  void openDocument(List<TestSheet> sheets, {bool notebook = true}) {
    final file = BoardCodec.decode(documentBytes(sheets, notebook: notebook));
    c = EditorController(
      document: file.document,
      shapes: StandardShapes.registry(),
      assets: MemoryAssetStore([
        for (final a in file.assets.values)
          StoredAsset(id: a.id, bytes: a.bytes, mime: a.mime, name: a.name),
      ]),
    )..viewportSize = const Vec2(400, 800);
    backdrops = PdfBackdrops(
      engine: engine,
      lookup: (id) => switch (c.assets[id]) {
        final a? => (bytes: a.bytes, mime: a.mime),
        null => null,
      },
    );
    find = DocumentFind(controller: c, backdrops: backdrops, clock: clock)
      ..addListener(() => notified++);
    final (search, pdfs, editor) = (find, backdrops, c);
    addTearDown(() {
      search.dispose();
      pdfs.dispose();
      editor.dispose();
    });
  }

  setUp(() {
    engine = FakePdfEngine([
      for (var i = 0; i < 4; i++) (width: 400, height: 600, quarterTurns: 0),
    ]);
    clock = ManualClock();
    notified = 0;
  });

  List<String> pagesOfHits() => [for (final h in find.hits) h.page.value];

  FindMark shownOn(String page) =>
      find.marksOf(NodeId(page)).singleWhere((m) => m.isCurrent);

  group('the matches', () {
    test('come in the order of the pages, and the first one is the first '
        'from the page the person is on', () {
      openDocument([
        sheet(['Energy']),
        sheet(['nothing here']),
        sheet(['energy and Energy', 'ENERGÍA, energy']),
      ]);
      c.showPage(const NodeId('p1'));
      find
        ..open()
        ..typed = 'energy';
      expect(pagesOfHits(), ['p0', 'p2', 'p2', 'p2']);
      expect(find.current, 1);
      expect(c.pageId, const NodeId('p2'));
    });

    test('next and previous go round', () {
      openDocument([
        sheet(['one']),
        sheet(['one', 'one']),
      ]);
      find
        ..open()
        ..typed = 'one';
      expect(find.current, 0);
      find.next();
      expect((find.current, c.pageId.value), (1, 'p1'));
      find
        ..next()
        ..next();
      expect((find.current, c.pageId.value), (0, 'p0'));
      find.previous();
      expect((find.current, c.pageId.value), (2, 'p1'));
    });

    test('the title of a sheet counts once, before what is on it, shows its '
        'page and has no mark', () {
      openDocument([
        sheet(['nothing']),
        sheet(['waves'], title: 'Waves, more waves'),
      ]);
      find
        ..open()
        ..typed = 'waves';
      expect(pagesOfHits(), ['p1', 'p1']);
      expect((find.current, find.titleOfPage), (0, 2));
      expect(c.pageId, const NodeId('p1'));
      expect(find.marksOf(const NodeId('p1')).map((m) => m.isCurrent), [false]);
      find.next();
      expect(find.titleOfPage, isNull);
      expect(shownOn('p1').quads, hasLength(1));
      c.run('page.setTitle', 'Light');
      clock.advance(DocumentFind.refreshDelay);
      expect(find.hits, hasLength(1));
      expect(find.titleOfPage, isNull);
    });

    test('typing on starts again from where the person was, not from where '
        'the letters so far led', () {
      openDocument([
        sheet(['']),
        sheet(['heat']),
        sheet(['help']),
      ]);
      find
        ..open()
        ..typed = 'he';
      expect(c.pageId.value, 'p1');
      find.typed = 'hel';
      expect((find.hits.length, c.pageId.value), (1, 'p2'));
      find.typed = 'he';
      expect((find.current, c.pageId.value), (0, 'p1'));
    });

    test('nothing typed, or nothing found, moves nothing', () {
      openDocument([
        sheet(['one']),
        sheet(['two']),
      ]);
      final before = (c.camera, c.pageId);
      find
        ..open()
        ..typed = '  ';
      expect(find.hasQuery, isFalse);
      find.typed = 'three';
      expect((find.hasQuery, find.current, find.hits.length), (true, -1, 0));
      find
        ..next()
        ..previous();
      expect((c.camera, c.pageId), before);
    });

    test('nothing found in a document with handwriting: some of it was not '
        'searched', () async {
      openDocument([
        sheet(['one']),
        sheet([], ink: InkBrush.pen),
      ]);
      expect(find.missesHandwriting, isFalse);
      find.open();
      expect(find.missesHandwriting, isFalse, reason: 'nothing typed');
      find.typed = 'one';
      expect(find.missesHandwriting, isFalse, reason: 'found');
      find.typed = 'three';
      expect(find.missesHandwriting, isTrue);
      find.close();
      expect(find.missesHandwriting, isFalse);

      openDocument([
        sheet(['one'], ink: InkBrush.highlighter),
      ]);
      find
        ..open()
        ..typed = 'three';
      expect(find.missesHandwriting, isFalse, reason: 'only marked');

      openDocument([sheet([], pdf: 0, ink: InkBrush.pen)]);
      find
        ..open()
        ..typed = 'three';
      expect(find.missesHandwriting, isFalse, reason: 'reading');
      await settle();
      expect(find.missesHandwriting, isTrue);
    });

    test('canvas pages are searched too, and shown', () {
      openDocument([
        sheet(['Login']),
        sheet(['Database']),
      ], notebook: false);
      find
        ..open()
        ..typed = 'data';
      expect(c.pageId.value, 'p1');
      expect(marksInSight(c, find), hasLength(1));
    });
  });

  group('an edit', () {
    test('that adds a match counts it when the hand rests, and stays at the '
        'one shown', () {
      openDocument([
        sheet(['one']),
        sheet(['one']),
      ]);
      find
        ..open()
        ..typed = 'one'
        ..next();
      expect(find.current, 1);
      c.apply([
        UpdateOp(const NodeId('p0t0'), {
          K.text: RichText.plain('one one').toJson(),
        }),
      ]);
      expect(find.hits, hasLength(2));
      clock.advance(DocumentFind.refreshDelay);
      expect((find.hits.length, find.current), (3, 2));
      expect(c.pageId.value, 'p1');
    });

    test('that takes the match shown away goes to the nearest one', () {
      openDocument([
        sheet(['one']),
        sheet(['one']),
        sheet(['one']),
      ]);
      find
        ..open()
        ..typed = 'one'
        ..next();
      c.apply([const DeleteOp(NodeId('p1t0'))]);
      clock.advance(DocumentFind.refreshDelay);
      expect((find.hits.length, find.current), (2, 1));
    });

    test('that moves the shape takes its mark along at once', () {
      openDocument([
        sheet(['one']),
      ]);
      find
        ..open()
        ..typed = 'one';
      final before = shownOn('p0').quads.first.first;
      c.apply([
        UpdateOp(const NodeId('p0t0'), {K.x: 30.0}),
      ]);
      expect(shownOn('p0').quads.first.first.x, closeTo(before.x + 30, 0.01));
    });
  });

  group('the words of a PDF', () {
    test('are found, with what is written over them', () async {
      engine.words = {0: 'The first law\nof thermodynamics', 2: 'Entropy'};
      openDocument([
        sheet(['my notes on entropy'], pdf: 0),
        sheet([], pdf: 1),
        sheet([], pdf: 2),
      ]);
      find
        ..open()
        ..typed = 'entropy';
      await settle();
      expect(pagesOfHits(), ['p0', 'p2']);
      expect(find.isReading, isFalse);
      find.typed = 'law of thermo';
      await settle();
      expect((find.hits.length, find.current), (1, 0));
      final quads = shownOn('p0').quads;
      expect(quads, hasLength(2));
      expect(quads.first.first.x, closeTo(40 + 8 * 10, 0.01));
      expect(quads.first.first.y, closeTo(40, 0.01));
      expect(quads.last.first.y, closeTo(60, 0.01));
    });

    test('are read from the page at hand on, one at a time, and the first '
        'match shows without waiting for the rest', () async {
      engine
        ..holdRenders = true
        ..words = {for (var i = 0; i < 4; i++) i: 'energy $i'};
      openDocument([for (var i = 0; i < 4; i++) sheet([], pdf: i)]);
      c.showPage(const NodeId('p2'));
      find
        ..open()
        ..typed = 'energy';
      await settle();
      expect(engine.reads, [2]);
      expect((find.hits.length, find.current), (0, -1));
      expect(find.isReading, isTrue);

      engine.release();
      await settle();
      expect(engine.reads.toSet(), {2, 3});
      expect(pagesOfHits(), ['p2']);
      expect((find.current, c.pageId.value), (0, 'p2'));

      engine.holdRenders = false;
      engine.release();
      await settle();
      expect(pagesOfHits(), ['p0', 'p1', 'p2', 'p3']);
      expect((find.current, c.pageId.value), (2, 'p2'));
      expect(find.isReading, isFalse);
    });

    test('are read once, also when the search closes and opens', () async {
      engine.words = {0: 'energy'};
      openDocument([sheet([], pdf: 0), sheet([], pdf: 1)]);
      find.open();
      await settle();
      expect(engine.reads, [0, 1]);
      find
        ..close()
        ..open()
        ..typed = 'energy';
      expect(find.hits, hasLength(1));
      await settle();
      expect(engine.reads, [0, 1, 0]);
    });

    test('a broken PDF has no words and holds nothing up', () async {
      openDocument([
        sheet(['one'], pdf: 0),
        sheet(['one'], pdf: 9),
      ]);
      find
        ..open()
        ..typed = 'one';
      await settle();
      expect((find.hits.length, find.isReading), (2, false));
    });
  });

  group('opening and closing', () {
    test('each opening asks for the keyboard, with what was typed kept', () {
      openDocument([
        sheet(['one']),
      ]);
      find
        ..open()
        ..typed = 'one';
      expect((find.isOpen, find.focusRequests), (true, 1));
      find.close();
      expect((find.isOpen, find.hits.length), (false, 0));
      expect(find.marksOf(const NodeId('p0')), isEmpty);
      find.open();
      expect((find.typed, find.hits.length), ('one', 1));
      expect(find.focusRequests, 2);
    });

    test('a text being written is finished first: it is searched too', () {
      openDocument([
        sheet(['one']),
      ]);
      c.beginTextEdit(const NodeId('p0t0'));
      find.open();
      expect(c.textEdit, isNull);
    });

    test('from a result of the library it opens at that page, without the '
        'keyboard, and waits for the canvas to show the match', () {
      openDocument([
        sheet(['one']),
        sheet(['']),
        sheet(['', '', '', '', '', '', '', '', '', '', 'one']),
      ]);
      find.openAt('ONE', const NodeId('p2'));
      expect((find.current, find.focusRequests), (1, 0));
      expect(c.pageId.value, 'p2');
      c
        ..showPage(const NodeId('p0'))
        ..zoomToFit();
      find.canvasIsReady();
      expect(c.pageId.value, 'p2');
      final marks = marksInSight(c, find);
      expect(marks.where((m) => m.isCurrent), hasLength(1));

      c.showPage(const NodeId('p0'));
      find.canvasIsReady();
      expect(c.pageId.value, 'p0');
    });

    test('closed, a change of the document costs nothing', () {
      openDocument([
        sheet(['one']),
      ]);
      find
        ..open()
        ..close();
      notified = 0;
      c.apply([
        UpdateOp(const NodeId('p0t0'), {K.x: 9.0}),
      ]);
      expect((notified, clock.pending), (0, 0));
    });
  });
}
