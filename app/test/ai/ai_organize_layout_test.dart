import 'package:board_app/ai/ai_organize.dart';
import 'package:board_app/ai/ai_organize_layout.dart';
import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fonts.dart';
import '../support/organize_pages.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadAppFonts);
  const area = Rect2.fromLTRB(36, 36, 559, 805);

  group('flowLayout', () {
    test('narrow blocks share a row and wrap at the right edge', () {
      final places = flowLayout([
        for (var i = 0; i < 5; i++) const FlowItem(width: 120, height: 120),
      ], area);
      expect(places.map((p) => p.topLeft.y).take(4).toSet(), {36.0});
      expect(places[1].topLeft.x, 36 + 120 + flowGap);
      expect(places[4].topLeft, const Vec2(36, 36 + 120 + flowGap));
    });

    test('a title takes a row of its own and a section opens a new row', () {
      final places = flowLayout([
        const FlowItem(width: 100, height: 30),
        const FlowItem(width: 523, height: 28, title: true, section: true),
        const FlowItem(width: 100, height: 30),
        const FlowItem(width: 100, height: 30, section: true),
      ], area);
      expect(places[1].topLeft.y, 36 + 30 + flowSectionGap);
      expect(places[2].topLeft.y, places[1].topLeft.y + 28 + flowUnderTitle);
      expect(places[3].topLeft.y, places[2].topLeft.y + 30 + flowSectionGap);
    });

    test(
      'a row that does not fit turns the sheet, and a title goes with it',
      () {
        final places = flowLayout([
          const FlowItem(width: 400, height: 600),
          const FlowItem(width: 523, height: 28, title: true, section: true),
          const FlowItem(width: 400, height: 150),
        ], area);
        expect(places[0].sheet, 0);
        expect(places[1].sheet, 1, reason: 'the title moves on with its row');
        expect(places[1].topLeft.y, area.top);
        expect(places[2].sheet, 1);
      },
    );

    test('on ruled paper rows start on rules and handwriting keeps its '
        'distance to them', () {
      const ruling = (origin: 75.8, pitch: 25.5);
      final places = flowLayout(
        [
          const FlowItem(width: 200, height: 40),
          const FlowItem(width: 200, height: 18, phase: 9),
          const FlowItem(width: 523, height: 28, title: true, section: true),
        ],
        area,
        ruling: ruling,
      );
      double offRule(double y) => (y - ruling.origin) % ruling.pitch;
      expect(offRule(places[0].topLeft.y), closeTo(0, 1e-6));
      expect(offRule(places[1].topLeft.y), closeTo(9, 1e-6));
      expect(
        offRule(places[2].topLeft.y + 28),
        anyOf(closeTo(0, 1e-6), closeTo(ruling.pitch, 1e-6)),
        reason: 'a title sits on a rule',
      );
    });
  });

  test('the ruling is read from the paper template', () {
    PageNode sheet(String paper) => PageNode(
      const NodeId('p'),
      Props(
        PageNode.createProps(
          order: 'a',
          name: 'P',
          paperSize: const Vec2(595.28, 841.89),
          paper: paper,
        ),
      ),
    );
    expect(paperRuling(sheet('ruled.wide'))?.pitch, closeTo(25.5, 0.05));
    expect(paperRuling(sheet('cornell'))?.pitch, closeTo(8 * 72 / 25.4, 0.05));
    expect(paperRuling(sheet('dots')), isNull);
    expect(paperRuling(sheet('blank')), isNull);
  });

  for (final sample in organizeSamples) {
    test('a realistic page (${sample.name}) comes out tidy: one sheet, '
        'inside the margins, nothing overlapping, one undo', () {
      final p = sample.build(StandardShapes.registry());
      final c = p.c;
      final paper = (c.document.node(c.pageId)! as PageNode).paperRect!;
      final pages = c.document.pages.length;
      final count = c.document.nodeCount;
      final blocks = pageBlocks(c, handwriting: p.handwriting);
      final numbers = <int>[];
      final sections = sample.answer(organizePrompt(blocks, numbers));
      expect(applyOrganize(c, blocks, numbers, sections), isTrue);

      expect(c.document.pages.length, pages, reason: 'it fitted before');
      final boxes = [
        for (final b in blocks) c.scene.boundsOfAll(b.nodes)!,
        for (final n in c.document.allNodes)
          if (n is ShapeNode && n.text.plainText.isNotEmpty)
            if (!blocks.any((b) => b.nodes.contains(n.id)))
              c.scene.boundsOf(n.id),
      ];
      for (final r in boxes) {
        expect(r.left, greaterThanOrEqualTo(paper.left), reason: '$r');
        expect(r.right, lessThanOrEqualTo(paper.right), reason: '$r');
        expect(r.bottom, lessThanOrEqualTo(paper.bottom), reason: '$r');
      }
      for (var i = 0; i < boxes.length; i++) {
        for (var j = i + 1; j < boxes.length; j++) {
          expect(
            boxes[i].deflate(0.5).overlaps(boxes[j].deflate(0.5)),
            isFalse,
            reason: '${boxes[i]} and ${boxes[j]}',
          );
        }
      }
      c.undo();
      expect(c.document.nodeCount, count);
      c.dispose();
    });
  }

  test('handwriting on ruled paper moves by whole rules', () {
    final sample = organizeSamples.firstWhere((s) => s.name == 'handwritten');
    final p = sample.build(StandardShapes.registry());
    final c = p.c;
    final pitch = paperRuling(c.document.node(c.pageId)! as PageNode)!.pitch;
    final blocks = pageBlocks(c, handwriting: p.handwriting);
    final before = {for (final b in blocks) b: b.bounds.top};
    final numbers = <int>[];
    final sections = sample.answer(organizePrompt(blocks, numbers));
    applyOrganize(c, blocks, numbers, sections);
    for (final b in blocks) {
      final dy = c.scene.boundsOfAll(b.nodes)!.top - before[b]!;
      final off = dy % pitch;
      expect(
        off,
        anyOf(closeTo(0, 0.01), closeTo(pitch, 0.01)),
        reason: '"${b.text}" moved $dy',
      );
    }
    c.dispose();
  });
}

extension on Rect2 {
  Rect2 deflate(double d) => inflate(-d);
}
