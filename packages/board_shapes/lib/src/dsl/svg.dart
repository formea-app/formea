library;

import 'package:board_core/board_core.dart';

PathData parseUnitSvg(String d) {
  final path = PathData.parseSvg(d);
  assert(
    path.commands.length >= _commandLetters(d),
    'Malformed artwork path, parsing stopped early: $d',
  );
  return path;
}

int _commandLetters(String d) {
  var n = 0;
  for (final c in d.codeUnits) {
    if ((c >= 0x41 && c <= 0x5A || c >= 0x61 && c <= 0x7A) &&
        c != 0x65 &&
        c != 0x45) {
      n++;
    }
  }
  return n;
}

String _n(double v) {
  final r = (v * 1000).round() / 1000;
  return r == r.roundToDouble() ? r.toInt().toString() : r.toString();
}

String circleSvg(double cx, double cy, double r) => ellipseSvg(cx, cy, r, r);

String ellipseSvg(double cx, double cy, double rx, double ry) =>
    'M${_n(cx - rx)} ${_n(cy)} '
    'A${_n(rx)} ${_n(ry)} 0 1 1 ${_n(cx + rx)} ${_n(cy)} '
    'A${_n(rx)} ${_n(ry)} 0 1 1 ${_n(cx - rx)} ${_n(cy)} Z';

String rectSvg(double l, double t, double r, double b) =>
    'M${_n(l)} ${_n(t)} H${_n(r)} V${_n(b)} H${_n(l)} Z';

String roundRectSvg(double l, double t, double r, double b, double rad) {
  final w = r - l, h = b - t;
  final k = [rad, w / 2, h / 2].reduce((a, c) => a < c ? a : c);
  if (k <= 0) return rectSvg(l, t, r, b);
  final a = '${_n(k)} ${_n(k)} 0 0 1';
  return 'M${_n(l + k)} ${_n(t)} H${_n(r - k)} A$a ${_n(r)} ${_n(t + k)} '
      'V${_n(b - k)} A$a ${_n(r - k)} ${_n(b)} H${_n(l + k)} '
      'A$a ${_n(l)} ${_n(b - k)} V${_n(t + k)} A$a ${_n(l + k)} ${_n(t)} Z';
}

String polygonSvg(List<double> points) {
  final out = StringBuffer();
  for (var i = 0; i + 1 < points.length; i += 2) {
    out
      ..write(i == 0 ? 'M' : ' L')
      ..write(_n(points[i]))
      ..write(' ')
      ..write(_n(points[i + 1]));
  }
  if (out.isNotEmpty) out.write(' Z');
  return out.toString();
}
