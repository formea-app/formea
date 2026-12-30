part of 'document.dart';

extension on _TxRun {
  List<Op> _buildInverse(
    Map<NodeId, Node> created,
    Map<NodeId, NodeChange> updated,
    Map<NodeId, Node> deleted,
  ) {
    final ops = <Op>[];
    final toCreate = deleted.values.toList();
    final toRestore = updated.values.toList();

    final reparented =
        deleted.isNotEmpty ||
        created.isNotEmpty ||
        toRestore.any((c) => c.keys.contains(K.parent));
    if (reparented) {
      final depthOf = _originalDepths();
      _sortByDepth(toCreate, (n) => depthOf(n.id));
      _sortByDepth(toRestore, (c) => depthOf(c.before.id));
    }

    for (final n in toCreate) {
      ops.add(CreateOp(n.id, n.kind, n.props));
    }
    for (final c in toRestore) {
      final before = c.before.props;
      ops.add(
        UpdateOp(
          c.before.id,
          adoptFrozenMap({for (final k in c.keys) k: before[k]}),
        ),
      );
    }

    for (final n in created.values) {
      if (!created.containsKey(n.parent)) ops.add(DeleteOp(n.id));
    }
    return ops;
  }

  int Function(NodeId id) _originalDepths() {
    final memo = <NodeId, int>{};
    NodeId? parentBefore(NodeId id) => _originals.containsKey(id)
        ? _originals[id]?.parent
        : doc._nodes[id]?.parent;
    bool existedBefore(NodeId id) => _originals.containsKey(id)
        ? _originals[id] != null
        : doc._nodes.containsKey(id);
    final limit = doc._nodes.length + _originals.length + 1;
    return (NodeId id) {
      final chain = <NodeId>[];
      NodeId? cur = id;
      var base = -1;
      while (cur != null && chain.length <= limit) {
        final known = memo[cur];
        if (known != null) {
          base = known;
          break;
        }
        chain.add(cur);
        final p = parentBefore(cur);
        cur = (p != null && existedBefore(p)) ? p : null;
      }
      for (var i = chain.length - 1; i >= 0; i--) {
        memo[chain[i]] = ++base;
      }
      return memo[id]!;
    };
  }

  static void _sortByDepth<T>(List<T> items, int Function(T item) depth) {
    final keyed = [
      for (var i = 0; i < items.length; i++) (depth(items[i]), i, items[i]),
    ]..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
    for (var i = 0; i < keyed.length; i++) {
      items[i] = keyed[i].$3;
    }
  }
}
