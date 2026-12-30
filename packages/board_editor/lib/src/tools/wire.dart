library;

import 'package:board_core/board_core.dart';

import '../controller.dart';
import 'attach.dart';

const Map<String, Object?> wireProps = {
  K.route: 'elbow',
  K.startMarker: 'none',
  K.endMarker: 'none',
  K.corner: 0,
};

const Map<String, Object?> wireToolArgs = {
  'route': 'elbow',
  'startMarker': 'none',
  'endMarker': 'none',
  'sticky': true,
};

bool isWireTool(Map<String, Object?> args) =>
    wireToolArgs.entries.every((e) => args[e.key] == e.value);

bool isWiredNode(EditorController c, NodeId id) =>
    isSymbol(c, c.document.node(id));

bool isSymbol(EditorController c, Node? n) =>
    n is ShapeNode && c.shapes.resolve(n.shape).isWired;

bool isWireBetween(
  EditorController c,
  Endpoint from,
  Endpoint to, {
  Node? target,
}) =>
    startsWire(c, from) &&
    switch (to) {
      BoundEndpoint(:final node) => isSymbol(
        c,
        target ?? c.document.node(node),
      ),
      FreeEndpoint() => true,
    };

bool startsWire(EditorController c, Endpoint from) =>
    from is BoundEndpoint && isWiredNode(c, from.node);

List<ShapePort> terminalsOf(EditorController c, Node n) {
  final ports = portsOf(c, n);
  final own = [
    for (final p in ports)
      if (!const {'n', 'e', 's', 'w'}.contains(p.id)) p,
  ];
  return own.isEmpty ? ports : own;
}
