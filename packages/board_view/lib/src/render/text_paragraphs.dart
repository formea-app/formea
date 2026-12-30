library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';

import 'convert.dart';
import 'fonts.dart';

const double textLineHeightFactor = 1.3;

const double textSeparatorHeightFactor = 0.6;

final class TextBlock {
  const TextBlock(this.paragraph, this.top);

  final ui.Paragraph paragraph;

  final double top;
}

final class TextParagraphs {
  TextParagraphs(this.result, this.blocks);

  final TextLayoutResult result;

  final List<TextBlock> blocks;

  bool _disposed = false;

  bool get isDisposed => _disposed;

  void paint(ui.Canvas canvas, ui.Offset origin) {
    assert(!_disposed, 'TextParagraphs painted after it was disposed');
    for (final b in blocks) {
      canvas.drawParagraph(b.paragraph, origin.translate(0, b.top));
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final b in blocks) {
      b.paragraph.dispose();
    }
  }
}

ui.TextStyle uiTextStyle(TextStyleSpec style) {
  final decorations = <ui.TextDecoration>[
    if (style.underline) ui.TextDecoration.underline,
    if (style.strike) ui.TextDecoration.lineThrough,
  ];
  return ui.TextStyle(
    color: toUiColor(style.color),
    decoration: decorations.isEmpty
        ? null
        : ui.TextDecoration.combine(decorations),
    decorationColor: toUiColor(style.color),
    fontWeight: style.bold ? ui.FontWeight.w700 : ui.FontWeight.w400,
    fontStyle: style.italic ? ui.FontStyle.italic : ui.FontStyle.normal,
    fontFamily: BoardFonts.engineFamily(style.font),
    fontSize: style.fontSize,
    height: textLineHeightFactor,
    leadingDistribution: ui.TextLeadingDistribution.even,
  );
}

TextParagraphs buildTextParagraphs(TextLayoutRequest request) {
  final base = request.style;
  final maxWidth = request.maxWidth.isNaN
      ? double.infinity
      : math.max(0.0, request.maxWidth);
  final items = _sections(_splitParagraphs(request.text));

  final built = <_Built>[];
  for (final item in items) {
    if (item is _Section) {
      final style = item.index < request.sectionStyles.length
          ? request.sectionStyles[item.index]
          : null;
      built.add(_buildSection(item, base, style, request.align, maxWidth));
    }
  }

  if (!maxWidth.isFinite) {
    var widest = 0.0;
    for (final b in built) {
      widest = math.max(widest, b.paragraph.longestLine);
    }
    for (final b in built) {
      if (b.align == HAlign.center || b.align == HAlign.right) {
        _layoutAtContentWidth(b.paragraph, widest, b.hardLines);
      }
    }
  }

  final lines = <LaidOutLine>[];
  final rules = <double>[];
  final blocks = <TextBlock>[];
  var cutsWord = false;
  var top = 0.0;
  var next = 0;
  for (final item in items) {
    if (item is _Separator) {
      final h = base.fontSize * textSeparatorHeightFactor;
      rules.add(top + h / 2);
      top += h;
      continue;
    }
    final b = built[next++];
    blocks.add(TextBlock(b.paragraph, top));
    lines.addAll(_lines(b, top, maxWidth, onCutWord: () => cutsWord = true));
    top += b.paragraph.height;
  }
  var width = 0.0;
  for (final l in lines) {
    width = math.max(width, l.width);
  }
  return TextParagraphs(
    TextLayoutResult(
      width: width,
      height: top,
      lines: List.unmodifiable(lines),
      ruleOffsets: List.unmodifiable(rules),
      cutsWord: cutsWord,
    ),
    List.unmodifiable(blocks),
  );
}

void _layoutAtContentWidth(
  ui.Paragraph paragraph,
  double width,
  int lineCount,
) {
  for (final slack in const [1e-3, 1e-2, 0.05, 0.25, 1.0]) {
    paragraph.layout(ui.ParagraphConstraints(width: width + slack));
    if (paragraph.numberOfLines == lineCount) return;
  }
  paragraph.layout(ui.ParagraphConstraints(width: width.ceilToDouble() + 2));
}

final class _Built {
  _Built(this.paragraph, this.text, this.spans, this.align, this.hardLines);

  final ui.Paragraph paragraph;

  final int hardLines;
  final String text;
  final List<_Span> spans;
  final HAlign align;
}

final class _Span {
  _Span(this.start, this.end, this.style);

  final int start;
  final int end;
  final TextStyleSpec style;
}

_Built _buildSection(
  _Section section,
  TextStyleSpec base,
  SectionStyle? sectionStyle,
  HAlign requestAlign,
  double maxWidth,
) {
  final align = sectionStyle?.align ?? requestAlign;
  final styles = Map<TextRun, TextStyleSpec>.identity();
  TextStyleSpec styleOf(TextRun? run) => run == null
      ? resolveTextRunStyle(base, const TextRun(''), sectionStyle)
      : styles.putIfAbsent(
          run,
          () => resolveTextRunStyle(base, run, sectionStyle),
        );

  final first = styleOf(section.paragraphs.first.run);
  final builder = ui.ParagraphBuilder(
    ui.ParagraphStyle(
      textAlign: switch (align) {
        HAlign.left => ui.TextAlign.left,
        HAlign.center => ui.TextAlign.center,
        HAlign.right => ui.TextAlign.right,
        HAlign.justify => ui.TextAlign.justify,
      },
      textDirection: ui.TextDirection.ltr,
      fontFamily: BoardFonts.engineFamily(first.font),
      fontSize: first.fontSize,
      fontWeight: first.bold ? ui.FontWeight.w700 : ui.FontWeight.w400,
      fontStyle: first.italic ? ui.FontStyle.italic : ui.FontStyle.normal,
      height: textLineHeightFactor,
      textHeightBehavior: const ui.TextHeightBehavior(
        leadingDistribution: ui.TextLeadingDistribution.even,
      ),
    ),
  );
  final buffer = StringBuffer();
  final spans = <_Span>[];
  void add(String text, TextStyleSpec style) {
    if (text.isEmpty) return;
    builder
      ..pushStyle(uiTextStyle(style))
      ..addText(text)
      ..pop();
    final start = buffer.length;
    buffer.write(text);
    spans.add(_Span(start, buffer.length, style));
  }

  for (var i = 0; i < section.paragraphs.length; i++) {
    final p = section.paragraphs[i];
    if (i > 0) add('\n', styleOf(p.run));
    for (final piece in p.pieces) {
      add(piece.text, styleOf(piece.run));
    }
  }
  final paragraph = builder.build()
    ..layout(ui.ParagraphConstraints(width: maxWidth));
  return _Built(
    paragraph,
    buffer.toString(),
    spans,
    align,
    section.paragraphs.length,
  );
}

List<LaidOutLine> _lines(
  _Built b,
  double top,
  double maxWidth, {
  required void Function() onCutWord,
}) {
  final p = b.paragraph;
  final metrics = p.computeLineMetrics();
  final text = b.text;
  if (metrics.isEmpty) {
    final x = !maxWidth.isFinite
        ? 0.0
        : switch (b.align) {
            HAlign.center => maxWidth / 2,
            HAlign.right => maxWidth,
            HAlign.left || HAlign.justify => 0.0,
          };
    return [
      LaidOutLine(
        top: top,
        baseline: top + p.alphabeticBaseline,
        height: p.height,
        x: x,
        width: 0,
        runs: const [],
      ),
    ];
  }
  final out = <LaidOutLine>[];
  var lineTop = top;
  var cursor = 0;
  for (var i = 0; i < metrics.length; i++) {
    final m = metrics[i];
    var start = cursor;
    var end = text.length;
    if (i < metrics.length - 1) {
      final r = p.getLineBoundary(ui.TextPosition(offset: cursor));
      start = math.min(math.max(r.start, cursor), text.length);
      end = math.min(math.max(r.end, start), text.length);
      if (end > start && text.codeUnitAt(end - 1) == _newline) {
        cursor = end;
      } else if (end < text.length && text.codeUnitAt(end) == _newline) {
        cursor = end + 1;
      } else {
        cursor = end;
        if (_isInsideWord(p, text, end)) onCutWord();
      }
    }
    out.add(
      LaidOutLine(
        top: lineTop,
        baseline: top + m.baseline,
        height: m.height,
        x: m.left,
        width: m.width,
        runs: _runs(b, start, _contentEnd(text, start, end)),
      ),
    );
    lineTop += m.height;
  }
  return out;
}

bool _isInsideWord(ui.Paragraph p, String text, int offset) {
  if (offset <= 0 || offset >= text.length) return false;
  final before = text.codeUnitAt(offset - 1), after = text.codeUnitAt(offset);
  for (final c in [before, after]) {
    if (c == _space || c == _tab || endsWord(c)) return false;
  }
  final word = p.getWordBoundary(ui.TextPosition(offset: offset));
  return word.start < offset && offset < word.end;
}

int _contentEnd(String text, int start, int end) {
  var e = end;
  while (e > start) {
    final c = text.codeUnitAt(e - 1);
    if (c != _newline && c != _space && c != _tab && c != _cr) break;
    e--;
  }
  return e;
}

List<LaidOutRun> _runs(_Built b, int start, int end) {
  if (end <= start) return const [];
  final out = <LaidOutRun>[];
  var runStart = -1;
  var runEnd = -1;
  TextStyleSpec? runStyle;
  void flush() {
    if (runStyle == null) return;
    final boxes = b.paragraph.getBoxesForRange(runStart, runEnd);
    var l = double.infinity;
    var r = double.negativeInfinity;
    for (final box in boxes) {
      l = math.min(l, box.left);
      r = math.max(r, box.right);
    }
    if (boxes.isEmpty) l = r = 0;
    out.add(
      LaidOutRun(
        text: b.text.substring(runStart, runEnd),
        style: runStyle!,
        x: l,
        width: r - l,
      ),
    );
    runStyle = null;
  }

  for (final s in b.spans) {
    final a = math.max(s.start, start);
    final z = math.min(s.end, end);
    if (a >= z) continue;
    if (runStyle != null && runStyle == s.style && runEnd == a) {
      runEnd = z;
      continue;
    }
    flush();
    runStart = a;
    runEnd = z;
    runStyle = s.style;
  }
  flush();
  return List.unmodifiable(out);
}

final class _Piece {
  _Piece(this.text, this.run);

  final String text;
  final TextRun run;
}

final class _Paragraph {
  _Paragraph(this.run);

  final TextRun? run;
  final List<_Piece> pieces = [];

  bool get isSeparator {
    if (pieces.isEmpty) return false;
    if (pieces.length == 1) return pieces.first.text == sectionSeparator;
    return pieces.map((p) => p.text).join() == sectionSeparator;
  }
}

sealed class _Item {}

final class _Separator extends _Item {}

final class _Section extends _Item {
  _Section(this.index, this.paragraphs);

  final int index;
  final List<_Paragraph> paragraphs;
}

List<_Paragraph> _splitParagraphs(RichText text) {
  final out = <_Paragraph>[];
  var current = _Paragraph(text.runs.isEmpty ? null : text.runs.first);
  for (final run in text.runs) {
    final parts = run.text.split('\n');
    for (var i = 0; i < parts.length; i++) {
      if (i > 0) {
        out.add(current);
        current = _Paragraph(run);
      }
      if (parts[i].isNotEmpty) current.pieces.add(_Piece(parts[i], run));
    }
  }
  out.add(current);
  return out;
}

List<_Item> _sections(List<_Paragraph> paragraphs) {
  final out = <_Item>[];
  var index = 0;
  var current = <_Paragraph>[];
  for (final p in paragraphs) {
    if (p.isSeparator) {
      if (current.isNotEmpty) out.add(_Section(index, current));
      current = <_Paragraph>[];
      out.add(_Separator());
      index++;
    } else {
      current.add(p);
    }
  }
  if (current.isNotEmpty) out.add(_Section(index, current));
  return out;
}

const int _newline = 0x0A;
const int _space = 0x20;
const int _tab = 0x09;
const int _cr = 0x0D;
