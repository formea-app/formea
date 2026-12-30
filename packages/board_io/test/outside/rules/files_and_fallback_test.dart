import 'package:board_core/board_core.dart';
import 'package:board_io/src/outside/outside_content.dart';
import 'package:board_io/src/outside/outside_notice.dart';
import 'package:test/test.dart';

import '../support.dart';

void main() {
  test('a drop of four files: picture and text laid out top to bottom, '
      'the board file listed to open, the PDF refused by name', () {
    final plan = interpret(fixture('file_drop').content);
    final nodes = nodesOf(plan);
    expect(nodes, hasLength(2));
    final image = nodes[0] as ImageNode;
    final text = nodes[1] as ShapeNode;
    expect((image.x, image.y, image.w, image.h), (0.0, 0.0, 300.0, 200.0));
    expect((text.x, text.y), (0.0, 224.0));
    expect(text.text.plainText, 'Buy milk\nCall Ana');
    expect(image.name, 'photo');
    expect([for (final d in plan.openAsDocuments) d.fileName], ['plan.board']);
    expect(plan.notices, [
      const OutsideNotice(
        kind: OutsideNoticeKind.unsupported,
        detail: 'report.pdf',
      ),
    ]);
    expect([for (final d in plan.decisions) d.rule], [3, 7, 8, 9]);
    expect(plan.inlineText, isNull);
  });

  test('a board file alone pastes nothing but is not empty', () {
    final plan = interpret(
      OutsideContent(
        items: [
          OutsideItem(
            forms: {'application/zip': utf8Bytes('PK')},
            fileName: 'X.BOARD',
          ),
        ],
        origin: OutsideOrigin.drop,
      ),
    );
    expect(plan.nodes, isEmpty);
    expect(plan.openAsDocuments, hasLength(1));
    expect(plan.isEmpty, isFalse);
  });

  test('a form nobody reads is refused by its type', () {
    final plan = interpretForms({'application/vnd.ms-excel': utf8Bytes('x')});
    expect(plan.isEmpty, isTrue);
    expect(plan.notices, [
      const OutsideNotice(
        kind: OutsideNoticeKind.unsupported,
        detail: 'application/vnd.ms-excel',
      ),
    ]);
  });

  test('an empty item gives nothing and says nothing', () {
    final plan = interpret(OutsideContent(items: [OutsideItem(forms: {})]));
    expect(plan.isEmpty, isTrue);
    expect(plan.notices, isEmpty);
    expect(plan.decisions.single.rule, 9);
  });

  test('several texts are text only: they go in at the caret joined', () {
    final plan = interpret(
      OutsideContent(
        items: [OutsideItem.text('first'), OutsideItem.text('second')],
      ),
    );
    expect(plan.inlineText, RichText.plain('first\nsecond'));
    final boxes = nodesOf(plan).cast<ShapeNode>();
    expect(boxes.last.y, greaterThan(boxes.first.y));
  });

  test('media types match without case or parameters', () {
    final plan = interpretForms({'Text/Plain; charset=UTF-8': utf8Bytes('hi')});
    expect((nodesOf(plan).single as ShapeNode).text.plainText, 'hi');
  });

  test('placeholder ids are unique and deterministic', () {
    final plan = interpret(
      OutsideContent(
        items: [
          OutsideItem.text('a'),
          OutsideItem(forms: {'image/png': png(4, 4)}),
          OutsideItem.text('b'),
        ],
      ),
    );
    expect(
      [for (final n in plan.nodes) n[K.id]],
      ['outside1', 'outside2', 'outside3'],
    );
    for (final n in plan.nodes) {
      expect(n.containsKey(K.parent), isFalse);
      expect(n.containsKey(K.order), isFalse);
    }
  });
}
