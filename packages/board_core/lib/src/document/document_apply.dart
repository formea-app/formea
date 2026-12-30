part of 'document.dart';

final class _TxRun {
  _TxRun(this.doc, {required this.lenient, required this.restoring});

  final Document doc;

  final bool lenient;

  final bool restoring;

  NodeId? _lastPageGone;

  final List<(Node?, Node?)> _journal = [];

  final Map<NodeId, Node?> _originals = {};

  final Set<NodeId> _deletedHere = {};

  void apply(Op op, int index) {
    switch (op) {
      case CreateOp():
        _create(op, index);
      case UpdateOp():
        _update(op, index);
      case DeleteOp():
        _delete(op, index);
    }
  }

  void _create(CreateOp op, int index) {
    final id = op.id;
    final kind = op.kind;
    if (!NodeId.isValid(id.value)) {
      return _reject(index, op, 'invalid id "${id.value}"');
    }
    if (doc._nodes.containsKey(id)) {
      return _reject(index, op, 'node ${id.value} already exists');
    }
    if (_deletedHere.contains(id)) {
      return _reject(
        index,
        op,
        'node ${id.value} was deleted earlier in this transaction',
      );
    }
    if (kind.isEmpty || kind == NodeKind.doc) {
      return _reject(index, op, 'cannot create a node of kind "$kind"');
    }
    var props = op.props;
    if (props.has(K.id) || props.has(K.kind)) {
      if (!lenient) return _reject(index, op, '"id"/"kind" are not props');
      props = props.merged({K.id: null, K.kind: null});
    }
    final probe = Node.decode(id, kind, props);
    final parentId = probe.parent;
    if (!lenient) {
      if (parentId == null) {
        if (restoring) return _record(id, null, probe);
        return _reject(index, op, 'missing parent');
      }
      final parent = doc._nodes[parentId];
      if (parent == null) {
        return _reject(index, op, 'parent ${parentId.value} does not exist');
      }
      if (!restoring && !Node.canParent(parent.kind, kind)) {
        return _reject(index, op, 'a ${parent.kind} cannot contain a $kind');
      }
      if (_wouldCycle(id, parentId)) {
        return _reject(
          index,
          op,
          'parent ${parentId.value} would form a cycle',
        );
      }
      if (!restoring && !FractionalIndex.isValid(probe.order)) {
        return _reject(index, op, 'invalid order "${probe.order}"');
      }
      _record(id, null, probe);
      return;
    }
    final patch = <String, Object?>{};
    if (parentId != null && _wouldCycle(id, parentId)) {
      patch[K.parent] = null;
    } else if (parentId != null && !FractionalIndex.isValid(probe.order)) {
      patch[K.order] = doc.orderAtEnd(parentId);
    }
    _record(id, null, patch.isEmpty ? probe : probe.patched(patch));
  }

  void _update(UpdateOp op, int index) {
    final old = doc._nodes[op.id];
    if (old == null) {
      return _reject(index, op, 'node ${op.id.value} does not exist');
    }
    var patch = op.patch;
    if (patch.containsKey(K.id) || patch.containsKey(K.kind)) {
      if (!lenient) return _reject(index, op, 'kind and id cannot change');
      patch = {...patch}..removeWhere((k, _) => k == K.id || k == K.kind);
    }
    final isRoot = op.id == NodeId.root;
    if (isRoot && (patch.containsKey(K.parent) || patch.containsKey(K.order))) {
      if (!lenient) {
        return _reject(index, op, 'the root has no parent or order');
      }
      patch = {...patch}..removeWhere((k, _) => k == K.parent || k == K.order);
    }
    if (lenient && !isRoot && patch.containsKey(K.order)) {
      final o = patch[K.order];
      if (o is! String || !FractionalIndex.isValid(o)) {
        patch = {...patch}..remove(K.order);
      }
    }
    if (!_patchChanges(old.props, patch)) return;

    if (!isRoot && patch.containsKey(K.parent)) {
      final raw = patch[K.parent];
      final newParent = (raw is String && NodeId.isValid(raw))
          ? NodeId(raw)
          : null;
      if (!lenient) {
        if (newParent == null) {
          return _reject(index, op, 'invalid parent "$raw"');
        }
        final parent = doc._nodes[newParent];
        if (parent == null) {
          return _reject(index, op, 'parent ${newParent.value} does not exist');
        }
        if (!restoring && !Node.canParent(parent.kind, old.kind)) {
          return _reject(
            index,
            op,
            'a ${parent.kind} cannot contain a ${old.kind}',
          );
        }
        if (_wouldCycle(op.id, newParent)) {
          return _reject(
            index,
            op,
            'parent ${newParent.value} would form a cycle',
          );
        }
      } else if (newParent != null && _wouldCycle(op.id, newParent)) {
        patch = {...patch}..remove(K.parent);
        if (!_patchChanges(old.props, patch)) return;
      }
    }
    if (!isRoot && !lenient && !restoring && patch.containsKey(K.order)) {
      final o = patch[K.order];
      if (o is! String || !FractionalIndex.isValid(o)) {
        return _reject(index, op, 'invalid order "$o"');
      }
    }
    var neu = Node.decode(old.id, old.kind, old.props.merged(patch));
    if (lenient &&
        !isRoot &&
        neu.parent != null &&
        !FractionalIndex.isValid(neu.order)) {
      neu = neu.patched({K.order: doc.orderAtEnd(neu.parent!)});
    }
    if (old is PageNode &&
        old.parent == NodeId.root &&
        neu.parent != NodeId.root) {
      _lastPageGone = old.id;
    }
    _record(op.id, old, neu);
  }

  void _delete(DeleteOp op, int index) {
    final node = doc._nodes[op.id];
    if (node == null) {
      return _reject(index, op, 'node ${op.id.value} does not exist');
    }
    if (op.id == NodeId.root) return _reject(index, op, 'cannot delete root');
    if (!lenient &&
        node is PageNode &&
        node.parent == NodeId.root &&
        doc.pages.length <= 1) {
      return _reject(index, op, 'cannot delete the last page');
    }
    if (node is PageNode && node.parent == NodeId.root) _lastPageGone = op.id;
    final subtree = doc.descendantsOf(op.id, includeSelf: true).toList();
    for (final n in subtree.reversed) {
      _deletedHere.add(n.id);
      _record(n.id, n, null);
    }
  }

  void ensurePage() {
    if (doc.pages.isNotEmpty) return;
    final seed = _lastPageGone;
    final page = PageNode(
      seed == null ? doc._ids.next() : _derivedId(seed, 'page'),
      Props(
        PageNode.createProps(
          order: doc.orderAtEnd(NodeId.root),
          name: 'Page 1',
        ),
      ),
    );
    _record(page.id, null, page);
    final layer = LayerNode(
      seed == null ? doc._ids.next() : _derivedId(seed, 'layer'),
      Props(
        LayerNode.createProps(parent: page.id, order: 'V', name: 'Layer 1'),
      ),
    );
    _record(layer.id, null, layer);
  }

  NodeId _derivedId(NodeId seed, String suffix) {
    final v = seed.value;
    final stem = v.length <= 52 ? v : '${v.substring(0, 40)}${_stableHash(v)}';
    var candidate = NodeId('${stem}_$suffix');
    for (var i = 2; _taken(candidate); i++) {
      candidate = NodeId('${stem}_$suffix$i');
    }
    return candidate;
  }

  bool _taken(NodeId id) =>
      doc._nodes.containsKey(id) || _deletedHere.contains(id);

  static String _stableHash(String s) {
    var h = 7;
    for (final c in s.codeUnits) {
      h = (h * 31 + c) % 2147483647;
    }
    return h.toRadixString(36);
  }

  void _record(NodeId id, Node? before, Node? after) {
    if (!_originals.containsKey(id)) _originals[id] = before;
    _journal.add((before, after));
    if (before == null) {
      doc._insert(after!);
    } else if (after == null) {
      doc._removeNode(before);
    } else {
      doc._replace(before, after);
    }
  }

  void rollback() {
    for (final (before, after) in _journal.reversed) {
      if (after == null) {
        doc._insert(before!);
      } else if (before == null) {
        doc._removeNode(after);
      } else {
        doc._replace(after, before);
      }
    }
    _journal.clear();
  }

  void _reject(int index, Op op, String message) {
    if (!lenient) throw DocumentError(message, opIndex: index, op: op);
  }

  bool _wouldCycle(NodeId child, NodeId newParent) {
    NodeId? cur = newParent;
    while (cur != null) {
      if (cur == child) return true;
      cur = doc._nodes[cur]?.parent;
    }
    return false;
  }

  static bool _patchChanges(Props props, Map<String, Object?> patch) {
    for (final e in patch.entries) {
      final v = e.value;
      if (v == null ? props.has(e.key) : !jsonEquals(props[e.key], v)) {
        return true;
      }
    }
    return false;
  }

  ChangeSet changeSet() {
    if (_originals.isEmpty) return ChangeSet.empty;
    final created = <NodeId, Node>{};
    final updated = <NodeId, NodeChange>{};
    final deleted = <NodeId, Node>{};
    for (final MapEntry(key: id, value: before) in _originals.entries) {
      final after = doc._nodes[id];
      if (before == null) {
        if (after != null) created[id] = after;
      } else if (after == null) {
        deleted[id] = before;
      } else if (!identical(before, after)) {
        final keys = _diffKeys(before.props, after.props);
        if (keys.isNotEmpty) updated[id] = NodeChange(before, after, keys);
      }
    }
    if (created.isEmpty && updated.isEmpty && deleted.isEmpty) {
      return ChangeSet.empty;
    }
    return ChangeSet(
      created: created,
      updated: updated,
      deleted: deleted,
      inverse: _buildInverse(created, updated, deleted),
    );
  }

  static Set<String> _diffKeys(Props a, Props b) {
    final keys = <String>{};
    for (final k in a.keys) {
      if (!jsonEquals(a[k], b[k])) keys.add(k);
    }
    for (final k in b.keys) {
      if (!a.has(k)) keys.add(k);
    }
    return keys;
  }
}
