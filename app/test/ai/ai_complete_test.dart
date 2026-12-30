import 'package:board_app/ai/ai_complete.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EditorController c;
  setUp(
    () => c = EditorController(
      document: Document.blank(profile: BoardProfile.board),
      shapes: StandardShapes.registry(),
    ),
  );
  tearDown(() => c.dispose());

  NodeId shape(String text) => c.insertShape(
    'basic.rect',
    props: {K.text: RichText.plain(text).toJson()},
  );

  test('the target is one selected shape with text', () {
    final a = shape('Once upon a time');
    expect(completeTarget(c)?.id, a);
    final b = shape('');
    expect(completeTarget(c), isNull, reason: 'no text');
    c.select([a, b]);
    expect(completeTarget(c), isNull, reason: 'two selected');
    c.select([a]);
    expect(completePrompt(c, completeTarget(c)!), 'Once upon a time');
  });

  test('the answer is appended in one step that one undo takes back', () {
    final a = shape('Once upon a time');
    final revision = c.document.revision;
    expect(applyComplete(c, a, '  there was a fox. '), isTrue);
    expect(c.document.revision, revision + 1);
    expect(
      (c.document.node(a)! as ShapeNode).text.plainText,
      'Once upon a time there was a fox.',
    );
    c.undo();
    expect(
      (c.document.node(a)! as ShapeNode).text.plainText,
      'Once upon a time',
    );
  });

  test('an answer of several paragraphs starts on a new line', () {
    final a = shape('Plan');
    applyComplete(c, a, 'Step one.\nStep two.');
    expect(
      (c.document.node(a)! as ShapeNode).text.plainText,
      'Plan\nStep one.\nStep two.',
    );
    expect(applyComplete(c, a, '   '), isFalse);
  });
}
