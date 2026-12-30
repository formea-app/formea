library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

final class NodeBatch {
  NodeBatch(this.c) : ops = [] {
    layer = c.ensureLayer(ops);
    _order = c.document.orderAtEnd(layer);
  }

  final EditorController c;

  final List<Op> ops;

  late final NodeId layer;
  final Set<NodeId> _taken = {};
  late String _order;

  NodeId id() {
    final id = c.newId(exclude: _taken);
    _taken.add(id);
    return id;
  }

  String order() {
    final o = _order;
    _order = FractionalIndex.between(_order, null);
    return o;
  }
}
