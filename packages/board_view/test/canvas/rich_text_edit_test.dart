import 'package:board_core/board_core.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/widgets.dart' hide RichText;
import 'package:flutter_test/flutter_test.dart';

void main() {
  const bold = TextRun('bold', bold: true);

  group('replacePlainText', () {
    final rich = RichText(const [TextRun('plain '), bold, TextRun(' end')]);

    test('an unchanged text is the same value', () {
      expect(identical(replacePlainText(rich, rich.plainText), rich), isTrue);
    });

    test('typing inside a run takes that run\'s style', () {
      final out = replacePlainText(rich, 'plain bolder end');
      expect(out.plainText, 'plain bolder end');
      expect(out.runs.map((r) => (r.text, r.bold)), [
        ('plain ', null),
        ('bolder', true),
        (' end', null),
      ]);
    });

    test('typing at the end of a run continues it', () {
      final out = replacePlainText(rich, 'plain bold! end');
      expect(out.runs[1].text, 'bold!');
      expect(out.runs[1].bold, isTrue);
    });

    test('typing at the very start takes the first run\'s style', () {
      final r = RichText(const [bold, TextRun(' tail')]);
      final out = replacePlainText(r, '>bold tail');
      expect(out.runs.first.text, '>bold');
      expect(out.runs.first.bold, isTrue);
    });

    test('deleting a whole run keeps the runs around it', () {
      final out = replacePlainText(rich, 'plain end');
      expect(out.plainText, 'plain end');
      expect(out.runs.any((r) => r.bold == true), isFalse);
    });

    test('a plain text stays plain', () {
      final out = replacePlainText(RichText.plain('abc'), 'abXc');
      expect(out, RichText.plain('abXc'));
    });

    test('undoing an edit gives back an equal value', () {
      final edited = replacePlainText(rich, 'plain bolder end');
      expect(replacePlainText(edited, rich.plainText), rich);
    });
  });

  group('BoardTextEditingController', () {
    const base = TextStyleSpec();

    test('styles each run and lays separators at their height', () {
      final text = BoardTextEditingController(
        rich: RichText(const [
          TextRun('Title\n---\n'),
          TextRun('body', italic: true),
        ]),
        base: base,
      );
      addTearDown(text.dispose);
      final span = text.buildTextSpan(
        context: _NoContext(),
        withComposing: false,
      );
      final children = span.children!.cast<TextSpan>();
      expect(children.map((s) => s.text).join(), 'Title\n---\nbody');
      final separator = children.firstWhere((s) => s.text == '---\n');
      expect(separator.style!.height, textSeparatorHeightFactor);
      final body = children.last;
      expect(body.style!.fontStyle, FontStyle.italic);
      expect(body.style!.height, textLineHeightFactor);
    });

    test('edit folds the field text into the rich text', () {
      final text = BoardTextEditingController(
        rich: RichText(const [bold]),
        base: base,
      );
      addTearDown(text.dispose);
      final out = text.edit('bolder');
      expect(out.runs.single.bold, isTrue);
      expect(text.rich, out);
    });
  });
}

final class _NoContext implements BuildContext {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
