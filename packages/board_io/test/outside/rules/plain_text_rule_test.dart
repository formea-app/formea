import 'package:board_core/board_core.dart';
import 'package:board_io/src/outside/outside_content.dart';
import 'package:board_io/src/outside/outside_notice.dart';
import 'package:board_io/src/outside/outside_plan.dart';
import 'package:test/test.dart';

import '../support.dart';

ShapeNode _box(OutsidePlan plan) => nodesOf(plan).single as ShapeNode;

void main() {
  test('one text box in the text role, growing with its text', () {
    final plan = interpret(OutsideContent.plainText('Hello'));
    final box = _box(plan);
    expect(box.shape, 'basic.text');
    expect(box.textFit, TextFit.grow);
    expect(box.textAlign, HAlign.left);
    expect(box.textVAlign, VAlign.top);
    expect(box.fill, const NoFill());
    expect(box.stroke.color, isNull);
    expect(box.textStyle.fontSize, 18);
    expect(box.h, 40);
    expect((box.x, box.y), (0.0, 0.0));
    expect(plan.inlineText, RichText.plain('Hello'));
    expect(box.w, 70);
  });

  test('the width is the widest line, capped at maxTextWidth', () {
    final plan = interpret(
      OutsideContent.plainText('short\n${'w' * 200}\nshort'),
    );
    expect(_box(plan).w, 420);
    final narrow = interpret(
      OutsideContent.plainText('x' * 200),
      const OutsideOptions(
        viewportWidth: 1000,
        viewportHeight: 1000,
        maxTextWidth: 120,
      ),
    );
    expect(_box(narrow).w, 120);
  });

  test('line endings are normalised, one trailing newline dropped, tabs '
      'kept, invisible controls removed', () {
    final plan = interpret(
      OutsideContent.plainText('a\r\nb\rc\td\u0000e\u0007\n\n'),
    );
    expect(_box(plan).text.plainText, 'a\nb\nc\tde\n');
  });

  test('more than 20 000 characters are cut there, with a notice', () {
    final plan = interpret(OutsideContent.plainText('é' * 20005));
    expect(_box(plan).text.plainText, 'é' * 20000);
    expect(plan.notices, [
      const OutsideNotice(kind: OutsideNoticeKind.textTruncated),
    ]);
    final exact = interpret(OutsideContent.plainText('😀' * 20000));
    expect(_box(exact).text.plainText.runes.length, 20000);
    expect(exact.notices, isEmpty);
  });

  test('malformed UTF-8 never fails', () {
    final plan = interpretForms({'text/plain': utf8Bytes('ok ')..last = 0xC3});
    expect(_box(plan).text.plainText, 'ok�');
  });

  test('a blank text is decided with nothing and no notice', () {
    final plan = interpret(OutsideContent.plainText(' \n\t '));
    expect(plan.isEmpty, isTrue);
    expect(plan.notices, isEmpty);
    expect(plan.inlineText, isNull);
  });

  test('with a measurer the height is measured too', () {
    final plan = interpret(
      OutsideContent.plainText('one\ntwo\nthree'),
      const OutsideOptions(
        viewportWidth: 1000,
        viewportHeight: 1000,
        measurer: FakeTextMeasurer(),
      ),
    );
    expect(_box(plan).h, closeTo(3 * 1.3 * 18 + 16, 1e-6));
  });

  test('the profile and the caller\'s text style decide the look', () {
    final diagram = interpret(
      OutsideContent.plainText('x'),
      const OutsideOptions(
        viewportWidth: 1000,
        viewportHeight: 1000,
        profile: BoardProfile.diagram,
      ),
    );
    expect(_box(diagram).textStyle.fontSize, 14);
    final themed = interpret(
      OutsideContent.plainText('x'),
      const OutsideOptions(
        viewportWidth: 1000,
        viewportHeight: 1000,
        textProps: {K.fill: 'none', K.stroke: 'none', K.tColor: '#2F6FED'},
      ),
    );
    expect(_box(themed).textStyle.color, ColorValue.fromJson('#2F6FED'));
  });
}
