library;

import 'package:board_core/board_core.dart';

import '../ai_diagram.dart';
import 'graph_builder.dart';
import 'mermaid_error.dart';
import 'mermaid_text.dart';

const String _name = r'(?:"[^"]+"|[\p{L}\p{N}_]+(?:[-.][\p{L}\p{N}_]+)*)';

const String _titled = '($_name)(?:\\s*\\[\\s*"?(.*?)"?\\s*\\])?';

const Map<String, Marker> _words = {
  'one or zero': Marker.crowZeroOrOne,
  'zero or one': Marker.crowZeroOrOne,
  'one or more': Marker.crowOneOrMany,
  'one or many': Marker.crowOneOrMany,
  'many(1)': Marker.crowOneOrMany,
  '1+': Marker.crowOneOrMany,
  'zero or more': Marker.crowZeroOrMany,
  'zero or many': Marker.crowZeroOrMany,
  'many(0)': Marker.crowZeroOrMany,
  '0+': Marker.crowZeroOrMany,
  'only one': Marker.crowOne,
  '1': Marker.crowOne,
};

const Map<String, Marker> _symbols = {
  '|o': Marker.crowZeroOrOne,
  'o|': Marker.crowZeroOrOne,
  '||': Marker.crowOne,
  '}o': Marker.crowZeroOrMany,
  'o{': Marker.crowZeroOrMany,
  '}|': Marker.crowOneOrMany,
  '|{': Marker.crowOneOrMany,
};

final class EntityReader {
  EntityReader(this.b);

  final GraphBuilder b;

  final Map<String, _Entity> _entities = {};

  ({_Entity into, int line})? _body;

  static final RegExp _entityLine = RegExp(
    '^$_titled\\s*(?:(\\{)(.*))?\$',
    unicode: true,
  );
  static final RegExp _symbolLine = RegExp(
    '^$_titled\\s*(\\|o|\\|\\||\\}o|\\}\\|)(--|\\.\\.|\\.-|-\\.)'
    '(o\\||\\|\\||o\\{|\\|\\{)\\s*$_titled\\s*(?::\\s*(.*))?\$',
    unicode: true,
  );
  static final RegExp _wordLine = () {
    final many = _words.keys.map(RegExp.escape).join('|');
    return RegExp(
      '^$_titled\\s+($many)\\s+(optionally to|to)\\s+($many)\\s+'
      '$_titled\\s*(?::\\s*(.*))?\$',
      unicode: true,
    );
  }();

  static final RegExp _class = RegExp(r':::[\w,-]+');

  void read(List<String> lines, int from) {
    for (var i = from; i < lines.length; i++) {
      var t = lines[i].trim();
      if (t.endsWith(';')) t = t.substring(0, t.length - 1).trim();
      if (t.isEmpty || t.startsWith('%%')) continue;
      if (!_line(t, i + 1)) b.leaveOut(i + 1, t);
    }
    if (_body case final body?) {
      throw MermaidError(
        body.line,
        MermaidProblem.unclosed,
        shortPart(body.into.name),
      );
    }
    for (final MapEntry(key: id, value: e) in _entities.entries) {
      b.nodes[id]!
        ..shape = AiShape.entity
        ..label = [
          e.name,
          if (e.columns.isNotEmpty) ...[sectionSeparator, ...e.columns],
        ].join('\n')
        ..labelled = true;
    }
  }

  bool _line(String t, int line) {
    if (_body case final body?) {
      final closes = t.endsWith('}');
      if (closes) {
        _body = null;
        t = t.substring(0, t.length - 1).trim();
      }
      return _columns(body.into, t, line);
    }
    if (RegExp(r'^direction\s+(TB|TD|BT|RL|LR)$').firstMatch(t) case final m?) {
      b.flow = flowWord(m.group(1))!;
      return true;
    }
    if (RegExp(r'^(?:classDef|class|style)\s').hasMatch(t)) return false;
    t = t.replaceAll(_class, '').trim();
    if (_symbolLine.firstMatch(t) case final m?) {
      _relate(
        (m.group(1)!, m.group(2)),
        (m.group(6)!, m.group(7)),
        _symbols[m.group(3)]!,
        _symbols[m.group(5)]!,
        m.group(8),
        line,
        dashed: m.group(4) != '--',
      );
      return true;
    }
    if (_wordLine.firstMatch(t) case final m?) {
      _relate(
        (m.group(1)!, m.group(2)),
        (m.group(6)!, m.group(7)),
        _words[m.group(3)]!,
        _words[m.group(5)]!,
        m.group(8),
        line,
        dashed: m.group(4) != 'to',
      );
      return true;
    }
    if (_entityLine.firstMatch(t) case final m?) {
      final e = _entity((m.group(1)!, m.group(2)), line);
      if (m.group(3) == null) return true;
      final rest = m.group(4)!.trim();
      if (rest.endsWith('}')) {
        return _columns(e, rest.substring(0, rest.length - 1), line);
      }
      _body = (into: e, line: line);
      return _columns(e, rest, line);
    }
    return false;
  }

  _Entity _entity((String, String?) name, int line) {
    final id = unquoted(name.$1);
    b.node(id, line, '');
    final e = _entities[id] ??= _Entity(b.label(id, line));
    if (name.$2 case final shown?) e.name = b.label(shown, line);
    return e;
  }

  void _relate(
    (String, String?) from,
    (String, String?) to,
    Marker start,
    Marker end,
    String? label,
    int line, {
    required bool dashed,
  }) {
    _entity(from, line);
    _entity(to, line);
    b.edge(
      unquoted(from.$1),
      unquoted(to.$1),
      b.label(label ?? '', line),
      line,
      (
        dash: dashed ? Dash.dashed : Dash.solid,
        thick: false,
        start: start,
        end: end,
      ),
    );
  }

  static final RegExp _word = RegExp(r'"[^"]*"|[^\s"]+');
  static final RegExp _keys = RegExp(r'^(?:PK|FK|UK)(?:,(?:PK|FK|UK)?)*$');

  bool _columns(_Entity e, String text, int line) {
    final words = [for (final m in _word.allMatches(text)) m[0]!];
    var i = 0;
    while (i < words.length) {
      final type = words[i];
      if (type.startsWith('"') || i + 1 >= words.length) return false;
      final name = words[i + 1];
      if (name.startsWith('"')) return false;
      i += 2;
      final keys = <String>[];
      while (i < words.length &&
          (words[i] == ',' || _keys.hasMatch(words[i]))) {
        keys.addAll(words[i++].split(',').where((k) => k.isNotEmpty));
      }
      var column = b.label('$type $name', line, code: true);
      if (keys.isNotEmpty) column += ' ${keys.join(', ')}';
      if (i < words.length && words[i].startsWith('"')) {
        final comment = b.label(words[i++], line);
        if (comment.isNotEmpty) column += ' ($comment)';
      }
      e.columns.add(column);
    }
    return true;
  }
}

final class _Entity {
  _Entity(this.name);

  String name;
  final List<String> columns = [];
}
