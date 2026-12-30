library;

import '../util/json.dart';
import 'color.dart';

const String _kText = 't';
const String _kBold = 'b';
const String _kItalic = 'i';
const String _kUnderline = 'u';
const String _kStrike = 's';
const String _kCode = 'code';
const String _kColor = 'c';
const String _kSize = 'sz';
const String _kLink = 'l';

String? sanitizeLink(Object? url) {
  if (url is! String) return null;
  final trimmed = url.trim();
  if (trimmed.isEmpty) return null;
  final uri = Uri.tryParse(trimmed);
  if (uri == null) return null;
  final scheme = uri.scheme.toLowerCase();
  if ((scheme != 'http' && scheme != 'https') || uri.host.isEmpty) return null;
  return trimmed;
}

final class TextRun {
  const TextRun(
    this.text, {
    this.bold,
    this.italic,
    this.underline,
    this.strike,
    this.code,
    this.color,
    this.size,
    this.link,
  });

  final String text;

  final bool? bold;

  final bool? italic;

  final bool? underline;

  final bool? strike;

  final bool? code;

  final ColorValue? color;

  final double? size;

  final String? link;

  bool get hasOverrides =>
      bold != null ||
      italic != null ||
      underline != null ||
      strike != null ||
      code != null ||
      color != null ||
      size != null ||
      link != null;

  bool sameStyleAs(TextRun other) =>
      bold == other.bold &&
      italic == other.italic &&
      underline == other.underline &&
      strike == other.strike &&
      code == other.code &&
      color == other.color &&
      size == other.size &&
      link == other.link;

  TextRun withText(String text) => TextRun(
    text,
    bold: bold,
    italic: italic,
    underline: underline,
    strike: strike,
    code: code,
    color: color,
    size: size,
    link: link,
  );

  Json toJson() => {
    _kText: text,
    if (bold != null) _kBold: bold,
    if (italic != null) _kItalic: italic,
    if (underline != null) _kUnderline: underline,
    if (strike != null) _kStrike: strike,
    if (code != null) _kCode: code,
    if (color != null) _kColor: color!.toHex(),
    if (size != null) _kSize: jsonNum(size!),
    if (link != null) _kLink: link,
  };

  static TextRun fromJson(Map<String, Object?> json) {
    bool? b(String k) => switch (json[k]) {
      final bool v => v,
      _ => null,
    };
    final size = json[_kSize];
    return TextRun(
      switch (json[_kText]) {
        final String v => v,
        _ => '',
      },
      bold: b(_kBold),
      italic: b(_kItalic),
      underline: b(_kUnderline),
      strike: b(_kStrike),
      code: b(_kCode),
      color: ColorValue.fromJson(json[_kColor]),
      size: (size is num && size.isFinite && size > 0) ? size.toDouble() : null,
      link: sanitizeLink(json[_kLink]),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TextRun && other.text == text && sameStyleAs(other);

  @override
  int get hashCode => Object.hash(
    text,
    bold,
    italic,
    underline,
    strike,
    code,
    color,
    size,
    link,
  );

  @override
  String toString() => 'TextRun(${toJson()})';
}

final class RichText {
  factory RichText(List<TextRun> runs) {
    final out = <TextRun>[];
    for (final r in runs) {
      if (r.text.isEmpty) continue;
      if (out.isNotEmpty && out.last.sameStyleAs(r)) {
        out[out.length - 1] = r.withText(out.last.text + r.text);
      } else {
        out.add(r);
      }
    }
    return RichText._(List<TextRun>.unmodifiable(out));
  }

  const RichText._(this.runs);

  factory RichText.plain(String text) =>
      text.isEmpty ? empty : RichText._(List.unmodifiable([TextRun(text)]));

  static const RichText empty = RichText._(<TextRun>[]);

  final List<TextRun> runs;

  String get plainText =>
      runs.length == 1 ? runs.first.text : runs.map((r) => r.text).join();

  bool get isEmpty => runs.isEmpty;

  Object toJson() {
    if (runs.isEmpty) return '';
    if (runs.length == 1 && !runs.first.hasOverrides) return runs.first.text;
    return [for (final r in runs) r.toJson()];
  }

  static RichText fromJson(Object? json) {
    if (json is String) return RichText.plain(json);
    if (json is List<Object?>) {
      return RichText([
        for (final e in json)
          if (e is Map<String, Object?>) TextRun.fromJson(e),
      ]);
    }
    return empty;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! RichText || other.runs.length != runs.length) return false;
    for (var i = 0; i < runs.length; i++) {
      if (runs[i] != other.runs[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(runs);

  @override
  String toString() => 'RichText(${toJson()})';
}
