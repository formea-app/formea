library;

import 'dart:math' as math;

import '../shape/shape_def.dart';
import '../values/rich_text.dart';
import '../values/text.dart';
import 'text_measurer.dart';

const String codeFontFamily = 'JetBrains Mono';

TextStyleSpec resolveTextRunStyle(
  TextStyleSpec base,
  TextRun run, [
  SectionStyle? section,
]) {
  final size = run.size;
  return TextStyleSpec(
    font: run.code == true ? codeFontFamily : base.font,
    fontSize: (size != null && size.isFinite && size > 0)
        ? size
        : base.fontSize,
    color: run.color ?? base.color,
    bold: run.bold ?? section?.bold ?? base.bold,
    italic: run.italic ?? section?.italic ?? base.italic,
    underline: run.underline ?? base.underline,
    strike: run.strike ?? base.strike,
  );
}

final class FakeTextMeasurer implements TextMeasurer {
  const FakeTextMeasurer();

  static const double charWidthFactor = 0.6;

  static const double boldCharWidthFactor = 0.65;

  static const double lineHeightFactor = 1.3;

  static const double baselineFactor = 1.0;

  static const double separatorHeightFactor = 0.6;

  static const double _epsilon = 1e-6;

  static double charWidth(TextStyleSpec style) =>
      style.fontSize * (style.bold ? boldCharWidthFactor : charWidthFactor);

  @override
  TextLayoutResult layout(TextLayoutRequest request) {
    final base = request.style;
    final maxWidth = request.maxWidth.isNaN
        ? double.infinity
        : math.max(0.0, request.maxWidth);
    final paragraphs = _splitParagraphs(request.text);

    final pending = <_PendingLine>[];
    final rules = <double>[];
    var top = 0.0;
    var section = 0;
    var cutsWord = false;

    for (final paragraph in paragraphs) {
      if (paragraph.isSeparator) {
        final h = base.fontSize * separatorHeightFactor;
        rules.add(top + h / 2);
        top += h;
        section++;
        continue;
      }
      final sectionStyle = section < request.sectionStyles.length
          ? request.sectionStyles[section]
          : null;
      final align = sectionStyle?.align ?? request.align;
      final styles = Map<TextRun, TextStyleSpec>.identity();
      TextStyleSpec styleOf(TextRun run) => styles.putIfAbsent(
        run,
        () => resolveTextRunStyle(base, run, sectionStyle),
      );
      final glyphs = [
        for (final g in paragraph.glyphs)
          _Glyph(g.rune, styleOf(g.run), charWidth(styleOf(g.run))),
      ];
      final emptyStyle = paragraph.run == null ? base : styleOf(paragraph.run!);
      for (final line in _wrap(glyphs, maxWidth)) {
        var size = 0.0;
        for (final g in line.glyphs) {
          if (g.style.fontSize > size) size = g.style.fontSize;
        }
        if (line.glyphs.isEmpty) size = emptyStyle.fontSize;
        final height = size * lineHeightFactor;
        pending.add(
          _PendingLine(line, top, size * baselineFactor, height, align),
        );
        cutsWord |= line.cutsWord;
        top += height;
      }
    }

    var widest = 0.0;
    for (final p in pending) {
      if (p.line.width > widest) widest = p.line.width;
    }
    final alignWidth = maxWidth.isFinite ? maxWidth : widest;
    final lines = <LaidOutLine>[
      for (final p in pending) _finish(p, alignWidth),
    ];
    return TextLayoutResult(
      width: widest,
      height: top,
      lines: List.unmodifiable(lines),
      ruleOffsets: List.unmodifiable(rules),
      cutsWord: cutsWord,
    );
  }

  static LaidOutLine _finish(_PendingLine p, double alignWidth) {
    final x = switch (p.align) {
      HAlign.left || HAlign.justify => 0.0,
      HAlign.center => (alignWidth - p.line.width) / 2,
      HAlign.right => alignWidth - p.line.width,
    };
    final runs = <LaidOutRun>[];
    final glyphs = p.line.glyphs;
    var start = 0;
    var runX = x;
    while (start < glyphs.length) {
      final style = glyphs[start].style;
      var end = start;
      var width = 0.0;
      final codes = <int>[];
      while (end < glyphs.length && glyphs[end].style == style) {
        codes.add(glyphs[end].rune);
        width += glyphs[end].width;
        end++;
      }
      runs.add(
        LaidOutRun(
          text: String.fromCharCodes(codes),
          style: style,
          x: runX,
          width: width,
        ),
      );
      runX += width;
      start = end;
    }
    return LaidOutLine(
      top: p.top,
      baseline: p.top + p.baseline,
      height: p.height,
      x: x,
      width: p.line.width,
      runs: List.unmodifiable(runs),
    );
  }

  static List<_Line> _wrap(List<_Glyph> glyphs, double maxWidth) {
    final lines = <_Line>[];
    var cur = <_Glyph>[];
    var curW = 0.0;
    var atParagraphStart = true;
    List<_Glyph>? spaces;
    var spacesW = 0.0;

    void breakLine({bool cutsWord = false}) {
      lines.add(_Line(cur, curW, cutsWord: cutsWord));
      cur = <_Glyph>[];
      curW = 0;
      spaces = null;
      spacesW = 0;
    }

    var i = 0;
    while (i < glyphs.length) {
      final isSpace = glyphs[i].rune == _space;
      var j = i;
      var w = 0.0;
      while (j < glyphs.length && (glyphs[j].rune == _space) == isSpace) {
        w += glyphs[j].width;
        j++;
      }
      final token = glyphs.sublist(i, j);
      i = j;
      if (isSpace) {
        if (atParagraphStart) {
          cur.addAll(token);
          curW += w;
        } else if (cur.isNotEmpty) {
          spaces = token;
          spacesW = w;
        }
        continue;
      }
      atParagraphStart = false;
      if (cur.isNotEmpty && curW + spacesW + w > maxWidth + _epsilon) {
        breakLine();
      }
      if (curW + spacesW + w <= maxWidth + _epsilon) {
        if (spaces != null) cur.addAll(spaces!);
        cur.addAll(token);
        curW += spacesW + w;
        spaces = null;
        spacesW = 0;
        continue;
      }
      for (final g in token) {
        if (cur.isNotEmpty && curW + g.width > maxWidth + _epsilon) {
          breakLine(cutsWord: !endsWord(cur.last.rune) && !endsWord(g.rune));
        }
        cur.add(g);
        curW += g.width;
      }
    }
    lines.add(_Line(cur, curW));
    return lines;
  }

  static List<_Paragraph> _splitParagraphs(RichText text) {
    final out = <_Paragraph>[];
    var current = _Paragraph(text.runs.isEmpty ? null : text.runs.first);
    for (final run in text.runs) {
      for (final rune in run.text.runes) {
        if (rune == _newline) {
          out.add(current);
          current = _Paragraph(run);
        } else {
          current.glyphs.add((rune: rune, run: run));
        }
      }
    }
    out.add(current);
    return out;
  }

  static const int _space = 0x20;
  static const int _newline = 0x0A;
}

final class _Paragraph {
  _Paragraph(this.run);

  final TextRun? run;
  final List<({int rune, TextRun run})> glyphs = [];

  bool get isSeparator =>
      glyphs.length == sectionSeparator.length &&
      String.fromCharCodes([for (final g in glyphs) g.rune]) ==
          sectionSeparator;
}

final class _Glyph {
  const _Glyph(this.rune, this.style, this.width);
  final int rune;
  final TextStyleSpec style;
  final double width;
}

final class _Line {
  const _Line(this.glyphs, this.width, {this.cutsWord = false});
  final List<_Glyph> glyphs;
  final double width;

  final bool cutsWord;
}

final class _PendingLine {
  const _PendingLine(
    this.line,
    this.top,
    this.baseline,
    this.height,
    this.align,
  );
  final _Line line;
  final double top;
  final double baseline;
  final double height;
  final HAlign align;
}
