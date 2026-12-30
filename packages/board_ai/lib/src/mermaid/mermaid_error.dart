library;

import '../ai_diagram.dart';

enum MermaidProblem {
  empty,

  tooLong,

  unsupportedKind,

  noHeader,

  syntax,

  unsupported,

  groupLink,

  unclosed,

  tooManyNodes,

  tooManyEdges,

  noNodes,
}

final class MermaidError implements Exception {
  const MermaidError(this.line, this.problem, [this.detail = '']);

  final int line;

  final MermaidProblem problem;

  final String detail;

  String get message {
    final where = line > 0 ? 'Line $line: ' : '';
    final what = switch (problem) {
      MermaidProblem.empty => 'There is no Mermaid text.',
      MermaidProblem.tooLong =>
        'The text is longer than $maxMermaidChars characters.',
      MermaidProblem.unsupportedKind =>
        '"$detail" diagrams are not supported. $_kinds are.',
      MermaidProblem.noHeader =>
        'The first line must say the kind of diagram: "flowchart TD", '
            '"graph LR", "stateDiagram-v2", "sequenceDiagram", '
            '"classDiagram" or "erDiagram".',
      MermaidProblem.syntax => 'Not understood: "$detail".',
      MermaidProblem.unsupported => '$detail is not supported.',
      MermaidProblem.groupLink =>
        'A link to "$detail" as a whole is not supported. Link to one of '
            'the elements inside it.',
      MermaidProblem.unclosed => '"$detail" is never closed.',
      MermaidProblem.tooManyNodes =>
        'More than ${AiDiagram.maxNodes} elements.',
      MermaidProblem.tooManyEdges => 'More than ${AiDiagram.maxEdges} links.',
      MermaidProblem.noNodes => 'The text describes no element.',
    };
    return '$where$what';
  }

  @override
  String toString() => 'MermaidError($message)';
}

const String _kinds =
    'Flowcharts (graph, flowchart), states (stateDiagram-v2), sequences '
    '(sequenceDiagram), classes (classDiagram) and entities (erDiagram)';

const int maxMermaidChars = 20000;
