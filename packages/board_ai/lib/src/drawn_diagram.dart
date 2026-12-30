library;

import 'package:board_core/board_core.dart';

final class DrawnDiagram {
  const DrawnDiagram({
    required this.zones,
    required this.elements,
    required this.connectors,
    this.extras = const [],
  });

  final List<NodeId> zones;

  final Map<String, NodeId> elements;

  final List<NodeId> extras;

  final List<NodeId> connectors;

  List<NodeId> get ids => [
    ...zones,
    ...elements.values,
    ...extras,
    ...connectors,
  ];
}
