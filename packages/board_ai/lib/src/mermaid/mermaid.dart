library;

import 'package:board_editor/board_editor.dart';

import '../ai_diagram.dart';
import '../ai_layout.dart';
import '../drawn_diagram.dart';
import '../graph_drawing.dart';
import '../sequence_diagram.dart';
import '../sequence_drawing.dart';
import 'class_reader.dart';
import 'entity_reader.dart';
import 'flowchart_reader.dart';
import 'graph_builder.dart';
import 'mermaid_error.dart';
import 'mermaid_text.dart';
import 'sequence_reader.dart';
import 'state_reader.dart';

sealed class MermaidDiagram {
  const MermaidDiagram(this.notDrawn);

  final List<MermaidLine> notDrawn;

  int get elements;

  int get links;
}

final class MermaidGraph extends MermaidDiagram {
  const MermaidGraph(this.graph, super.notDrawn);

  final AiDiagram graph;

  @override
  int get elements => graph.nodes.length;

  @override
  int get links => graph.edges.length;
}

final class MermaidSequence extends MermaidDiagram {
  const MermaidSequence(this.sequence, super.notDrawn);

  final SequenceDiagram sequence;

  @override
  int get elements => sequence.elements;

  @override
  int get links => sequence.messages;
}

MermaidDiagram readMermaid(String source) {
  if (source.length > maxMermaidChars) {
    throw const MermaidError(0, MermaidProblem.tooLong);
  }
  final lines = source
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .split('\n');
  var at = 0;
  var title = '';
  bool blank(String s) {
    final t = s.trim();
    return t.isEmpty || t.startsWith('%%');
  }

  while (at < lines.length && blank(lines[at])) {
    at++;
  }
  if (at < lines.length && lines[at].trim().startsWith('```')) {
    lines[at] = '';
    for (var i = lines.length - 1; i > at; i--) {
      if (lines[i].trim().isEmpty) continue;
      if (lines[i].trim() == '```') lines[i] = '';
      break;
    }
  }
  _dropSettings(lines);
  while (at < lines.length && blank(lines[at])) {
    at++;
  }
  if (at < lines.length && lines[at].trim() == '---') {
    var close = -1;
    for (var i = at + 1; i < lines.length; i++) {
      if (lines[i].trim() == '---') {
        close = i;
        break;
      }
      final m = RegExp(r'^\s*title\s*:\s*(.+)$').firstMatch(lines[i]);
      if (m != null) title = unquoted(m.group(1)!.trim());
    }
    if (close < 0) {
      throw MermaidError(at + 1, MermaidProblem.unclosed, '---');
    }
    at = close + 1;
  }
  while (at < lines.length && blank(lines[at])) {
    at++;
  }
  if (at >= lines.length) throw const MermaidError(0, MermaidProblem.empty);

  final header = lines[at].trim();
  final kind = RegExp(r'^[A-Za-z][\w-]*').firstMatch(header)?.group(0) ?? '';
  if (kind == 'sequenceDiagram') {
    final reader = SequenceReader(title);
    _dropDescriptions(lines, at + 1, reader);
    reader.read(lines, at + 1);
    return MermaidSequence(reader.build(), reader.leftOut);
  }
  final b = GraphBuilder(title);
  _dropDescriptions(lines, at + 1, b);
  final flowchart = RegExp(
    r'^(?:graph|flowchart(?:-elk)?)(?![\w-])\s*(TB|TD|BT|RL|LR)?\s*;?\s*(.*)$',
  ).firstMatch(header);
  if (flowchart != null) {
    b.flow = flowWord(flowchart.group(1)) ?? LayoutFlow.down;
    FlowchartReader(b).read(lines, at, flowchart.group(2)!);
  } else if (RegExp(r'^stateDiagram(?:-v2)?\s*;?\s*$').hasMatch(header)) {
    StateReader(b).read(lines, at + 1);
  } else if (kind == 'classDiagram' || kind == 'classDiagram-v2') {
    ClassReader(b).read(lines, at + 1);
  } else if (kind == 'erDiagram') {
    EntityReader(b).read(lines, at + 1);
  } else if (_otherKinds.contains(kind)) {
    throw MermaidError(at + 1, MermaidProblem.unsupportedKind, kind);
  } else {
    throw MermaidError(at + 1, MermaidProblem.noHeader);
  }
  return MermaidGraph(b.build(), b.leftOut);
}

DrawnDiagram drawMermaid(
  EditorController c,
  MermaidDiagram diagram, {
  String label = 'Insert diagram',
}) => switch (diagram) {
  MermaidGraph(:final graph) => insertAiDiagram(c, graph, label: label),
  MermaidSequence(:final sequence) => insertSequence(c, sequence, label: label),
};

const Set<String> _otherKinds = {
  'gantt',
  'pie',
  'journey',
  'gitGraph',
  'mindmap',
  'timeline',
  'quadrantChart',
  'requirementDiagram',
  'C4Context',
  'C4Container',
  'C4Component',
  'C4Dynamic',
  'C4Deployment',
  'sankey-beta',
  'xychart-beta',
  'block-beta',
  'packet-beta',
  'architecture-beta',
  'kanban',
  'zenuml',
};

void _dropSettings(List<String> lines) {
  for (var i = 0; i < lines.length; i++) {
    if (!lines[i].trimLeft().startsWith('%%{')) continue;
    final from = i;
    while (i < lines.length - 1 && !lines[i].contains('}%%')) {
      i++;
    }
    if (!lines[i].contains('}%%')) return;
    for (var j = from; j <= i; j++) {
      lines[j] = '';
    }
  }
}

void _dropDescriptions(List<String> lines, int from, MermaidNotes notes) {
  for (var i = from; i < lines.length; i++) {
    final t = lines[i].trim();
    if (!RegExp(r'^acc(?:Title|Descr)\s*[:{]').hasMatch(t)) continue;
    notes.leaveOut(i + 1, t);
    lines[i] = '';
    if (!t.contains('{')) continue;
    var done = t.contains('}');
    while (!done && ++i < lines.length) {
      done = lines[i].contains('}');
      if (lines[i].trim() != '}') notes.leaveOut(i + 1, lines[i]);
      lines[i] = '';
    }
  }
}
