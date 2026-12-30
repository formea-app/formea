library;

import '../model/props.dart';
import '../util/ids.dart';
import '../util/json.dart';
import 'document.dart';
import 'op.dart';

List<Op> opsBetween(Document from, Document to, {Set<String> keep = const {}}) {
  final creates = <Op>[], updates = <Op>[];
  for (final n in to.descendantsOf(NodeId.root, includeSelf: true)) {
    final old = from.node(n.id);
    if (old == null) {
      creates.add(CreateOp(n.id, n.kind, n.props));
      continue;
    }
    if (old.kind != n.kind) {
      throw ArgumentError.value(to, 'to', 'node ${n.id.value} is another kind');
    }
    if (old.props.sameAs(n.props)) continue;
    final patch = _patch(
      old.props,
      n.props,
      n.id == NodeId.root ? keep : const {},
    );
    if (patch.isNotEmpty) updates.add(UpdateOp(n.id, patch));
  }
  return [
    ...creates,
    ...updates,
    for (final n in from.allNodes)
      if (to.node(n.id) == null)
        if (n.parent case final p? when to.node(p) != null) DeleteOp(n.id),
  ];
}

Map<String, Object?> _patch(Props from, Props to, Set<String> keep) {
  final a = from.toJson(), b = to.toJson();
  return {
    for (final e in b.entries)
      if (!keep.contains(e.key) && !jsonEquals(a[e.key], e.value))
        e.key: e.value,
    for (final k in a.keys)
      if (!keep.contains(k) && !b.containsKey(k)) k: null,
  };
}
