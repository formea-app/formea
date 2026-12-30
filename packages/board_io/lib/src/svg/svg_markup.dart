library;

import 'package:board_core/board_core.dart';

String svgNumber(double v) {
  if (!v.isFinite) return '0';
  if (v.abs() >= 1e21) return BigInt.from(v).toString();
  var s = v.toStringAsFixed(3);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  }
  if (s == '-0') s = '0';
  return s;
}

String svgPath(PathData path) => path.toSvg(precision: 3);

String svgColor(ColorValue c) => c.toHex().substring(0, 7);

String svgAlpha(ColorValue c) => svgNumber(c.alpha / 255);

String? svgTransform(Affine2 m) {
  if (m == Affine2.identity) return null;
  if (m.a == 1 && m.b == 0 && m.c == 0 && m.d == 1) {
    return 'translate(${svgNumber(m.tx)} ${svgNumber(m.ty)})';
  }
  return 'matrix(${svgNumber(m.a)} ${svgNumber(m.b)} ${svgNumber(m.c)} '
      '${svgNumber(m.d)} ${svgNumber(m.tx)} ${svgNumber(m.ty)})';
}

String xmlText(String text) => _escape(text, attribute: false);

String xmlAttr(String text) => _escape(text, attribute: true);

String _escape(String text, {required bool attribute}) {
  final out = StringBuffer();
  for (final r in text.runes) {
    switch (r) {
      case 0x26:
        out.write('&amp;');
      case 0x3C:
        out.write('&lt;');
      case 0x3E:
        out.write('&gt;');
      case 0x22 when attribute:
        out.write('&quot;');
      case 0x09 || 0x0A || 0x0D when attribute:
        out.write('&#$r;');
      default:
        out.writeCharCode(_allowed(r) ? r : 0xFFFD);
    }
  }
  return out.toString();
}

bool _allowed(int r) =>
    r == 0x09 ||
    r == 0x0A ||
    r == 0x0D ||
    (r >= 0x20 && r <= 0xD7FF) ||
    (r >= 0xE000 && r <= 0xFFFD) ||
    (r >= 0x10000 && r <= 0x10FFFF);

String svgFontFamily(String family) {
  final generic = switch (family.toLowerCase()) {
    'jetbrains mono' => 'monospace',
    'caveat' => 'cursive',
    _ => 'sans-serif',
  };
  return '${cssFamilyName(family)}, $generic';
}

String cssFamilyName(String family) {
  if (RegExp(r'^[A-Za-z][A-Za-z0-9 \-]*$').hasMatch(family) &&
      !family.endsWith(' ')) {
    return family;
  }
  final escaped = family.replaceAll(r'\', r'\\').replaceAll("'", r"\'");
  return "'$escaped'";
}

String safeImageMime(String mime) {
  final m = mime.trim().toLowerCase();
  if (RegExp(r'^image/[a-z0-9.+\-]+$').hasMatch(m)) return m;
  return 'application/octet-stream';
}

String safeIdPrefix(String prefix) {
  final kept = prefix.replaceAll(RegExp(r'[^A-Za-z0-9_.\-]'), '');
  if (kept.isEmpty) return '_';
  return RegExp(r'^[A-Za-z_]').hasMatch(kept) ? kept : '_$kept';
}
