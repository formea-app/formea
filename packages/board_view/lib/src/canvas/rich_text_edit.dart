library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:flutter/widgets.dart' hide RichText;

import '../render/convert.dart';
import '../render/fonts.dart';
import '../render/text_paragraphs.dart';

RichText replacePlainText(RichText old, String text) {
  final before = old.plainText;
  if (before == text) return old;
  if (old.runs.length <= 1 && (old.isEmpty || !old.runs.first.hasOverrides)) {
    return RichText.plain(text);
  }
  final maxCommon = math.min(before.length, text.length);
  var prefix = 0;
  while (prefix < maxCommon &&
      before.codeUnitAt(prefix) == text.codeUnitAt(prefix)) {
    prefix++;
  }
  var suffix = 0;
  while (suffix < maxCommon - prefix &&
      before.codeUnitAt(before.length - 1 - suffix) ==
          text.codeUnitAt(text.length - 1 - suffix)) {
    suffix++;
  }
  final inserted = text.substring(prefix, text.length - suffix);
  final keepTail = before.length - suffix;

  final out = <TextRun>[];
  TextRun? styleSource;
  var offset = 0;
  for (final run in old.runs) {
    final start = offset, end = offset + run.text.length;
    offset = end;
    if (start < prefix) {
      out.add(
        run.withText(run.text.substring(0, math.min(end, prefix) - start)),
      );
      styleSource = run;
    } else if (styleSource == null && start == prefix) {
      styleSource = run;
    }
  }
  if (inserted.isNotEmpty) {
    out.add((styleSource ?? old.runs.first).withText(inserted));
  }
  offset = 0;
  for (final run in old.runs) {
    final start = offset, end = offset + run.text.length;
    offset = end;
    if (end > keepTail) {
      out.add(
        run.withText(run.text.substring(math.max(start, keepTail) - start)),
      );
    }
  }
  return RichText(out);
}

TextStyle flutterTextStyle(
  TextStyleSpec style, {
  double height = textLineHeightFactor,
}) {
  final decorations = <TextDecoration>[
    if (style.underline) TextDecoration.underline,
    if (style.strike) TextDecoration.lineThrough,
  ];
  final color = toUiColor(style.color);
  return TextStyle(
    inherit: false,
    color: color,
    decoration: decorations.isEmpty
        ? TextDecoration.none
        : TextDecoration.combine(decorations),
    decorationColor: color,
    fontFamily: BoardFonts.engineFamily(style.font),
    fontSize: style.fontSize,
    fontWeight: style.bold ? FontWeight.w700 : FontWeight.w400,
    fontStyle: style.italic ? FontStyle.italic : FontStyle.normal,
    height: height,
    leadingDistribution: TextLeadingDistribution.even,
  );
}

const TextHeightBehavior boardTextHeightBehavior = TextHeightBehavior(
  leadingDistribution: TextLeadingDistribution.even,
);

final class BoardTextEditingController extends TextEditingController {
  BoardTextEditingController({
    required RichText rich,
    required this.base,
    this.sections = const [],
  }) : _rich = rich,
       super(text: rich.plainText);

  TextStyleSpec base;

  List<SectionStyle> sections;

  RichText _rich;

  RichText get rich => _rich;

  void reset(RichText rich, {TextSelection? selection}) {
    _rich = rich;
    final text = rich.plainText;
    final old = value.selection;
    value = TextEditingValue(
      text: text,
      selection:
          selection ??
          (old.isValid && old.end <= text.length
              ? old
              : TextSelection.collapsed(offset: text.length)),
    );
  }

  RichText edit(String text) => _rich = replacePlainText(_rich, text);

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final text = value.text;
    final segments = _rich.plainText == text
        ? _segments(text)
        : <_Segment>[_Segment(0, text.length, flutterTextStyle(base))];
    final composing = value.composing;
    final underline = withComposing && value.isComposingRangeValid;
    final children = <TextSpan>[];
    for (final s in segments) {
      if (!underline || s.end <= composing.start || s.start >= composing.end) {
        children.add(
          TextSpan(text: text.substring(s.start, s.end), style: s.style),
        );
        continue;
      }
      final a = math.max(s.start, composing.start);
      final b = math.min(s.end, composing.end);
      if (a > s.start) {
        children.add(
          TextSpan(text: text.substring(s.start, a), style: s.style),
        );
      }
      children.add(
        TextSpan(
          text: text.substring(a, b),
          style: s.style.merge(
            const TextStyle(decoration: TextDecoration.underline),
          ),
        ),
      );
      if (b < s.end) {
        children.add(TextSpan(text: text.substring(b, s.end), style: s.style));
      }
    }
    return TextSpan(style: flutterTextStyle(base), children: children);
  }

  List<_Segment> _segments(String text) {
    final lineEnds = <int>[];
    final lineSection = <int>[];
    var section = 0;
    var start = 0;
    while (true) {
      final nl = text.indexOf('\n', start);
      final end = nl < 0 ? text.length : nl + 1;
      final content = text.substring(start, nl < 0 ? text.length : nl);
      if (content == sectionSeparator) {
        lineSection.add(-1);
        section++;
      } else {
        lineSection.add(section);
      }
      lineEnds.add(end);
      if (nl < 0) break;
      start = end;
    }
    final out = <_Segment>[];
    var offset = 0;
    var line = 0;
    for (final run in _rich.runs) {
      var a = offset;
      final runEnd = offset + run.text.length;
      offset = runEnd;
      while (a < runEnd) {
        while (line < lineEnds.length - 1 && a >= lineEnds[line]) {
          line++;
        }
        final b = math.min(runEnd, lineEnds[line]);
        final s = lineSection[line];
        final TextStyle style;
        if (s < 0) {
          style = flutterTextStyle(
            resolveTextRunStyle(base, run),
            height: textSeparatorHeightFactor,
          );
        } else {
          final sectionStyle = s < sections.length ? sections[s] : null;
          style = flutterTextStyle(
            resolveTextRunStyle(base, run, sectionStyle),
          );
        }
        out.add(_Segment(a, b, style));
        a = b;
      }
    }
    return out;
  }
}

final class _Segment {
  _Segment(this.start, this.end, this.style);

  final int start;
  final int end;
  final TextStyle style;
}
