import 'package:board_core/board_core.dart';
import 'package:board_editor/src/notebook/notebook_document.dart';
import 'package:board_editor/src/notebook/page_strip.dart';
import 'package:test/test.dart';

const NodeId a = NodeId('a');
const NodeId b = NodeId('b');
const NodeId c = NodeId('c');

void main() {
  group('PageStrip layout', () {
    final strip = PageStrip.layout([
      (a, const Vec2(400, 600)),
      (b, const Vec2(200, 300)),
      (c, const Vec2(400, 600)),
    ]);

    test('stacks the sheets with a gap, centred on one axis', () {
      expect(strip.length, 3);
      expect(strip.entries[0].frame, const Rect2.fromLTWH(-200, 0, 400, 600));
      expect(strip.entries[1].frame, const Rect2.fromLTWH(-100, 624, 200, 300));
      expect(strip.entries[2].frame, const Rect2.fromLTWH(-200, 948, 400, 600));
      expect([for (final e in strip.entries) e.index], [0, 1, 2]);
      expect(strip.bounds, const Rect2.fromLTRB(-200, 0, 200, 1548));
    });

    test('the add zone is one gap under the last sheet, as wide as it', () {
      expect(
        strip.addZone,
        const Rect2.fromLTWH(-200, 1572, 400, PageStrip.addZoneHeight),
      );
      expect(strip.inAddZone(const Vec2(0, 1600)), isTrue);
      expect(strip.inAddZone(const Vec2(0, 1560)), isFalse);
      expect(strip.extent.bottom, 1572 + PageStrip.addZoneHeight);
    });

    test('hit testing finds the sheet under a point, null on the desk', () {
      expect(strip.entryAt(const Vec2(0, 10))?.pageId, a);
      expect(strip.entryAt(const Vec2(-150, 700)), isNull);
      expect(strip.entryAt(const Vec2(0, 700))?.pageId, b);
      expect(strip.entryAt(const Vec2(0, 610)), isNull);
      expect(strip.entryAt(const Vec2(0, -1)), isNull);
      expect(strip.entryAt(const Vec2(0, 2000)), isNull);
      expect(strip.entryAt(const Vec2(199, 1547))?.pageId, c);
    });

    test('nearest picks the closest sheet', () {
      expect(strip.nearest(const Vec2(0, 610))?.pageId, a);
      expect(strip.nearest(const Vec2(0, 620))?.pageId, b);
      expect(strip.nearest(const Vec2(-180, 700))?.pageId, b);
      expect(strip.nearest(const Vec2(0, 5000))?.pageId, c);
      expect(strip.nearest(const Vec2(0, -5000))?.pageId, a);
    });

    test('offsets between sheets map one page to another', () {
      expect(strip.offsetBetween(a, b), const Vec2(100, 624));
      expect(strip.offsetBetween(b, a), const Vec2(-100, -624));
      expect(strip.offsetBetween(a, a), Vec2.zero);
      expect(strip.offsetBetween(a, const NodeId('zz')), isNull);
    });

    test('entriesIn lists only the sheets that touch a rectangle', () {
      final ids = [
        for (final e in strip.entriesIn(
          const Rect2.fromLTRB(-50, 500, 50, 700),
        ))
          e.pageId,
      ];
      expect(ids, [a, b]);
      expect(
        strip.entriesIn(const Rect2.fromLTRB(-500, 2000, 500, 2100)),
        isEmpty,
      );
    });

    test('an empty strip answers without failing', () {
      final empty = PageStrip.layout(const []);
      expect(empty.isEmpty, isTrue);
      expect(empty.entryAt(Vec2.zero), isNull);
      expect(empty.nearest(Vec2.zero), isNull);
      expect(empty.inAddZone(Vec2.zero), isFalse);
      expect(empty.entriesIn(const Rect2.fromLTRB(0, 0, 1, 1)), isEmpty);
    });
  });

  group('PageStrip.of', () {
    test('holds the sheets of a document in order, not its canvas pages', () {
      final doc = notebookDocument(ids: SequentialIdGenerator());
      final strip = PageStrip.of(doc);
      expect(strip.length, 1);
      expect(strip.entries.single.pageId, doc.pages.single.id);
      expect(strip.entries.single.frame.size, defaultNotebookPaperSize);

      final board = Document.blank(ids: SequentialIdGenerator());
      expect(PageStrip.of(board).isEmpty, isTrue);
    });
  });

  group('notebookDocument', () {
    test('one sheet, one layer, notebook profile and the cover', () {
      final doc = notebookDocument(
        title: 'Biology',
        size: const Vec2(400, 600),
        paper: 'dots',
        background: const ColorValue(0xFFFFF8E1),
        cover: 'stripes',
        coverColor: const ColorValue(0xFF2F6FED),
        ids: SequentialIdGenerator(),
      );
      expect(doc.root.profile, BoardProfile.notebook);
      expect(doc.root.title, 'Biology');
      expect(doc.root.cover, 'stripes');
      expect(doc.root.coverColor, const ColorValue(0xFF2F6FED));
      final page = doc.pages.single;
      expect(page.paperSize, const Vec2(400, 600));
      expect(page.paper, 'dots');
      expect(page.background, const ColorValue(0xFFFFF8E1));
      final layers = doc.childrenOf(page.id).toList();
      expect(layers, hasLength(1));
      expect(layers.single, isA<LayerNode>());
    });

    test(
      'defaults to an A4 sheet with the profile ruling; plain on request',
      () {
        final doc = notebookDocument(ids: SequentialIdGenerator());
        expect(doc.pages.single.paper, 'ruled.wide');
        expect(doc.pages.single.paperSize, defaultNotebookPaperSize);
        final plain = notebookDocument(
          plainPaper: true,
          ids: SequentialIdGenerator(),
        );
        expect(plain.pages.single.paper, isNull);
      },
    );
  });
}
