library;

import '../model/keys.dart';
import '../model/node.dart';
import '../util/ids.dart';
import 'op.dart';
import 'transaction.dart';

final class ChangeSet {
  ChangeSet({
    Map<NodeId, Node> created = const {},
    Map<NodeId, NodeChange> updated = const {},
    Map<NodeId, Node> deleted = const {},
    List<Op> inverse = const [],
  }) : created = Map.unmodifiable(created),
       updated = Map.unmodifiable(updated),
       deleted = Map.unmodifiable(deleted),
       inverse = List.unmodifiable(inverse);

  static final ChangeSet empty = ChangeSet();

  final Map<NodeId, Node> created;

  final Map<NodeId, NodeChange> updated;

  final Map<NodeId, Node> deleted;

  final List<Op> inverse;

  bool get isEmpty => created.isEmpty && updated.isEmpty && deleted.isEmpty;

  bool get structureChanged =>
      created.isNotEmpty ||
      deleted.isNotEmpty ||
      updated.values.any(
        (c) => c.keys.contains(K.parent) || c.keys.contains(K.order),
      );

  late final Set<NodeId> touched = Set.unmodifiable({
    ...created.keys,
    ...updated.keys,
    ...deleted.keys,
  });

  @override
  String toString() =>
      'ChangeSet(created: ${created.length}, updated: ${updated.length}, '
      'deleted: ${deleted.length})';
}

final class NodeChange {
  NodeChange(this.before, this.after, Set<String> keys)
    : keys = Set<String>.unmodifiable(keys);

  final Node before;

  final Node after;

  final Set<String> keys;

  @override
  String toString() => 'NodeChange(${after.id.value}, $keys)';
}

final class DocumentChange {
  const DocumentChange(this.transaction, this.changes);

  final Transaction transaction;

  final ChangeSet changes;
}
