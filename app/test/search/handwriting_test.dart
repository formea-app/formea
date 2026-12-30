import 'dart:typed_data';

import 'package:board_app/pdf/pdf_backdrops.dart';
import 'package:board_app/recognition/text_recognizer.dart';
import 'package:board_app/search/document_find.dart';
import 'package:board_app/search/handwriting_index.dart';
import 'package:board_app/search/handwriting_reader.dart';
import 'package:board_app/search/ink_sheet.dart';
import 'package:board_app/search/library_search.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/storage/library_store.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pdf/fake_pdf_engine.dart';
import '../support/fakes.dart';
import 'library_search_test.dart' show documentBytes, sheet;

InkNode stroke(
  String id,
  Rect2 box, {
  String page = 'p0',
  InkBrush brush = InkBrush.pen,
  bool hidden = false,
}) => InkNode(
  NodeId(id),
  Props({
    ...InkNode.createProps(
      parent: NodeId(page),
      order: 'V$id',
      x: box.left,
      y: box.top,
      w: box.width,
      h: box.height,
      brush: brush,
      samples: [const InkSample(0, 0), InkSample(box.width, box.height)],
    ),
    if (hidden) K.hidden: true,
  }),
);

RecognizedLine line(String text, {double top = .1, double left = 0}) =>
    RecognizedLine(text: text, left: left, top: top, width: .5, height: .1);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Document document(List<Node> ink) => Document.fromNodes([
    ...BoardCodec.decode(documentBytes([sheet([])])).document.allNodes,
    ...ink,
  ]);

  InkSheet taken(List<Node> ink) {
    final d = document(ink);
    return InkSheet.of(d.pages.first.id, handwritingOn(d, d.pages.first.id));
  }

  group('what is read of a page', () {
    test('the pens, not the highlighter nor what is hidden, where they are on '
        'the page', () {
      final s = taken([
        stroke('a', const Rect2.fromLTWH(10, 20, 30, 40)),
        stroke(
          'b',
          const Rect2.fromLTWH(0, 0, 5, 5),
          brush: InkBrush.highlighter,
        ),
        stroke('c', const Rect2.fromLTWH(0, 0, 5, 5), hidden: true),
      ]);
      expect(s.strokeBoxes().single.left, closeTo(10, .1));
      expect(s.strokeBoxes().single.bottom, closeTo(60, .1));
    });

    test('its key is that of the strokes: the same until one changes', () {
      const box = Rect2.fromLTWH(10, 20, 30, 40);
      expect(taken([stroke('a', box)]).key, taken([stroke('b', box)]).key);
      expect(
        taken([stroke('a', box)]).key,
        isNot(taken([stroke('a', const Rect2.fromLTWH(15, 20, 30, 40))]).key),
      );
    });

    test('a sheet is one picture; a wide board is several, and a line in two '
        'of them counts once', () {
      const page = [
        Rect2.fromLTWH(40, 60, 6, 6),
        Rect2.fromLTWH(500, 700, 6, 6),
      ];
      final scale = HandwritingReader.scaleFor(page);
      expect(HandwritingReader.areasOf(page, scale), hasLength(1));

      final board = [
        for (var i = 0; i < 40; i++) Rect2.fromLTWH(i * 100.0, 0, 6, 6),
      ];
      final areas = HandwritingReader.areasOf(board, 2);
      expect(areas.length, greaterThan(2));
      for (final b in board) {
        expect(
          areas.where((a) => a.own.contains(b.center)).length,
          lessThanOrEqualTo(1),
        );
        expect(areas.any((a) => a.whole.contains(b.center)), isTrue);
      }
    });

    test('a match is placed by its share of the line, on every line it runs '
        'over', () {
      final words = inkWordsOf([
        (text: 'segunda', box: const Rect2.fromLTWH(0, 50, 70, 10)),
        (text: 'primera linea', box: const Rect2.fromLTWH(0, 0, 130, 10)),
      ]);
      expect(words.text, 'primera linea\nsegunda');
      final m = findInText(words.text, searchQuery('LÍNEA segunda')).single;
      expect(words.boxesOf(m.start, m.end), const [
        Rect2.fromLTWH(80, 0, 50, 10),
        Rect2.fromLTWH(0, 50, 70, 10),
      ]);
      expect(InkWords.fromJson(words.toJson())!.lines, words.lines);
    });
  });

  late ManualClock clock;
  late FakeTextRecognizer eye;
  late HandwritingReader reader;
  late int drawn;

  setUp(() {
    clock = ManualClock();
    eye = FakeTextRecognizer()..lines = [line('Termodinámica del martes')];
    drawn = 0;
    reader = HandwritingReader(
      recognizer: eye,
      clock: clock,
      languages: () => const ['es', 'en'],
      picture: (sheet, area, scale) async {
        drawn++;
        return Uint8List(1);
      },
    );
  });

  Future<void> pass(Duration time) async {
    for (var i = 0; i < 20; i++) {
      clock.advance(time ~/ 20);
      for (var k = 0; k < 10; k++) {
        await Future<void>.delayed(Duration.zero);
      }
    }
  }

  group('when it is read', () {
    test('once the hand is off the screen, and once per page', () async {
      final s = taken([stroke('a', const Rect2.fromLTWH(10, 20, 30, 40))]);
      InkWords? words;
      reader.touched();
      reader.wordsOf(s).then((w) => words = w).ignore();
      await pass(const Duration(milliseconds: 800));
      expect(drawn, 0);
      reader.touched();
      await pass(const Duration(milliseconds: 800));
      expect(drawn, 0, reason: 'the pen came back');
      await pass(const Duration(seconds: 1));
      expect((drawn, words?.text), (1, 'Termodinámica del martes'));
      expect(eye.asked.single, ['es', 'en']);
      await reader.wordsOf(s);
      expect(drawn, 1);
    });
  });

  group('the library', () {
    late MemoryStorageFs fs;
    late LibraryStore library;
    late HandwritingIndex index;

    HandwritingIndex newIndex() {
      final i = HandwritingIndex(library: library, reader: reader);
      addTearDown(i.dispose);
      return i;
    }

    setUp(() async {
      fs = MemoryStorageFs();
      library = await LibraryStore.open(fs, '/lib', now: clock.now);
      index = newIndex();
    });

    Future<void> put(String id, int pages) => library.save(
      id,
      documentBytes([
        for (var i = 0; i < pages; i++) sheet(['typed $i'], ink: InkBrush.pen),
      ]),
      title: id,
      profile: BoardProfile.notebook,
    );

    test('is read in the background once a document is left alone, and never '
        'again', () async {
      await put('a', 1);
      index.start();
      await pass(const Duration(seconds: 30));
      expect(drawn, 0, reason: 'changed a moment ago');
      await pass(const Duration(minutes: 2));
      expect(drawn, 1);
      expect(await index.isWaiting(library.entry('a')!), isFalse);
      expect((await index.wordsOf('a')).values.single.text, contains('martes'));

      index = newIndex()..start();
      await pass(const Duration(minutes: 2));
      expect(drawn, 1);
      expect((await index.wordsOf('a')).values.single.text, contains('martes'));

      await library.deleteForever('a');
      expect(await fs.read(library.inkPath('a')), isNull);
    });

    test('a search does not wait for that, but does for the hand', () async {
      await put('a', 1);
      index
        ..start()
        ..searchBegan();
      final hand = TestPointer();
      GestureBinding.instance.handlePointerEvent(hand.down(Offset.zero));
      await pass(const Duration(milliseconds: 500));
      expect(drawn, 0);
      GestureBinding.instance.handlePointerEvent(hand.up());
      await pass(const Duration(seconds: 2));
      expect(drawn, 1);
      index.searchEnded();
    });

    test('is found with the page and the words around it, typed words '
        'first', () async {
      await put('a', 2);
      final search = LibrarySearch(
        library: library,
        engine: FakePdfEngine(const []),
        handwriting: index,
      );
      Future<List<DocumentMatch>> find(String q) =>
          search.find(q, library.documents).toList();
      expect(await find('termodinamica'), isEmpty);
      expect(await search.handwritingWaitsIn(library.documents), isTrue);
      index
        ..start()
        ..searchBegan();
      await pass(const Duration(seconds: 2));
      final match = (await find('termodinamica')).single;
      expect(match.pageCount, 2);
      expect(match.pages.first.excerpt.match, 'Termodinámica');
      expect((await find('typed 1')).single.pages.single.index, 1);
      expect(await search.handwritingWaitsIn(library.documents), isFalse);
      index.searchEnded();
    });

    test('a page that cannot be read is not tried over and over', () async {
      eye.lines = null;
      await put('a', 1);
      index
        ..start()
        ..searchBegan();
      await pass(const Duration(minutes: 5));
      expect(drawn, 1);
      expect(await index.isWaiting(library.entry('a')!), isFalse);
      index.searchEnded();
    });

    test('nothing is read where the device cannot', () async {
      eye.isAvailable = false;
      await put('a', 1);
      index
        ..start()
        ..searchBegan();
      await pass(const Duration(minutes: 5));
      expect(drawn, 0);
      expect(await index.isWaiting(library.entry('a')!), isFalse);
      index.searchEnded();
    });
  });

  group('in a document', () {
    late EditorController c;
    late DocumentFind find;

    setUp(() {
      c = EditorController(
        document: document([
          stroke('a', const Rect2.fromLTWH(100, 100, 200, 40)),
        ]),
        shapes: StandardShapes.registry(),
      )..viewportSize = const Vec2(400, 800);
      final backdrops = PdfBackdrops(
        engine: FakePdfEngine(const []),
        lookup: (_) => null,
      );
      find = DocumentFind(
        controller: c,
        backdrops: backdrops,
        clock: clock,
        handwriting: reader,
      );
      addTearDown(() {
        find.dispose();
        backdrops.dispose();
        c.dispose();
      });
    });

    test('a match arrives when the page is read, is marked where it is, and '
        'follows what is written', () async {
      find
        ..open()
        ..typed = 'martes';
      expect((find.hits.length, find.isReading), (0, true));
      await pass(const Duration(seconds: 2));
      expect((find.hits.single.isInk, find.isReading), (true, false));
      expect(find.current, 0);
      final mark = find.marksOf(c.pageId).single;
      expect(mark.isCurrent, isTrue);
      final box = Rect2.fromPoints(mark.quads.single);
      expect(box.left, greaterThan(120));
      expect(box.right, lessThan(300));

      eye.lines = [line('Otra cosa')];
      c.apply([
        UpdateOp(const NodeId('a'), const {'x': 120.0}),
      ], label: 'Move');
      await pass(const Duration(seconds: 3));
      expect(find.hits, isEmpty);
      expect((find.missesHandwriting, find.mayMissHandwriting), (false, true));
    });

    test('closing the search stops the reading', () async {
      reader.touched();
      find
        ..open()
        ..typed = 'martes'
        ..close();
      await pass(const Duration(seconds: 3));
      expect(find.hits, isEmpty);
      expect(find.isReading, isFalse);
    });
  });
}
