import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_view/src/render/fonts.dart';
import 'package:board_view/src/render/text_layout.dart';
import 'package:board_view/src/render/text_paragraphs.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_support.dart';

const double lh14 = 18;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBoardFontsForTest);

  TextLayoutRequest req(
    Object text, {
    double maxWidth = double.infinity,
    HAlign align = HAlign.left,
    TextStyleSpec style = const TextStyleSpec(),
    List<SectionStyle> sections = const [],
  }) => TextLayoutRequest(
    text: text is RichText ? text : RichText.plain(text as String),
    style: style,
    align: align,
    maxWidth: maxWidth,
    sectionStyles: sections,
  );

  test('says when a line ends inside a word', () {
    final m = FlutterTextMeasurer();
    for (final (text, width, cut) in [
      ('a relationship here', 60.0, true),
      ('a relationship here', 90.0, false),
      ('associative', 60.0, true),
      ('associative\ntwo', 200.0, false),
      ('Well-considered', 80.0, false),
      ('Well-considered', 60.0, true),
      ('read/write', 60.0, false),
      ('get(value):int', 60.0, true),
      ('明日の会議の', 30.0, false),
      ('สวัสดีครับผม', 60.0, false),
      ('a b c d e f', 20.0, false),
    ]) {
      expect(
        m.layout(req(text, maxWidth: width)).cutsWord,
        cut,
        reason: '$text in $width',
      );
    }
  });

  group('BoardFonts', () {
    test('resolve maps known ids and falls back to Inter', () {
      expect(BoardFonts.resolve('Inter'), 'Inter');
      expect(BoardFonts.resolve('JetBrains Mono'), 'JetBrains Mono');
      expect(BoardFonts.resolve('jetbrains-mono'), 'JetBrains Mono');
      expect(BoardFonts.resolve('caveat'), 'Caveat');
      expect(BoardFonts.resolve('Helvetica'), 'Inter');
      expect(BoardFonts.engineFamily('Arial'), 'packages/board_view/Inter');
    });

    test('the bundled fonts are the ones measured (not the test font)', () {
      final m = FlutterTextMeasurer();
      final narrow = m.layout(req('iiiiiiiiii')).width;
      final wide = m.layout(req('MMMMMMMMMM')).width;
      expect(narrow, lessThan(wide * 0.5));
      const mono = TextStyleSpec(font: 'JetBrains Mono');
      expect(
        m.layout(req('iiiiiiiiii', style: mono)).width,
        moreOrLessEquals(m.layout(req('MMMMMMMMMM', style: mono)).width),
      );
    });
  });

  group('FlutterTextMeasurer', () {
    test(
      'lines are 1.3 × the font size (rounded) and stacked without gaps',
      () {
        final m = FlutterTextMeasurer();
        final r = m.layout(req('one\ntwo\n\nfour'));
        expect(r.lines, hasLength(4));
        for (var i = 0; i < r.lines.length; i++) {
          expect(r.lines[i].height, lh14);
          expect(r.lines[i].top, i * lh14);
          expect(r.lines[i].baseline, greaterThan(r.lines[i].top));
          expect(
            r.lines[i].baseline,
            lessThan(r.lines[i].top + r.lines[i].height),
          );
        }
        expect(r.height, 4 * lh14);
        expect(r.lines[2].runs, isEmpty);
        expect(
          [for (final l in r.lines) l.runs.map((x) => x.text).join()],
          ['one', 'two', '', 'four'],
        );
      },
    );

    test('an empty text is one empty line', () {
      final r = FlutterTextMeasurer().layout(req(''));
      expect(r.lines, hasLength(1));
      expect(r.height, lh14);
      expect(r.width, 0);
    });

    test('wrapping respects the width and keeps words whole', () {
      final m = FlutterTextMeasurer();
      const text = 'The quick brown fox jumps over the lazy dog';
      final r = m.layout(req(text, maxWidth: 100));
      expect(r.lines.length, greaterThan(2));
      for (final l in r.lines) {
        expect(l.width, lessThanOrEqualTo(100 + 1e-6));
        expect(l.runs.single.text.startsWith(' '), isFalse);
        expect(l.runs.single.text.endsWith(' '), isFalse);
      }
      expect(r.lines.map((l) => l.runs.single.text).join(' '), text);
    });

    test('alignment inside a finite width', () {
      final m = FlutterTextMeasurer();
      final left = m.layout(req('abc', maxWidth: 200)).lines.single;
      final centre = m
          .layout(req('abc', maxWidth: 200, align: HAlign.center))
          .lines
          .single;
      final right = m
          .layout(req('abc', maxWidth: 200, align: HAlign.right))
          .lines
          .single;
      expect(left.x, moreOrLessEquals(0));
      expect(
        centre.x,
        moreOrLessEquals((200 - centre.width) / 2, epsilon: 0.01),
      );
      expect(right.x, moreOrLessEquals(200 - right.width, epsilon: 0.01));
    });

    test('unbounded text aligns inside its widest line', () {
      final m = FlutterTextMeasurer();
      final r = m.layout(req('a\nwide line', align: HAlign.center));
      expect(r.width, r.lines[1].width);
      expect(r.lines[1].x, moreOrLessEquals(0, epsilon: 0.01));
      expect(
        r.lines[0].x,
        moreOrLessEquals((r.width - r.lines[0].width) / 2, epsilon: 0.01),
      );
    });

    test('sections: separators make rules and take 0.6 × size', () {
      final m = FlutterTextMeasurer();
      final r = m.layout(
        req(
          'Name\n---\nfield: int\n---\nrun()',
          maxWidth: 160,
          align: HAlign.left,
          sections: const [
            SectionStyle(align: HAlign.center, bold: true),
            SectionStyle(align: HAlign.left),
          ],
        ),
      );
      const lh = lh14;
      const sep = 14 * 0.6;
      expect(r.lines, hasLength(3));
      expect(r.ruleOffsets, hasLength(2));
      expect(r.ruleOffsets[0], moreOrLessEquals(lh + sep / 2, epsilon: 1e-3));
      expect(
        r.ruleOffsets[1],
        moreOrLessEquals(2 * lh + sep + sep / 2, epsilon: 1e-3),
      );
      expect(r.height, moreOrLessEquals(3 * lh + 2 * sep, epsilon: 1e-3));
      expect(r.lines[0].runs.single.style.bold, isTrue);
      expect(
        r.lines[0].x,
        moreOrLessEquals((160 - r.lines[0].width) / 2, epsilon: 0.01),
      );
      expect(r.lines[1].runs.single.style.bold, isFalse);
      expect(r.lines[1].x, moreOrLessEquals(0));
      expect(r.lines[1].top, moreOrLessEquals(lh + sep, epsilon: 1e-3));
    });

    test('consecutive separators leave an empty section', () {
      final r = FlutterTextMeasurer().layout(req('A\n---\n---\nB'));
      expect(r.lines, hasLength(2));
      expect(r.ruleOffsets, hasLength(2));
      expect(r.ruleOffsets[1] - r.ruleOffsets[0], moreOrLessEquals(14 * 0.6));
    });

    test('runs carry their resolved styles and positions', () {
      final m = FlutterTextMeasurer();
      final text = RichText([
        const TextRun('plain '),
        const TextRun('bold', bold: true),
        const TextRun(' code', code: true),
      ]);
      final line = m.layout(req(text)).lines.single;
      expect(line.runs.map((r) => r.text).toList(), [
        'plain ',
        'bold',
        ' code',
      ]);
      expect(line.runs[1].style.bold, isTrue);
      expect(line.runs[2].style.font, 'JetBrains Mono');
      expect(line.runs[0].x, moreOrLessEquals(0));
      for (var i = 1; i < line.runs.length; i++) {
        expect(
          line.runs[i].x,
          moreOrLessEquals(
            line.runs[i - 1].x + line.runs[i - 1].width,
            epsilon: 0.01,
          ),
        );
      }
      final big = m.layout(
        req(RichText(const [TextRun('a'), TextRun('B', size: 30)])),
      );
      expect(big.lines.single.height, (30 * 1.3).roundToDouble());
    });

    test('lines and runs agree with a TextPainter of the same text', () {
      const text = 'Hello wonderful world of boards';
      final r = FlutterTextMeasurer().layout(req(text, maxWidth: 120));
      final painter = TextPainter(
        text: const TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: BoardFonts.inter,
            package: BoardFonts.package,
            fontSize: 14,
            height: 1.3,
            leadingDistribution: TextLeadingDistribution.even,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 120);
      final metrics = painter.computeLineMetrics();
      expect(r.lines, hasLength(metrics.length));
      for (var i = 0; i < metrics.length; i++) {
        expect(
          r.lines[i].width,
          moreOrLessEquals(metrics[i].width, epsilon: 0.01),
        );
        expect(
          r.lines[i].baseline,
          moreOrLessEquals(metrics[i].baseline, epsilon: 0.01),
        );
      }
      expect(r.height, moreOrLessEquals(painter.height, epsilon: 0.01));
      painter.dispose();
    });

    test('paragraphFor returns the paragraph that was measured', () {
      final m = FlutterTextMeasurer();
      final request = req('abc def', maxWidth: 30);
      final measured = m.layout(request);
      final p = m.paragraphFor(request);
      expect(identical(p.result, measured), isTrue);
      expect(p.blocks.single.paragraph.numberOfLines, measured.lines.length);
      expect(m.cache.builds, 1);
    });
  });

  group('ParagraphCache', () {
    test('keys on text, style, width, alignment and section styles', () {
      final cache = ParagraphCache();
      cache.obtain(req('a'));
      cache.obtain(req('a'));
      expect(cache.builds, 1);
      cache.obtain(req('a', maxWidth: 50));
      cache.obtain(req('a', align: HAlign.center));
      cache.obtain(req('a', style: const TextStyleSpec(bold: true)));
      cache.obtain(req('a', sections: const [SectionStyle(bold: true)]));
      cache.obtain(req('b'));
      expect(cache.builds, 6);
      cache.obtain(req('a', sections: const [SectionStyle(bold: true)]));
      expect(cache.builds, 6);
    });

    test('evicts the least recently used entry and disposes it', () {
      final cache = ParagraphCache(capacity: 2);
      final a = cache.obtain(req('a'));
      cache.obtain(req('b'));
      cache.obtain(req('a'));
      final c = cache.obtain(req('c'));
      expect(cache.length, 2);
      expect(a.isDisposed, isFalse);
      expect(c.isDisposed, isFalse);
      cache.obtain(req('d'));
      expect(a.isDisposed, isTrue);
      cache.clear();
      expect(c.isDisposed, isTrue);
      expect(cache.length, 0);
    });
  });

  test('uiTextStyle names the engine family of the package', () {
    final s = uiTextStyle(const TextStyleSpec(font: 'Caveat'));
    expect(s.toString(), contains('packages/board_view/Caveat'));
    expect(ui.FontWeight.w700, isNotNull);
  });
}
