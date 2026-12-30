library;

import '../model/keys.dart';
import '../model/props.dart';
import '../util/json.dart';
import 'color.dart';

enum HAlign {
  left('left'),

  center('center'),

  right('right'),

  justify('justify');

  const HAlign(this.id);

  final String id;

  static HAlign fromId(Object? id, {HAlign fallback = center}) {
    for (final v in values) {
      if (v.id == id) return v;
    }
    return fallback;
  }
}

enum VAlign {
  top('top'),

  middle('middle'),

  bottom('bottom');

  const VAlign(this.id);

  final String id;

  static VAlign fromId(Object? id, {VAlign fallback = middle}) {
    for (final v in values) {
      if (v.id == id) return v;
    }
    return fallback;
  }
}

enum TextFit {
  none('none'),

  grow('grow'),

  shrink('shrink');

  const TextFit(this.id);

  final String id;

  static TextFit fromId(Object? id) {
    for (final v in values) {
      if (v.id == id) return v;
    }
    return none;
  }
}

final class TextStyleSpec {
  const TextStyleSpec({
    this.font = defaultFont,
    this.fontSize = 14,
    this.color = ColorValue.ink,
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strike = false,
  });

  static const String defaultFont = 'Inter';

  static const double shapeFontSize = 14;

  static const double connectorFontSize = 12;

  final String font;

  final double fontSize;

  final ColorValue color;

  final bool bold;

  final bool italic;

  final bool underline;

  final bool strike;

  static TextStyleSpec fromProps(
    Props props, {
    double defaultFontSize = shapeFontSize,
  }) {
    final font = props.string(K.font);
    final size = props.real(K.fontSize);
    return TextStyleSpec(
      font: (font == null || font.isEmpty) ? defaultFont : font,
      fontSize: (size != null && size.isFinite && size > 0)
          ? size
          : defaultFontSize,
      color: ColorValue.fromJson(props[K.tColor]) ?? ColorValue.ink,
      bold: props.flag(K.bold) ?? false,
      italic: props.flag(K.italic) ?? false,
      underline: props.flag(K.underline) ?? false,
      strike: props.flag(K.strike) ?? false,
    );
  }

  Map<String, Object?> toProps({
    bool omitDefaults = false,
    double defaultFontSize = shapeFontSize,
  }) => {
    if (!omitDefaults || font != defaultFont) K.font: font,
    if (!omitDefaults || fontSize != defaultFontSize)
      K.fontSize: jsonNum(fontSize),
    if (!omitDefaults || color != ColorValue.ink) K.tColor: color.toHex(),
    if (!omitDefaults || bold) K.bold: bold,
    if (!omitDefaults || italic) K.italic: italic,
    if (!omitDefaults || underline) K.underline: underline,
    if (!omitDefaults || strike) K.strike: strike,
  };

  TextStyleSpec copyWith({
    String? font,
    double? fontSize,
    ColorValue? color,
    bool? bold,
    bool? italic,
    bool? underline,
    bool? strike,
  }) => TextStyleSpec(
    font: font ?? this.font,
    fontSize: fontSize ?? this.fontSize,
    color: color ?? this.color,
    bold: bold ?? this.bold,
    italic: italic ?? this.italic,
    underline: underline ?? this.underline,
    strike: strike ?? this.strike,
  );

  @override
  bool operator ==(Object other) =>
      other is TextStyleSpec &&
      other.font == font &&
      other.fontSize == fontSize &&
      other.color == color &&
      other.bold == bold &&
      other.italic == italic &&
      other.underline == underline &&
      other.strike == strike;

  @override
  int get hashCode =>
      Object.hash(font, fontSize, color, bold, italic, underline, strike);

  @override
  String toString() =>
      'TextStyleSpec($font, $fontSize, ${color.toHex()}, '
      'b:$bold i:$italic u:$underline s:$strike)';
}
