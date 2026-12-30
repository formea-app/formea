library;

import 'package:board_core/board_core.dart';

import 'ai_layout.dart';

enum AiShape {
  box,

  round,

  diamond,

  circle,

  cylinder,

  actor,

  cloud,

  note,

  hexagon,

  parallelogram,

  trapezoid,

  stadium,

  subroutine,

  initial,

  terminal,

  choice,

  bar,

  classifier,

  interface,

  entity;

  bool get isList => this == classifier || this == interface || this == entity;

  static const List<AiShape> named = [
    box,
    round,
    diamond,
    circle,
    cylinder,
    actor,
    cloud,
    note,
  ];

  static AiShape parse(Object? name) =>
      named.firstWhere((s) => s.name == name, orElse: () => box);
}

typedef AiDiagramNode = ({
  String id,
  String label,
  AiShape shape,
  String group,
});

typedef AiDiagramEdge = ({String from, String to, String label});

typedef AiEdgeStyle = ({Dash dash, bool thick, Marker start, Marker end});

typedef AiEdgeEnds = ({String start, String end});

final class AiDiagram {
  const AiDiagram({
    required this.title,
    required this.nodes,
    required this.edges,
    this.flow = LayoutFlow.down,
    this.styles = const {},
    this.ends = const {},
    this.showsAll = false,
  });

  final String title;

  final List<AiDiagramNode> nodes;

  final List<AiDiagramEdge> edges;

  final LayoutFlow flow;

  final Map<int, AiEdgeStyle> styles;

  final Map<int, AiEdgeEnds> ends;

  final bool showsAll;

  static const int maxNodes = 80, maxEdges = 200;

  static const int maxLabel = 200;

  static AiDiagram? tryParse(Object? data) {
    if (data is! Map<String, Object?>) return null;
    String text(Object? v) {
      final s = v is String ? v.trim() : '';
      return s.length > maxLabel ? s.substring(0, maxLabel) : s;
    }

    final nodes = <AiDiagramNode>[];
    final seen = <String>{};
    if (data['nodes'] case final List<Object?> list) {
      for (final e in list) {
        if (nodes.length >= maxNodes) break;
        if (e is! Map<String, Object?>) continue;
        final id = text(e['id']);
        if (id.isEmpty || !seen.add(id)) continue;
        nodes.add((
          id: id,
          label: text(e['label']),
          shape: AiShape.parse(e['shape']),
          group: text(e['group']),
        ));
      }
    }
    if (nodes.isEmpty) return null;
    final edges = <AiDiagramEdge>[];
    if (data['edges'] case final List<Object?> list) {
      for (final e in list) {
        if (edges.length >= maxEdges) break;
        if (e is! Map<String, Object?>) continue;
        final from = text(e['from']), to = text(e['to']);
        if (!seen.contains(from) || !seen.contains(to)) continue;
        edges.add((from: from, to: to, label: text(e['label'])));
      }
    }
    return AiDiagram(title: text(data['title']), nodes: nodes, edges: edges);
  }
}
