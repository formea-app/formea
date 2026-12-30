library;

import 'package:board_core/board_core.dart';

import '../ai_diagram.dart';
import 'graph_builder.dart';
import 'mermaid_error.dart';
import 'mermaid_text.dart';

final class StateReader {
  StateReader(this.b);

  final GraphBuilder b;

  final List<({String id, String name, int line})> _open = [];

  int _notes = 0;

  String get _group => _open.isEmpty ? '' : _open.last.name;

  static final RegExp _id = RegExp(
    r'[\p{L}\p{N}_][\p{L}\p{N}_.-]*',
    unicode: true,
  );

  void read(List<String> lines, int from) {
    for (var i = from; i < lines.length; i++) {
      final t = lines[i].trim();
      if (t.isEmpty || t.startsWith('%%')) continue;
      final line = i + 1;
      if (onlyLooks.hasMatch(t)) {
        b.leaveOut(line, t);
        continue;
      }
      final block = RegExp(
        r'^note\s+(?:left|right)\s+of\s+(\S+)$',
      ).firstMatch(t);
      if (block != null) {
        final text = <String>[];
        var j = i + 1;
        for (; j < lines.length && lines[j].trim() != 'end note'; j++) {
          text.add(lines[j].trim());
        }
        if (j >= lines.length) {
          throw MermaidError(line, MermaidProblem.unclosed, 'note');
        }
        _note(block.group(1)!, text.join(' '), line);
        i = j;
        continue;
      }
      _statement(t, line);
    }
    if (_open.isNotEmpty) {
      throw MermaidError(
        _open.last.line,
        MermaidProblem.unclosed,
        shortPart(_open.last.name),
      );
    }
  }

  void _statement(String t, int line) {
    if (t == '}') {
      if (_open.isEmpty) throw MermaidError(line, MermaidProblem.syntax, '}');
      _open.removeLast();
      return;
    }
    if (t == '--') {
      throw MermaidError(
        line,
        MermaidProblem.unsupported,
        'Concurrent regions ("--")',
      );
    }
    final direction = RegExp(r'^direction\s+(TB|TD|BT|RL|LR)$').firstMatch(t);
    if (direction != null) {
      if (_open.isEmpty) {
        b.flow = flowWord(direction.group(1))!;
      } else {
        b.leaveOut(line, t);
      }
      return;
    }
    final note = RegExp(
      r'^note\s+(?:left|right)\s+of\s+(\S+)\s*:\s*(.*)$',
    ).firstMatch(t);
    if (note != null) {
      _note(note.group(1)!, note.group(2)!, line);
      return;
    }
    if (RegExp(r'^state(?![\w-])').hasMatch(t)) {
      _state(t.substring('state'.length).trim(), line);
      return;
    }
    final arrow = RegExp(
      r'^(\S+)\s*-->\s*([^\s:]+)\s*(?::\s*(.*))?$',
    ).firstMatch(t);
    if (arrow != null) {
      final from = _end(arrow.group(1)!, line, source: true);
      final to = _end(arrow.group(2)!, line, source: false);
      b.edge(from, to, b.label(arrow.group(3) ?? '', line), line, null);
      return;
    }
    final described = RegExp(r'^([^\s:]+)\s*:\s*(.+)$').firstMatch(t);
    if (described != null && _whole(described.group(1)!)) {
      final n = _named(described.group(1)!, line);
      final more = b.label(described.group(2)!, line);
      n
        ..label = n.labelled && n.label != n.id ? '${n.label} $more' : more
        ..labelled = true;
      return;
    }
    if (_whole(t)) {
      _named(t, line);
      return;
    }
    throw MermaidError(line, MermaidProblem.syntax, shortPart(t));
  }

  bool _whole(String id) => _id.stringMatch(id) == id;

  GraphNode _named(String id, int line) {
    if (!_whole(id)) {
      throw MermaidError(line, MermaidProblem.syntax, shortPart(id));
    }
    return b.node(id, line, _group, shape: AiShape.round);
  }

  String _end(String token, int line, {required bool source}) {
    if (token != '[*]') return _named(token, line).id;
    final scope = _open.isEmpty ? '' : _open.last.id;
    final id = '[*]${source ? 'start' : 'end'}:$scope';
    b.node(id, line, _group)
      ..shape = source ? AiShape.initial : AiShape.terminal
      ..label = ''
      ..labelled = true;
    return id;
  }

  void _state(String rest, int line) {
    final aliased = RegExp(
      r'^"([^"]*)"\s+as\s+(\S+?)\s*(\{)?$',
    ).firstMatch(rest);
    if (aliased != null) {
      final n = _named(aliased.group(2)!, line)
        ..label = b.label(aliased.group(1)!, line)
        ..labelled = true;
      if (aliased.group(3) != null) _composite(n, line);
      return;
    }
    final kind = RegExp(r'^(\S+)\s*<<(choice|fork|join)>>$').firstMatch(rest);
    if (kind != null) {
      _named(kind.group(1)!, line)
        ..shape = kind.group(2) == 'choice' ? AiShape.choice : AiShape.bar
        ..label = ''
        ..labelled = true;
      return;
    }
    final composite = RegExp(r'^(\S+)\s*\{$').firstMatch(rest);
    if (composite != null) {
      _composite(_named(composite.group(1)!, line), line);
      return;
    }
    _named(rest, line);
  }

  void _composite(GraphNode n, int line) {
    final name = n.labelled && n.label.isNotEmpty
        ? n.label
        : b.label(n.id, line);
    n.labelled = false;
    b.zoneIds.putIfAbsent(n.id, () => line);
    _open.add((id: n.id, name: name, line: line));
  }

  void _note(String of, String text, int line) {
    final state = _named(of, line);
    final id = '[note]${_notes++}';
    b.node(id, line, state.group)
      ..shape = AiShape.note
      ..label = b.label(text, line)
      ..labelled = true;
    b.edge(id, state.id, '', line, (
      dash: Dash.dotted,
      thick: false,
      start: Marker.none,
      end: Marker.none,
    ));
  }
}
