library;

import 'package:board_core/board_core.dart';

final class Selection {
  factory Selection(Iterable<NodeId> ids) {
    final seen = <NodeId>{};
    final list = List<NodeId>.unmodifiable([
      for (final id in ids)
        if (seen.add(id)) id,
    ]);
    return list.isEmpty ? empty : Selection._(list, Set.unmodifiable(seen));
  }

  Selection._(this.ids, this._set);

  static final Selection empty = Selection._(
    List<NodeId>.unmodifiable(const <NodeId>[]),
    Set<NodeId>.unmodifiable(const <NodeId>{}),
  );

  final List<NodeId> ids;

  final Set<NodeId> _set;

  bool get isEmpty => ids.isEmpty;

  bool get isNotEmpty => ids.isNotEmpty;

  int get length => ids.length;

  NodeId? get single => ids.length == 1 ? ids.first : null;

  bool contains(NodeId id) => _set.contains(id);

  Set<NodeId> get asSet => _set;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Selection || other.ids.length != ids.length) return false;
    for (var i = 0; i < ids.length; i++) {
      if (ids[i] != other.ids[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(ids);

  @override
  String toString() => 'Selection(${ids.map((i) => i.value).join(', ')})';
}
