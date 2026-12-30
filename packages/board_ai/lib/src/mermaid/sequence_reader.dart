library;

import 'package:board_core/board_core.dart';

import '../ai_diagram.dart';
import '../sequence_diagram.dart';
import 'mermaid_error.dart';
import 'mermaid_text.dart';

const Map<String, ({bool dashed, Marker start, Marker end})> _arrows = {
  '<<-->>': (dashed: true, start: Marker.arrow, end: Marker.arrow),
  '<<->>': (dashed: false, start: Marker.arrow, end: Marker.arrow),
  '-->>': (dashed: true, start: Marker.none, end: Marker.arrow),
  '->>': (dashed: false, start: Marker.none, end: Marker.arrow),
  '--x': (dashed: true, start: Marker.none, end: Marker.slash),
  '-x': (dashed: false, start: Marker.none, end: Marker.slash),
  '--)': (dashed: true, start: Marker.none, end: Marker.arrowOpen),
  '-)': (dashed: false, start: Marker.none, end: Marker.arrowOpen),
  '-->': (dashed: true, start: Marker.none, end: Marker.none),
  '->': (dashed: false, start: Marker.none, end: Marker.none),
};

const Map<String, String> _frames = {
  'loop': '',
  'alt': 'else',
  'opt': '',
  'par': 'and',
  'par_over': 'and',
  'critical': 'option',
  'break': '',
};

RegExp _words(String pattern) =>
    RegExp(pattern, caseSensitive: false, unicode: true);

typedef _Open = ({
  String word,
  String name,
  int line,
  List<({String guard, List<SequenceStep> steps})> parts,
});

final class _Participant {
  _Participant(this.id, this.label);

  final String id;
  String label;
  bool person = false, created = false;
  String group = '';
}

final class SequenceReader extends MermaidNotes {
  SequenceReader(this.title);

  String title;

  final Map<String, _Participant> _participants = {};
  final List<SequenceStep> _steps = [];
  final List<_Open> _open = [];

  final Map<String, int> _ending = {};

  int? _number;
  int _by = 1;

  int _elements = 0, _links = 0;

  static final RegExp _participantLine = _words(
    r'^(create\s+)?(participant|actor)\s+(.+)$',
  );
  static final RegExp _noteLine = _words(
    r'^note\s+(right of|left of|over)\s+([^:,]+?)\s*(?:,\s*([^:]+?)\s*)?:(.*)$',
  );
  static final RegExp _activationLine = _words(
    r'^(activate|deactivate|destroy)\s+(.+)$',
  );
  static final RegExp _frameLine = _words(
    r'^(loop|alt|opt|par_over|par|critical|break)(?:\s+(.*))?$',
  );
  static final RegExp _partLine = _words(r'^(else|and|option)(?:\s+(.*))?$');
  static final RegExp _numberLine = _words(
    r'^autonumber(?:\s+(off|\d{1,6}))?(?:\s+(\d{1,6}))?$',
  );
  static final RegExp _titleLine = _words(r'^title(?:\s*:\s*|\s+)(.+)$');

  static final RegExp _colour = _words(
    r'^(?:(?:rgb|hsl)a?\([^)]*\)|#[0-9a-f]{3,8}\b|transparent\b|'
    r'(?:light|dark|medium|pale|deep)?(?:aqua|black|blue|brown|coral|cyan|'
    r'gold|gr[ae]y|green|indigo|ivory|khaki|lavender|lime|magenta|maroon|'
    r'navy|olive|orange|orchid|pink|plum|purple|red|salmon|silver|skyblue|'
    r'steelblue|tan|teal|tomato|turquoise|violet|wheat|white|yellow)\b)\s*',
  );

  void read(List<String> lines, int from) {
    for (var i = from; i < lines.length; i++) {
      var t = lines[i].trim();
      if (t.endsWith(';')) t = t.substring(0, t.length - 1).trim();
      if (t.isEmpty || t.startsWith('%%')) continue;
      if (!_line(t, i + 1)) leaveOut(i + 1, t);
    }
    if (_open.isNotEmpty) {
      throw MermaidError(
        _open.last.line,
        MermaidProblem.unclosed,
        _open.last.word,
      );
    }
    for (final MapEntry(key: id, value: line) in _ending.entries) {
      leaveOut(line, 'destroy $id');
    }
  }

  SequenceDiagram build() {
    if (_participants.isEmpty) throw nothingRead();
    return SequenceDiagram(
      title: label(title, 1),
      participants: [
        for (final p in _participants.values)
          (
            id: p.id,
            label: p.label,
            person: p.person,
            group: p.group,
            created: p.created,
          ),
      ],
      steps: _steps,
    );
  }

  List<SequenceStep> get _into {
    for (final o in _open.reversed) {
      if (o.parts.isNotEmpty) return o.parts.last.steps;
    }
    return _steps;
  }

  void _element(int line) {
    if (++_elements > AiDiagram.maxNodes) {
      throw MermaidError(line, MermaidProblem.tooManyNodes);
    }
  }

  void _link(int line) {
    if (++_links > AiDiagram.maxEdges) {
      throw MermaidError(line, MermaidProblem.tooManyEdges);
    }
  }

  bool _line(String t, int line) {
    if (_words(r'^end$').hasMatch(t)) {
      if (_open.isEmpty) return false;
      _open.removeLast();
      return true;
    }
    if (_participantLine.firstMatch(t) case final m?) {
      _declare(m, line);
      return true;
    }
    if (_words(r'^box(?:\s+(.*))?$').firstMatch(t) case final m?) {
      final name = (m.group(1) ?? '').replaceFirst(_colour, '');
      final n = _open.where((o) => o.word == 'box').length;
      if (n > 0) return false;
      _open.add((
        word: 'box',
        name: label(name, line),
        line: line,
        parts: const [],
      ));
      return true;
    }
    if (_words(r'^rect(?:\s.*)?$').hasMatch(t)) {
      _open.add((word: 'rect', name: '', line: line, parts: const []));
      return false;
    }
    if (_frameLine.firstMatch(t) case final m?) {
      _element(line);
      final word = m.group(1)!.toLowerCase();
      final parts = [
        (guard: label(m.group(2) ?? '', line), steps: <SequenceStep>[]),
      ];
      _into.add(SequenceFrame(word == 'par_over' ? 'par' : word, parts));
      _open.add((word: word, name: '', line: line, parts: parts));
      return true;
    }
    if (_partLine.firstMatch(t) case final m?) {
      if (_open.isEmpty ||
          _frames[_open.last.word] != m.group(1)!.toLowerCase()) {
        return false;
      }
      _element(line);
      _open.last.parts.add((
        guard: label(m.group(2) ?? '', line),
        steps: <SequenceStep>[],
      ));
      return true;
    }
    if (_noteLine.firstMatch(t) case final m?) {
      _element(line);
      final side = switch (m.group(1)!.toLowerCase()) {
        'left of' => SequenceSide.left,
        'right of' => SequenceSide.right,
        _ => SequenceSide.over,
      };
      final first = _named(m.group(2)!, line);
      final last = side == SequenceSide.over && m.group(3) != null
          ? _named(m.group(3)!, line)
          : first;
      _into.add(SequenceNote(side, first, last, _text(m.group(4)!, line)));
      return true;
    }
    if (_activationLine.firstMatch(t) case final m?) {
      final id = _named(m.group(2)!, line);
      if (m.group(1)!.toLowerCase() == 'destroy') {
        _ending[id] = line;
      } else {
        _link(line);
        final open = m.group(1)!.toLowerCase() == 'activate';
        _into.add(SequenceActivation(id, open: open));
      }
      return true;
    }
    if (_numberLine.firstMatch(t) case final m?) {
      final first = m.group(1)?.toLowerCase();
      _number = first == 'off' ? null : int.tryParse(first ?? '') ?? 1;
      _by = int.tryParse(m.group(2) ?? '') ?? 1;
      return true;
    }
    if (_titleLine.firstMatch(t) case final m?) {
      title = m.group(1)!;
      return true;
    }
    return _message(t, line);
  }

  void _declare(RegExpMatch m, int line) {
    var rest = m.group(3)!.trim();
    String? shown;
    var person = m.group(2)!.toLowerCase() == 'actor';
    var kind = '';
    final settings = RegExp(r'^(.+?)\s*@\{(.*?)\}\s*(.*)$').firstMatch(rest);
    if (settings != null) {
      String? value(String key) => RegExp(
        '"?$key"?\\s*:\\s*"([^"]*)"',
      ).firstMatch(settings.group(2)!)?.group(1);
      rest = '${settings.group(1)} ${settings.group(3)}'.trim();
      shown = value('alias');
      kind = value('type') ?? '';
      if (kind == 'actor') person = true;
      if (kind == 'actor' || kind == 'participant') kind = '';
    }
    final alias = _words(r'^(.+?)\s+as\s+(.+)$').firstMatch(rest);
    if (alias != null) {
      rest = alias.group(1)!;
      shown = alias.group(2);
    }
    final p = _participants[_named(rest, line)]!;
    if (shown != null) p.label = _text(shown, line);
    if (kind.isNotEmpty) p.label = '«${label(kind, line)}»\n${p.label}';
    p
      ..person = person
      ..created = m.group(1) != null;
    for (final o in _open) {
      if (o.word == 'box') p.group = o.name.isEmpty ? ' ' : o.name;
    }
  }

  String _named(String name, int line) {
    final id = unquoted(name.trim());
    if (!_participants.containsKey(id)) {
      _element(line);
      _participants[id] = _Participant(id, _text(id, line));
    }
    return id;
  }

  String _text(String raw, int line) => label(
    raw.trim().replaceFirst(_words(r'^(?:no)?wrap:\s*'), ''),
    line,
    breaks: true,
  );

  bool _message(String t, int line) {
    final colon = t.indexOf(':');
    final ends = colon < 0 ? t : t.substring(0, colon);
    ({String from, String to, String arrow, String sign})? best;
    var bestScore = -1;
    for (var i = 1; i < ends.length - 1; i++) {
      final arrow = _arrows.keys
          .where((a) => ends.startsWith(a, i))
          .firstOrNull;
      if (arrow == null) continue;
      final from = ends.substring(0, i).trim();
      var to = ends.substring(i + arrow.length).trim();
      var sign = '';
      if (to.startsWith('+') || to.startsWith('-')) {
        sign = to[0];
        to = to.substring(1).trim();
      }
      if (from.isEmpty || !_isName(from) || !_isName(to)) continue;
      final score =
          (_participants.containsKey(unquoted(from)) ? 2 : 0) +
          (_participants.containsKey(unquoted(to)) ? 2 : 0) +
          (arrow.endsWith('x') || arrow.endsWith(')') ? 0 : 1);
      if (score > bestScore) {
        best = (from: from, to: to, arrow: arrow, sign: sign);
        bestScore = score;
      }
    }
    if (best == null) return false;
    _link(line);
    final from = _named(best.from, line), to = _named(best.to, line);
    var text = colon < 0 ? '' : _text(t.substring(colon + 1), line);
    if (_number case final n?) {
      text = text.isEmpty ? '$n' : '$n. $text';
      _number = n + _by;
    }
    final look = _arrows[best.arrow]!;
    final ended = [to, from].where(_ending.containsKey).firstOrNull ?? '';
    _ending.remove(ended);
    _into.add(
      SequenceMessage(
        from,
        to,
        text,
        dashed: look.dashed,
        start: look.start,
        end: look.end,
        opens: best.sign == '+',
        closes: best.sign == '-',
        destroys: ended,
      ),
    );
    return true;
  }

  static bool _isName(String s) =>
      s.isNotEmpty && !RegExp(r'[<>;,|\\]|--|//|\(\)').hasMatch(s);
}
