library;

import '../ai_diagram.dart';
import '../ai_layout.dart';
import 'mermaid_error.dart';
import 'mermaid_text.dart';

final class GraphNode {
  GraphNode(this.id, this.line);

  final String id;

  final int line;

  String label = '';

  bool labelled = false;

  AiShape shape = AiShape.box;

  String group = '';

  bool grouped = false;
}

final class GraphBuilder extends MermaidNotes {
  GraphBuilder(this.title);

  final String title;

  LayoutFlow flow = LayoutFlow.down;

  final Map<String, GraphNode> nodes = {};

  final List<AiDiagramEdge> edges = [];

  final Map<int, AiEdgeStyle> styles = {};

  final Map<int, AiEdgeEnds> ends = {};

  final Map<String, int> zoneIds = {};

  final Map<String, int> linked = {};

  GraphNode node(String id, int line, String group, {AiShape? shape}) {
    var n = nodes[id];
    if (n == null) {
      if (nodes.length >= AiDiagram.maxNodes) {
        throw MermaidError(line, MermaidProblem.tooManyNodes);
      }
      n = nodes[id] = GraphNode(id, line)..shape = shape ?? AiShape.box;
    }
    if (!n.grouped && group.isNotEmpty) {
      n
        ..group = group
        ..grouped = true;
    }
    return n;
  }

  void edge(
    String from,
    String to,
    String label,
    int line,
    AiEdgeStyle? style, [
    AiEdgeEnds? atEnds,
  ]) {
    if (edges.length >= AiDiagram.maxEdges) {
      throw MermaidError(line, MermaidProblem.tooManyEdges);
    }
    linked.putIfAbsent(from, () => line);
    linked.putIfAbsent(to, () => line);
    if (style != null) styles[edges.length] = style;
    if (atEnds != null) ends[edges.length] = atEnds;
    edges.add((from: from, to: to, label: label));
  }

  AiDiagram build() {
    for (final MapEntry(key: id, value: line) in linked.entries) {
      if (zoneIds.containsKey(id) && !(nodes[id]?.labelled ?? false)) {
        throw MermaidError(line, MermaidProblem.groupLink, shortPart(id));
      }
    }
    nodes.removeWhere(
      (id, n) =>
          zoneIds.containsKey(id) && !n.labelled && !linked.containsKey(id),
    );
    if (nodes.isEmpty) throw nothingRead();
    return AiDiagram(
      title: label(title, 1),
      nodes: [
        for (final n in nodes.values)
          (
            id: n.id,
            label: n.labelled ? n.label : label(n.id, n.line),
            shape: n.shape,
            group: n.group,
          ),
      ],
      edges: edges,
      flow: flow,
      styles: styles,
      ends: ends,
      showsAll: true,
    );
  }
}
