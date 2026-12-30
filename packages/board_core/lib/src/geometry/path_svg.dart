library;

import 'path_builder.dart';
import 'path_data.dart';
import 'vec2.dart';

PathData parseSvgPathData(String d) {
  final b = PathBuilder();
  final s = _Scanner(d);
  var cmd = 0;
  var cur = Vec2.zero;
  var start = Vec2.zero;
  Vec2? lastCubicCtrl;
  Vec2? lastQuadCtrl;

  try {
    while (true) {
      s.skipSpace();
      if (s.done) break;
      final c = s.peek;
      if (_isCommand(c)) {
        s.advance();
        cmd = c;
      } else if (cmd == 0 || _lower(cmd) == 0x7A) {
        break;
      } else if (cmd == 0x4D) {
        cmd = 0x4C;
      } else if (cmd == 0x6D) {
        cmd = 0x6C;
      }
      final rel = cmd >= 0x61;
      Vec2 pt(double x, double y) {
        final v = rel ? Vec2(cur.x + x, cur.y + y) : Vec2(x, y);
        if (!v.x.isFinite || !v.y.isFinite) {
          throw const FormatException('coordinate out of range');
        }
        return v;
      }

      Vec2? nextCubic;
      Vec2? nextQuad;
      switch (_lower(cmd)) {
        case 0x6D:
          final p = pt(s.number(), s.number());
          b.moveTo(p.x, p.y);
          cur = p;
          start = p;
        case 0x6C:
          final p = pt(s.number(), s.number());
          b.lineTo(p.x, p.y);
          cur = p;
        case 0x68:
          final v = s.number();
          cur = Vec2(rel ? cur.x + v : v, cur.y);
          b.lineTo(cur.x, cur.y);
        case 0x76:
          final v = s.number();
          cur = Vec2(cur.x, rel ? cur.y + v : v);
          b.lineTo(cur.x, cur.y);
        case 0x63:
          final c1 = pt(s.number(), s.number());
          final c2 = pt(s.number(), s.number());
          final p = pt(s.number(), s.number());
          b.cubicTo(c1.x, c1.y, c2.x, c2.y, p.x, p.y);
          nextCubic = c2;
          cur = p;
        case 0x73:
          final c1 = lastCubicCtrl == null ? cur : cur * 2 - lastCubicCtrl;
          final c2 = pt(s.number(), s.number());
          final p = pt(s.number(), s.number());
          b.cubicTo(c1.x, c1.y, c2.x, c2.y, p.x, p.y);
          nextCubic = c2;
          cur = p;
        case 0x71:
          final c1 = pt(s.number(), s.number());
          final p = pt(s.number(), s.number());
          b.quadTo(c1.x, c1.y, p.x, p.y);
          nextQuad = c1;
          cur = p;
        case 0x74:
          final c1 = lastQuadCtrl == null ? cur : cur * 2 - lastQuadCtrl;
          final p = pt(s.number(), s.number());
          b.quadTo(c1.x, c1.y, p.x, p.y);
          nextQuad = c1;
          cur = p;
        case 0x61:
          final rx = s.number();
          final ry = s.number();
          final rot = s.number();
          final large = s.flag();
          final sweep = s.flag();
          final p = pt(s.number(), s.number());
          b.arcTo(rx, ry, rot, large, sweep, p.x, p.y);
          cur = p;
        case 0x7A:
          b.close();
          cur = start;
      }
      lastCubicCtrl = nextCubic;
      lastQuadCtrl = nextQuad;
    }
  } on FormatException {}
  return b.toPath();
}

String formatSvgPathData(PathData path, int precision) {
  final out = StringBuffer();
  String n(double v) => _formatNumber(v, precision);
  void pt(Vec2 p) => out
    ..write(n(p.x))
    ..write(' ')
    ..write(n(p.y));
  for (final c in path.commands) {
    if (out.isNotEmpty) out.write(' ');
    switch (c) {
      case MoveTo(:final p):
        out.write('M');
        pt(p);
      case LineTo(:final p):
        out.write('L');
        pt(p);
      case QuadTo(c: final c1, :final p):
        out.write('Q');
        pt(c1);
        out.write(' ');
        pt(p);
      case CubicTo(:final c1, :final c2, :final p):
        out.write('C');
        pt(c1);
        out.write(' ');
        pt(c2);
        out.write(' ');
        pt(p);
      case ClosePath():
        out.write('Z');
    }
  }
  return out.toString();
}

String _formatNumber(double v, int precision) {
  if (!v.isFinite) return '0';
  if (v.abs() >= 1e21) return BigInt.from(v).toString();
  var s = v.toStringAsFixed(precision.clamp(0, 20));
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  }
  if (s == '-0') s = '0';
  return s;
}

bool _isCommand(int c) {
  switch (_lower(c)) {
    case 0x6D || 0x6C || 0x68 || 0x76 || 0x63 || 0x73 || 0x71 || 0x74:
    case 0x61 || 0x7A:
      return true;
  }
  return false;
}

int _lower(int c) => (c >= 0x41 && c <= 0x5A) ? c + 0x20 : c;

final class _Scanner {
  _Scanner(this.src);

  final String src;
  int i = 0;

  bool get done => i >= src.length;

  int get peek => src.codeUnitAt(i);

  void advance() => i++;

  void skipSpace() {
    while (i < src.length) {
      final c = src.codeUnitAt(i);
      if (c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D || c == 0x0C) {
        i++;
      } else {
        break;
      }
    }
  }

  void _skipSeparator() {
    skipSpace();
    if (i < src.length && src.codeUnitAt(i) == 0x2C) {
      i++;
      skipSpace();
    }
  }

  bool flag() {
    _skipSeparator();
    if (done) throw const FormatException('flag expected');
    final c = peek;
    if (c != 0x30 && c != 0x31) throw const FormatException('flag expected');
    i++;
    return c == 0x31;
  }

  double number() {
    _skipSeparator();
    final from = i;
    if (i < src.length && (peek == 0x2B || peek == 0x2D)) i++;
    var digits = 0;
    while (i < src.length && _isDigit(peek)) {
      i++;
      digits++;
    }
    if (i < src.length && peek == 0x2E) {
      i++;
      while (i < src.length && _isDigit(peek)) {
        i++;
        digits++;
      }
    }
    if (digits == 0) {
      i = from;
      throw const FormatException('number expected');
    }
    if (i < src.length && (peek == 0x65 || peek == 0x45)) {
      final mark = i;
      i++;
      if (i < src.length && (peek == 0x2B || peek == 0x2D)) i++;
      if (i < src.length && _isDigit(peek)) {
        while (i < src.length && _isDigit(peek)) {
          i++;
        }
      } else {
        i = mark;
      }
    }
    final v = double.parse(src.substring(from, i));
    if (!v.isFinite) {
      i = from;
      throw const FormatException('number out of range');
    }
    return v;
  }

  static bool _isDigit(int c) => c >= 0x30 && c <= 0x39;
}
