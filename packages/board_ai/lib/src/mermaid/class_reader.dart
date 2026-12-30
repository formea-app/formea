library;

import 'package:board_core/board_core.dart';

import '../ai_diagram.dart';
import 'graph_builder.dart';
import 'mermaid_error.dart';
import 'mermaid_text.dart';

const String _name = r'(?:`[^`]+`|[\p{L}\p{N}_]+(?:[-.][\p{L}\p{N}_]+)*)';

const String _typed = '($_name)(~.+?~+)?';

final RegExp _looks = RegExp(
  r'^(?:classDef|cssClass|style|click|link|callback|hide)(?![\w-])',
);

final class ClassReader {
  ClassReader(this.b);

  final GraphBuilder b;

  final Map<String, _Class> _classes = {};

  ({String name, int line})? _space;

  ({_Class into, int line})? _body;

  int _notes = 0;

  static final RegExp _classLine = RegExp(
    '^class\\s+$_typed\\s*(?:\\[\\s*"?(.*?)"?\\s*\\])?\\s*'
    '(?::::[\\w-]+)?\\s*(?:<<(.+?)>>)?\\s*(?:(\\{)(.*))?\$',
    unicode: true,
  );
  static final RegExp _memberLine = RegExp(
    '^$_typed\\s*:\\s*(.+)\$',
    unicode: true,
  );
  static final RegExp _stereotypeLine = RegExp(
    '^<<(.+?)>>\\s*($_name)\$',
    unicode: true,
  );
  static final RegExp _noteLine = RegExp(
    '^note(?:\\s+for\\s+($_name))?\\s+"(.*)"\$',
    unicode: true,
  );
  static final RegExp _spaceLine = RegExp(
    '^namespace\\s+($_name)\\s*(?:\\[\\s*"?(.*?)"?\\s*\\])?\\s*\\{\$',
    unicode: true,
  );
  static final RegExp _relation = RegExp(
    '^$_typed\\s*(?:"([^"]*)"\\s*)?(<\\||\\(\\)|[*o<])?(--|\\.\\.)'
    '(\\|>|\\(\\)|[*o>])?\\s*(?:"([^"]*)"\\s*)?$_typed\\s*(?::\\s*(.*))?\$',
    unicode: true,
  );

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
    if (_space case final space?) {
      throw MermaidError(
        space.line,
        MermaidProblem.unclosed,
        shortPart(space.name),
      );
    }
    for (final MapEntry(key: id, value: c) in _classes.entries) {
      b.nodes[id]!
        ..shape = c.isInterface ? AiShape.interface : AiShape.classifier
        ..label = c.text
        ..labelled = true;
    }
  }

  bool _line(String t, int line) {
    if (_body case final body?) {
      if (t == '}') {
        _body = null;
      } else {
        _member(body.into, t, line);
      }
      return true;
    }
    if (t == '}') {
      if (_space == null) return false;
      _space = null;
      return true;
    }
    if (_looks.hasMatch(t)) return false;
    if (RegExp(r'^direction\s+(TB|TD|BT|RL|LR)$').firstMatch(t) case final m?) {
      if (_space != null) return false;
      b.flow = flowWord(m.group(1))!;
      return true;
    }
    if (_spaceLine.firstMatch(t) case final m?) {
      if (_space != null) return false;
      final name = m.group(2) ?? _bare(m.group(1)!);
      _space = (name: b.label(name, line), line: line);
      return true;
    }
    if (_noteLine.firstMatch(t) case final m?) {
      _note(m.group(1), m.group(2)!, line);
      return true;
    }
    if (_stereotypeLine.firstMatch(t) case final m?) {
      _class(m.group(2)!, null, line).stereotypes.add(b.label(m[1]!, line));
      return true;
    }
    if (_classLine.firstMatch(t) case final m?) {
      final c = _class(m.group(1)!, m.group(2), line);
      if (m.group(3) case final name?) c.name = b.label(name, line);
      if (m.group(4) case final s?) c.stereotypes.add(b.label(s, line));
      if (m.group(5) == null) return true;
      final rest = m.group(6)!.trim();
      if (!rest.endsWith('}')) {
        _body = (into: c, line: line);
        if (rest.isNotEmpty) _member(c, rest, line);
        return true;
      }
      for (final part in rest.substring(0, rest.length - 1).split(';')) {
        if (part.trim().isNotEmpty) _member(c, part.trim(), line);
      }
      return true;
    }
    if (_relation.firstMatch(t) case final m?) {
      _relate(m, line);
      return true;
    }
    if (_memberLine.firstMatch(t) case final m?) {
      _member(_class(m.group(1)!, m.group(2), line), m.group(3)!, line);
      return true;
    }
    return false;
  }

  _Class _class(String name, String? types, int line) {
    final id = _bare(name);
    b.node(id, line, _space?.name ?? '');
    final c = _classes[id] ??= _Class(b.label(id, line));
    if (types != null) c.types = _generics('T$types').substring(1);
    return c;
  }

  void _member(_Class into, String text, int line) {
    if (RegExp(r'^<<(.+?)>>$').firstMatch(text) case final m?) {
      into.stereotypes.add(b.label(m.group(1)!, line));
      return;
    }
    final method = text.contains('(');
    var mark = '';
    var s = text.replaceFirstMapped(RegExp(r'([$*])\s*$|(?<=\))\s*([$*])'), (
      m,
    ) {
      mark = m[1] ?? m[2]!;
      return '';
    });
    s = _generics(b.label(s, line, code: true));
    if (mark.isNotEmpty) s += mark == r'$' ? ' {static}' : ' {abstract}';
    if (s.isNotEmpty) (method ? into.methods : into.fields).add(s);
  }

  void _relate(RegExpMatch m, int line) {
    final from = _bare(m.group(1)!), to = _bare(m.group(8)!);
    _class(m.group(1)!, m.group(2), line);
    _class(m.group(8)!, m.group(9), line);
    final start = m.group(3), end = m.group(7);
    b.edge(
      from,
      to,
      _generics(b.label(m.group(10) ?? '', line)),
      line,
      (
        dash: m.group(5) == '..' ? Dash.dashed : Dash.solid,
        thick: false,
        start: _end(m.group(4)),
        end: _end(m.group(6)),
      ),
      start == null && end == null
          ? null
          : (start: b.label(start ?? '', line), end: b.label(end ?? '', line)),
    );
  }

  void _note(String? about, String text, int line) {
    final id = '[note]${_notes++}';
    final of = about == null ? null : _bare(about);
    if (of != null) _class(about!, null, line);
    b.node(id, line, of == null ? '' : b.nodes[of]!.group)
      ..shape = AiShape.note
      ..label = b.label(text, line)
      ..labelled = true;
    if (of == null) return;
    b.edge(id, of, '', line, (
      dash: Dash.dotted,
      thick: false,
      start: Marker.none,
      end: Marker.none,
    ));
  }
}

Marker _end(String? mark) => switch (mark) {
  '<|' || '|>' => Marker.triangleOpen,
  '*' => Marker.diamond,
  'o' => Marker.diamondOpen,
  '<' || '>' => Marker.arrowOpen,
  '()' => Marker.circleOpen,
  _ => Marker.none,
};

String _bare(String name) => name.startsWith('`') && name.length > 1
    ? name.substring(1, name.length - 1)
    : name;

String _generics(String s) {
  final out = StringBuffer();
  var open = 0;
  for (var i = 0; i < s.length; i++) {
    if (s[i] != '~') {
      out.write(s[i]);
    } else if (i > 0 &&
        isWordAt(s, i - 1) &&
        isWordAt(s, i + 1) &&
        s.contains('~', i + 1)) {
      out.write('<');
      open++;
    } else if (open > 0) {
      out.write('>');
      open--;
    } else {
      out.write('~');
    }
  }
  return out.toString();
}

final class _Class {
  _Class(this.name);

  String name;
  String types = '';
  final List<String> stereotypes = [], fields = [], methods = [];

  bool get isInterface => stereotypes.any(
    (s) => const {'interface', 'abstract'}.contains(s.toLowerCase()),
  );

  String get text => [
    [for (final s in stereotypes) '«$s»', '$name$types'].join('\n'),
    if (fields.isNotEmpty) fields.join('\n'),
    if (methods.isNotEmpty) methods.join('\n'),
  ].join('\n$sectionSeparator\n');
}
