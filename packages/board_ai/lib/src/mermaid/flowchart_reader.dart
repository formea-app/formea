library;

import 'package:board_core/board_core.dart';

import '../ai_diagram.dart';
import 'graph_builder.dart';
import 'mermaid_error.dart';
import 'mermaid_text.dart';

final class FlowchartReader {
  FlowchartReader(this.b);

  final GraphBuilder b;

  final List<({String name, int line})> _open = [];

  String get _group => _open.isEmpty ? '' : _open.last.name;

  void read(List<String> lines, int at, String rest) {
    _line(rest, at + 1);
    for (var i = at + 1; i < lines.length; i++) {
      _line(lines[i], i + 1);
    }
    if (_open.isNotEmpty) {
      throw MermaidError(
        _open.last.line,
        MermaidProblem.unclosed,
        shortPart(_open.last.name),
      );
    }
  }

  void _line(String text, int line) {
    final t = text.trim();
    if (t.isEmpty || t.startsWith('%%')) return;
    for (final statement in _statements(t)) {
      _statement(statement.trim(), line);
    }
  }

  List<String> _statements(String line) {
    final out = <String>[];
    var depth = 0, start = 0;
    var quoted = false;
    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') quoted = !quoted;
      if (quoted) continue;
      if (ch == '[' || ch == '(' || ch == '{') depth++;
      if (ch == ']' || ch == ')' || ch == '}') depth--;
      if (ch == ';' && depth <= 0) {
        out.add(line.substring(start, i));
        start = i + 1;
      }
    }
    out.add(line.substring(start));
    return out;
  }

  void _statement(String s, int line) {
    if (s.isEmpty) return;
    if (onlyLooks.hasMatch(s)) {
      b.leaveOut(line, s);
      return;
    }
    if (s == 'end') {
      if (_open.isEmpty) throw MermaidError(line, MermaidProblem.syntax, 'end');
      _open.removeLast();
      return;
    }
    final direction = RegExp(r'^direction\s+(TB|TD|BT|RL|LR)$').firstMatch(s);
    if (direction != null) {
      if (_open.isEmpty) {
        b.flow = flowWord(direction.group(1))!;
      } else {
        b.leaveOut(line, s);
      }
      return;
    }
    if (RegExp(r'^subgraph(?![\w-])').hasMatch(s)) {
      _subgraph(s.substring('subgraph'.length).trim(), line);
      return;
    }
    _chain(s, line);
  }

  void _subgraph(String rest, int line) {
    var id = rest, name = rest;
    final titled = RegExp(r'^([^\s\[]+)\s*\[(.*)\]$').firstMatch(rest);
    if (titled != null) {
      id = titled.group(1)!;
      name = titled.group(2)!;
    }
    name = b.label(name, line);
    id = unquoted(id);
    if (name.isEmpty) name = 'Group ${b.zoneIds.length + 1}';
    b.zoneIds.putIfAbsent(id, () => line);
    _open.add((name: name, line: line));
  }

  void _chain(String s, int line) {
    final scan = _Scan(s, line);
    var from = _group_(scan);
    while (true) {
      scan.spaces();
      if (scan.done) break;
      final link = _link(scan);
      scan.spaces();
      final to = _group_(scan);
      if (link.drawn) {
        for (final a in from) {
          for (final c in to) {
            b.edge(a, c, link.label, line, link.style);
          }
        }
      }
      from = to;
    }
  }

  List<String> _group_(_Scan scan) {
    final ids = <String>[];
    while (true) {
      scan.spaces();
      ids.add(_node(scan));
      scan.spaces();
      if (!scan.take('&')) break;
    }
    return ids;
  }

  String _node(_Scan scan) {
    final start = scan.i;
    final s = scan.s;
    while (scan.i < s.length) {
      if (isWordAt(s, scan.i)) {
        scan.i++;
      } else if ((s[scan.i] == '-' || s[scan.i] == '.') &&
          scan.i > start &&
          isWordAt(s, scan.i + 1)) {
        scan.i++;
      } else {
        break;
      }
    }
    final id = s.substring(start, scan.i);
    if (id.isEmpty) scan.fail();
    final n = b.node(id, scan.line, _group);
    if (scan.at('@{')) {
      throw MermaidError(
        scan.line,
        MermaidProblem.unsupported,
        'The shape block "@{ … }"',
      );
    }
    for (final (open, closes, shape) in _brackets) {
      if (!scan.take(open)) continue;
      n
        ..label = b.label(scan.text(closes), scan.line)
        ..labelled = true
        ..shape = open == '[/' || open == r'[\'
            ? _slanted(open, scan.closed)
            : shape;
      break;
    }
    if (scan.take(':::')) {
      while (isWordAt(s, scan.i) || (scan.i < s.length && s[scan.i] == '-')) {
        scan.i++;
      }
    }
    return id;
  }

  ({bool drawn, String label, AiEdgeStyle? style}) _link(_Scan scan) {
    final s = scan.s;
    final begin = scan.i;
    if (scan.take('~~~')) return (drawn: false, label: '', style: null);
    var start = Marker.none;
    if (scan.i + 1 < s.length &&
        '<ox'.contains(s[scan.i]) &&
        '-=.'.contains(s[scan.i + 1])) {
      start = _marker(s[scan.i]);
      scan.i++;
    }
    final Dash dash;
    final bool thick;
    final String body;
    if (scan.at('==')) {
      (dash, thick, body) = (Dash.solid, true, '=');
    } else if (scan.at('-.') || scan.at('.-')) {
      (dash, thick, body) = (Dash.dashed, false, '.');
    } else if (scan.at('--')) {
      (dash, thick, body) = (Dash.solid, false, '-');
    } else {
      scan.i = begin;
      scan.fail();
    }
    var label = '';
    Marker? end;
    final whole = switch (body) {
      '=' => RegExp('={2,}([=>ox])'),
      '.' => RegExp(r'-?\.+-([>ox]?)'),
      _ => RegExp('-{2,}([->ox])'),
    }.matchAsPrefix(s, scan.i);
    if (whole != null) {
      scan.i = whole.end;
      end = _marker(whole.group(1)!);
    } else {
      scan.i += body == '.' ? (scan.at('-.') ? 2 : 1) : 2;
      final close = switch (body) {
        '=' => RegExp('={2,}([=>ox])'),
        '.' => RegExp(r'\.+-([>ox]?)'),
        _ => RegExp('-{2,}([->ox])'),
      };
      final m = close.allMatches(s, scan.i).firstOrNull;
      if (m == null) {
        scan.i = begin;
        scan.fail();
      }
      label = b.label(s.substring(scan.i, m.start), scan.line);
      scan.i = m.end;
      end = _marker(m.group(1)!);
    }
    scan.spaces();
    if (scan.take('|')) {
      final close = s.indexOf('|', scan.i);
      if (close < 0) scan.fail();
      label = b.label(s.substring(scan.i, close), scan.line);
      scan.i = close + 1;
    }
    final plain =
        dash == Dash.solid &&
        !thick &&
        start == Marker.none &&
        end == Marker.arrow;
    return (
      drawn: true,
      label: label,
      style: plain ? null : (dash: dash, thick: thick, start: start, end: end),
    );
  }
}

Marker _marker(String ch) => switch (ch) {
  '>' || '<' => Marker.arrow,
  'o' => Marker.circle,
  'x' => Marker.slash,
  _ => Marker.none,
};

AiShape _slanted(String open, String close) => (open == '[/') == (close == '/]')
    ? AiShape.parallelogram
    : AiShape.trapezoid;

const List<(String, List<String>, AiShape)> _brackets = [
  ('(((', [')))'], AiShape.circle),
  ('((', ['))'], AiShape.circle),
  ('([', ['])'], AiShape.stadium),
  ('[[', [']]'], AiShape.subroutine),
  ('[(', [')]'], AiShape.cylinder),
  ('[/', ['/]', r'\]'], AiShape.parallelogram),
  (r'[\', [r'\]', '/]'], AiShape.parallelogram),
  ('{{', ['}}'], AiShape.hexagon),
  ('{', ['}'], AiShape.diamond),
  ('(', [')'], AiShape.round),
  ('[', [']'], AiShape.box),
  ('>', [']'], AiShape.box),
];

final class _Scan {
  _Scan(this.s, this.line);

  final String s;
  final int line;
  int i = 0;

  String closed = '';

  bool get done => i >= s.length;

  void spaces() {
    while (i < s.length && (s[i] == ' ' || s[i] == '\t')) {
      i++;
    }
  }

  bool at(String token) => s.startsWith(token, i);

  bool take(String token) {
    if (!at(token)) return false;
    i += token.length;
    return true;
  }

  String text(List<String> closes) {
    spaces();
    if (at('"')) {
      final end = s.indexOf('"', i + 1);
      if (end < 0) fail();
      final quoted = s.substring(i + 1, end);
      i = end + 1;
      spaces();
      for (final c in closes) {
        if (take(c)) {
          closed = c;
          return quoted;
        }
      }
      fail();
    }
    var best = -1;
    for (final c in closes) {
      final at = s.indexOf(c, i);
      if (at >= 0 && (best < 0 || at < best)) {
        best = at;
        closed = c;
      }
    }
    if (best < 0) fail();
    final plain = s.substring(i, best);
    i = best + closed.length;
    return plain;
  }

  Never fail() => throw MermaidError(
    line,
    MermaidProblem.syntax,
    shortPart(s.substring(i)),
  );
}
