import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

const measurer = FakeTextMeasurer();
const base = TextStyleSpec(fontSize: 10);

TextLayoutResult layout(
  Object text, {
  double maxWidth = double.infinity,
  HAlign align = HAlign.left,
  List<SectionStyle> sections = const [],
  TextStyleSpec style = base,
}) => measurer.layout(
  TextLayoutRequest(
    text: text is RichText ? text : RichText.plain(text as String),
    style: style,
    align: align,
    maxWidth: maxWidth,
    sectionStyles: sections,
  ),
);

List<String> texts(TextLayoutResult r) => [
  for (final l in r.lines) l.runs.map((run) => run.text).join(),
];

void main() {
  group('metrics', () {
    test('one line: 0.6 em per character, 1.3 em line, baseline at 1 em', () {
      final r = layout('hello');
      expect(r.width, closeTo(30, 1e-9));
      expect(r.height, closeTo(13, 1e-9));
      expect(r.lines, hasLength(1));
      final line = r.lines.single;
      expect(line.top, 0);
      expect(line.baseline, closeTo(10, 1e-9));
      expect(line.height, closeTo(13, 1e-9));
      expect(line.runs.single.text, 'hello');
      expect(line.runs.single.width, closeTo(30, 1e-9));
      expect(r.ruleOffsets, isEmpty);
    });

    test('bold characters are 0.65 em wide', () {
      final r = layout('abcd', style: base.copyWith(bold: true));
      expect(r.width, closeTo(26, 1e-9));
    });

    test('characters are code points, not UTF-16 units', () {
      expect(layout('a😀b').width, closeTo(18, 1e-9));
    });

    test('empty text is one empty line of the base size', () {
      final r = layout('');
      expect(r.lines, hasLength(1));
      expect(r.lines.single.runs, isEmpty);
      expect(r.height, closeTo(13, 1e-9));
      expect(r.width, 0);
    });

    test('the same request always gives the same layout', () {
      final a = layout('one two three four', maxWidth: 40);
      final b = layout('one two three four', maxWidth: 40);
      expect(texts(a), texts(b));
      expect(a.height, b.height);
    });
  });

  group('wrapping', () {
    test('greedy at spaces; a line that fits exactly is not wrapped', () {
      final r = layout('aa bb cc', maxWidth: 30);
      expect(texts(r), ['aa bb', 'cc']);
      expect(r.lines[0].width, closeTo(30, 1e-9));
      expect(r.lines[1].top, closeTo(13, 1e-9));
      expect(r.height, closeTo(26, 1e-9));
    });

    test('a word wider than the line breaks between characters', () {
      expect(texts(layout('abcdefgh', maxWidth: 25)), ['abcd', 'efgh']);
    });

    test('a long word after a short one starts on its own line', () {
      expect(texts(layout('a abcdefgh', maxWidth: 25)), ['a', 'abcd', 'efgh']);
    });

    test('the rest of a broken word shares its line with what follows', () {
      expect(texts(layout('abcdefg hi', maxWidth: 40)), ['abcdef', 'g hi']);
    });

    test('spaces at a wrap point and at the end are dropped', () {
      final r = layout('aa   bb  ', maxWidth: 20);
      expect(texts(r), ['aa', 'bb']);
      expect(r.lines[1].width, closeTo(12, 1e-9));
    });

    test('leading spaces are indentation', () {
      final r = layout('  aa');
      expect(texts(r), ['  aa']);
      expect(r.width, closeTo(24, 1e-9));
    });

    test('newlines split paragraphs; an empty paragraph is an empty line', () {
      final r = layout('a\n\nb');
      expect(texts(r), ['a', '', 'b']);
      expect(r.lines[2].top, closeTo(26, 1e-9));
      expect(r.height, closeTo(39, 1e-9));
    });

    test('a zero width puts one character per line', () {
      expect(texts(layout('abc', maxWidth: 0)), ['a', 'b', 'c']);
    });
  });

  group('alignment', () {
    test('center and right inside maxWidth', () {
      final c = layout('ab', maxWidth: 100, align: HAlign.center);
      expect(c.lines.single.x, closeTo(44, 1e-9));
      expect(c.lines.single.runs.single.x, closeTo(44, 1e-9));
      final r = layout('ab', maxWidth: 100, align: HAlign.right);
      expect(r.lines.single.x, closeTo(88, 1e-9));
    });

    test('justify lays out like left', () {
      final j = layout('aa bb cc', maxWidth: 30, align: HAlign.justify);
      expect(j.lines.map((l) => l.x), [0, 0]);
    });

    test('with no wrapping width, lines align inside the widest line', () {
      final r = layout('a\nabc', align: HAlign.center);
      expect(r.width, closeTo(18, 1e-9));
      expect(r.lines[0].x, closeTo(6, 1e-9));
      expect(r.lines[1].x, 0);
    });
  });

  group('sections', () {
    test('--- separates sections with a rule at the centre of 0.6 em', () {
      final r = layout(
        'Name\n---\nfield\n---\nop()',
        maxWidth: 100,
        align: HAlign.center,
        sections: const [
          SectionStyle(align: HAlign.center, bold: true),
          SectionStyle(align: HAlign.left),
        ],
      );
      expect(texts(r), ['Name', 'field', 'op()']);
      expect(r.ruleOffsets, hasLength(2));
      expect(r.ruleOffsets[0], closeTo(13 + 3, 1e-9));
      expect(r.lines[1].top, closeTo(19, 1e-9));
      expect(r.ruleOffsets[1], closeTo(19 + 13 + 3, 1e-9));
      expect(r.lines[2].top, closeTo(38, 1e-9));
      expect(r.height, closeTo(51, 1e-9));
      expect(r.lines[0].runs.single.style.bold, isTrue);
      expect(r.lines[0].width, closeTo(26, 1e-9));
      expect(r.lines[0].x, closeTo(37, 1e-9));
      expect(r.lines[1].x, 0);
      expect(r.lines[1].runs.single.style.bold, isFalse);
      expect(r.lines[2].x, closeTo((100 - 24) / 2, 1e-9));
    });

    test('only an exact --- paragraph is a separator', () {
      final r = layout('a\n--- \nb\n----');
      expect(texts(r), ['a', '---', 'b', '----']);
      expect(r.ruleOffsets, isEmpty);
    });
  });

  group('runs', () {
    test('per-run size and weight; the line takes its largest size', () {
      final r = layout(
        RichText([
          const TextRun('ab'),
          const TextRun('cd', bold: true, size: 20),
        ]),
      );
      final line = r.lines.single;
      expect(line.height, closeTo(26, 1e-9));
      expect(line.baseline, closeTo(20, 1e-9));
      expect(line.runs, hasLength(2));
      expect(line.runs[0].x, 0);
      expect(line.runs[0].width, closeTo(12, 1e-9));
      expect(line.runs[1].x, closeTo(12, 1e-9));
      expect(line.runs[1].width, closeTo(26, 1e-9));
      expect(line.runs[1].style.fontSize, 20);
    });

    test('a run override beats its section; code uses the mono font', () {
      const bold = SectionStyle(bold: true);
      final s = resolveTextRunStyle(
        base,
        const TextRun('x', bold: false),
        bold,
      );
      expect(s.bold, isFalse);
      expect(resolveTextRunStyle(base, const TextRun('x'), bold).bold, isTrue);
      final code = resolveTextRunStyle(base, const TextRun('x', code: true));
      expect(code.font, codeFontFamily);
    });

    test('section styles compare by value', () {
      SectionStyle make(HAlign? align, {bool? bold}) =>
          SectionStyle(align: align, bold: bold);
      expect(make(HAlign.center, bold: true), make(HAlign.center, bold: true));
      expect(
        make(HAlign.center, bold: true).hashCode,
        make(HAlign.center, bold: true).hashCode,
      );
      expect(make(HAlign.center), isNot(make(HAlign.left)));
      expect(make(null, bold: true), isNot(make(null)));
    });

    test('an empty paragraph takes the size of the run it sits in', () {
      final r = layout(RichText([const TextRun('a\n\nb', size: 20)]));
      expect(r.lines[1].height, closeTo(26, 1e-9));
    });

    test('runs wrap across lines keeping their styles', () {
      final r = layout(
        RichText([const TextRun('aa '), const TextRun('bb cc', italic: true)]),
        maxWidth: 30,
      );
      expect(texts(r), ['aa bb', 'cc']);
      expect(r.lines[0].runs.map((x) => x.text), ['aa ', 'bb']);
      expect(r.lines[1].runs.single.style.italic, isTrue);
    });
  });
}
