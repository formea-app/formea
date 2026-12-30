library;

import 'package:board_ai/board_ai.dart';

import '../args.dart';
import '../failure.dart';
import '../limits.dart';
import '../session.dart';
import 'read_tools.dart';
import 'tool.dart';

List<ToolSpec> diagramTools(ToolContext ctx) => [
  ToolSpec(
    name: 'add_diagram',
    title: 'Add a diagram',
    description:
        'Draws a whole diagram from a description and lays it out '
        'top-down automatically: nodes, the edges between them and optional '
        'groups (drawn as zones). The best tool for flowcharts, '
        'architectures and processes: give the structure, not coordinates. '
        'Node shapes: box, round, diamond (a decision), circle, cylinder (a '
        'database), actor (a person), cloud (an external service), note. '
        'Returns the id of every node and connector it drew.',
    properties: {
      'path': pathProperty,
      'page': pageProperty,
      'title': const {
        'type': 'string',
        'maxLength': AiDiagram.maxLabel,
        'description': 'What the diagram shows. Not drawn.',
      },
      'nodes': const {
        'type': 'array',
        'minItems': 1,
        'maxItems': AiDiagram.maxNodes,
        'items': {
          'type': 'object',
          'properties': {
            'id': {
              'type': 'string',
              'maxLength': AiDiagram.maxLabel,
              'description': 'Your own short id, used by the edges.',
            },
            'label': {'type': 'string', 'maxLength': AiDiagram.maxLabel},
            'shape': {'type': 'string', 'description': 'Default "box".'},
            'group': {
              'type': 'string',
              'maxLength': AiDiagram.maxLabel,
              'description': 'Name of the zone this node belongs to.',
            },
          },
          'required': ['id'],
        },
      },
      'edges': const {
        'type': 'array',
        'maxItems': AiDiagram.maxEdges,
        'items': {
          'type': 'object',
          'properties': {
            'from': {'type': 'string', 'maxLength': AiDiagram.maxLabel},
            'to': {'type': 'string', 'maxLength': AiDiagram.maxLabel},
            'label': {'type': 'string', 'maxLength': AiDiagram.maxLabel},
          },
          'required': ['from', 'to'],
        },
      },
    },
    required: const ['path', 'nodes'],
    run: (a) => _diagram(ctx, a),
  ),
  ToolSpec(
    name: 'add_mermaid',
    title: 'Add a diagram from Mermaid',
    description:
        'Draws a diagram written as Mermaid text, as real shapes and '
        'connectors laid out automatically. Reads flowcharts ("flowchart" '
        'or "graph" with TD, BT, LR or RL; every node shape; links with '
        'labels, dashed, thick, with other ends; subgraphs, drawn as '
        'zones), state diagrams ("stateDiagram-v2"), sequence diagrams '
        '("sequenceDiagram": participants, actors, messages, activations, '
        'notes, alt, opt, loop, par, critical, break, box), class diagrams '
        '("classDiagram") and entity diagrams ("erDiagram"). Other kinds '
        'are refused. A flowchart or a state diagram is read in full or not '
        'at all: a line that is not understood is reported with its number '
        'and nothing is drawn. In every kind, the lines that are left out '
        '(colours, clicks, what is not understood) come back in "notDrawn" '
        'with their numbers. At most ${AiDiagram.maxNodes} elements and '
        '${AiDiagram.maxEdges} links. Returns the id of every node and '
        'connector it drew.',
    properties: {
      'path': pathProperty,
      'page': pageProperty,
      'mermaid': const {
        'type': 'string',
        'maxLength': maxMermaidChars,
        'description':
            'The Mermaid text, starting with its kind: "flowchart LR", '
            '"graph TD", "stateDiagram-v2", "sequenceDiagram", '
            '"classDiagram" or "erDiagram".',
      },
    },
    required: const ['path', 'mermaid'],
    run: (a) => _mermaid(ctx, a),
  ),
];

Map<String, Object?> _mermaid(ToolContext ctx, Args a) {
  final path = a.requiredString('path', max: Limits.maxPathLength);
  final source = a.string('mermaid', max: maxMermaidChars, trim: false);
  if (source == null || source.trim().isEmpty) {
    throw const ToolFailure('"mermaid" is required.');
  }
  final MermaidDiagram diagram;
  try {
    diagram = readMermaid(source);
  } on MermaidError catch (e) {
    throw ToolFailure('${e.message} Nothing was drawn.');
  }
  return ctx.mutate(path, 'add_mermaid', (s) {
    s.usePage(a.page());
    return {
      ..._drawn(s, drawMermaid(s.editor, diagram)),
      if (diagram.notDrawn.isNotEmpty)
        'notDrawn': [
          for (final l in diagram.notDrawn) 'Line ${l.line}: ${l.text}',
        ],
    };
  });
}

Map<String, Object?> _diagram(ToolContext ctx, Args a) {
  final path = a.requiredString('path', max: Limits.maxPathLength);
  final nodes = a.list('nodes', max: AiDiagram.maxNodes);
  final edges = a.list('edges', max: AiDiagram.maxEdges);
  final diagram = AiDiagram.tryParse({
    'title': a.string('title', max: AiDiagram.maxLabel),
    'nodes': nodes,
    'edges': edges,
  });
  if (diagram == null) {
    throw const ToolFailure('"nodes" needs at least one node with an "id".');
  }
  return ctx.mutate(path, 'add_diagram', (s) {
    s.usePage(a.page());
    return {
      ..._drawn(s, insertAiDiagram(s.editor, diagram)),
      if (nodes.length != diagram.nodes.length)
        'ignoredNodes': nodes.length - diagram.nodes.length,
      if (edges.length != diagram.edges.length)
        'ignoredEdges': edges.length - diagram.edges.length,
    };
  });
}

Map<String, Object?> _drawn(DocSession s, DrawnDiagram drawn) {
  final bounds = s.scene.boundsOfAll(drawn.ids);
  return {
    'page': s.numberOf(s.editor.pageId),
    'nodes': {
      for (final MapEntry(key: name, value: id) in drawn.elements.entries)
        if (!name.startsWith('[')) name: id.value,
    },
    'connectors': [for (final id in drawn.connectors) id.value],
    if (drawn.zones.isNotEmpty)
      'zones': [for (final id in drawn.zones) id.value],
    if (bounds != null) 'bounds': rectJson(bounds),
  };
}
