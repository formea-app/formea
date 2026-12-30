library;

import '../shape/shape_def.dart';
import '../values/rich_text.dart';
import '../values/text.dart';

final class TextLayoutRequest {
  const TextLayoutRequest({
    required this.text,
    required this.style,
    this.align = HAlign.left,
    this.maxWidth = double.infinity,
    this.sectionStyles = const [],
  });

  final RichText text;

  final TextStyleSpec style;

  final HAlign align;

  final double maxWidth;

  final List<SectionStyle> sectionStyles;
}

final class LaidOutRun {
  const LaidOutRun({
    required this.text,
    required this.style,
    required this.x,
    required this.width,
  });

  final String text;

  final TextStyleSpec style;

  final double x;

  final double width;
}

final class LaidOutLine {
  const LaidOutLine({
    required this.top,
    required this.baseline,
    required this.height,
    required this.x,
    required this.width,
    required this.runs,
  });

  final double top;

  final double baseline;

  final double height;

  final double x;

  final double width;

  final List<LaidOutRun> runs;
}

final class TextLayoutResult {
  const TextLayoutResult({
    required this.width,
    required this.height,
    required this.lines,
    this.ruleOffsets = const [],
    this.cutsWord = false,
  });

  static const TextLayoutResult empty = TextLayoutResult(
    width: 0,
    height: 0,
    lines: [],
  );

  final double width;

  final double height;

  final List<LaidOutLine> lines;

  final List<double> ruleOffsets;

  final bool cutsWord;
}

bool endsWord(int rune) =>
    rune >= 0x2E80 && rune <= 0x9FFF ||
    rune >= 0xAC00 && rune <= 0xD7AF ||
    rune >= 0xF900 && rune <= 0xFFEF ||
    rune >= 0x20000 && rune <= 0x3FFFF;

abstract interface class TextMeasurer {
  TextLayoutResult layout(TextLayoutRequest request);
}

const String sectionSeparator = '---';
