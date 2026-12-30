library;

import 'dart:collection';

import '../model/keys.dart';
import '../model/node.dart';
import '../model/props.dart';
import '../util/emitter.dart';
import '../util/fractional_index.dart';
import '../util/frozen.dart';
import '../util/ids.dart';
import '../util/json.dart';
import '../values/enums.dart';
import 'change_set.dart';
import 'document_error.dart';
import 'op.dart';
import 'transaction.dart';

part 'document_apply.dart';
part 'document_index.dart';
part 'document_inverse.dart';

final class Document {
  Document._(this._ids);

  factory Document.blank({
    BoardProfile profile = BoardProfile.board,
    IdGenerator? ids,
    String pageName = 'Page 1',
    String layerName = 'Layer 1',
  }) {
    final doc = Document._(ids ?? RandomIdGenerator());
    doc._insert(
      DocNode(NodeId.root, Props(DocNode.createProps(profile: profile))),
    );
    doc._insertBlankPage(pageName, layerName);
    return doc;
  }

  factory Document.fromNodes(Iterable<Node> nodes, {IdGenerator? ids}) {
    final doc = Document._(ids ?? RandomIdGenerator());
    final byId = <NodeId, Node>{};
    for (final n in nodes) {
      if (!NodeId.isValid(n.id.value)) continue;
      if (n is DocNode && n.id != NodeId.root) continue;
      byId.putIfAbsent(n.id, () => n);
    }
    final rawRoot = byId[NodeId.root];
    var root = rawRoot is DocNode ? rawRoot : DocNode(NodeId.root, Props.empty);
    if (root.props.has(K.parent) || root.props.has(K.order)) {
      root = DocNode(
        NodeId.root,
        root.props.merged({K.parent: null, K.order: null}),
      );
    }
    byId[NodeId.root] = root;
    _breakCycles(byId);

    final needOrder = <NodeId, List<NodeId>>{};
    for (final n in byId.values) {
      doc._insert(n);
      final p = n.parent;
      if (n is! DocNode && p != null && !FractionalIndex.isValid(n.order)) {
        (needOrder[p] ??= <NodeId>[]).add(n.id);
      }
    }
    for (final MapEntry(key: parent, value: ids) in needOrder.entries) {
      final last = doc._children[parent]!.maxValidOrder(doc._nodes);
      final keys = FractionalIndex.nBetween(last, null, ids.length);
      for (var i = 0; i < ids.length; i++) {
        final old = doc._nodes[ids[i]]!;
        doc._replace(old, old.patched({K.order: keys[i]}));
      }
    }
    if (doc.pages.isEmpty) doc._insertBlankPage('Page 1', 'Layer 1');
    return doc;
  }

  final IdGenerator _ids;
  final Map<NodeId, Node> _nodes = {};
  final Map<NodeId, _ChildIndex> _children = {};
  final Map<NodeId, Set<NodeId>> _connectorsByTarget = {};
  final Emitter<DocumentChange> _changes = Emitter<DocumentChange>();
  List<PageNode>? _pages;
  int _revision = 0;
  bool _busy = false;

  DocNode get root => _nodes[NodeId.root]! as DocNode;

  int get revision => _revision;

  bool get isApplying => _busy;

  int get nodeCount => _nodes.length;

  Node? node(NodeId id) => _nodes[id];

  T? nodeAs<T extends Node>(NodeId id) {
    final n = _nodes[id];
    return n is T ? n : null;
  }

  bool contains(NodeId id) => _nodes.containsKey(id);

  List<PageNode> get pages => _pages ??= List<PageNode>.unmodifiable(
    childrenOf(NodeId.root).whereType<PageNode>(),
  );

  List<Node> childrenOf(NodeId parent) =>
      _children[parent]?.sorted(_nodes) ?? const <Node>[];

  Iterable<Node> descendantsOf(NodeId id, {bool includeSelf = false}) sync* {
    if (includeSelf) {
      final self = _nodes[id];
      if (self != null) yield self;
    }
    final stack = <Iterator<Node>>[childrenOf(id).iterator];
    while (stack.isNotEmpty) {
      final it = stack.last;
      if (!it.moveNext()) {
        stack.removeLast();
        continue;
      }
      final n = it.current;
      yield n;
      if (_children.containsKey(n.id)) stack.add(childrenOf(n.id).iterator);
    }
  }

  Iterable<Node> ancestorsOf(NodeId id) sync* {
    var cur = _nodes[id]?.parent;
    while (cur != null) {
      final n = _nodes[cur];
      if (n == null) return;
      yield n;
      cur = n.parent;
    }
  }

  PageNode? pageOf(NodeId id) {
    final n = _nodes[id];
    if (n is PageNode) return n;
    for (final a in ancestorsOf(id)) {
      if (a is PageNode) return a;
    }
    return null;
  }

  bool isAttached(NodeId id) {
    var cur = id;
    while (true) {
      final n = _nodes[cur];
      if (n == null) return false;
      if (cur == NodeId.root) return true;
      final p = n.parent;
      if (p == null) return false;
      cur = p;
    }
  }

  bool isLocked(NodeId id) => _effectiveFlag(id, (n) => n.locked);

  bool isHidden(NodeId id) => _effectiveFlag(id, (n) => n.hidden);

  bool _effectiveFlag(NodeId id, bool Function(Node n) flag) {
    final n = _nodes[id];
    if (n == null) return false;
    if (flag(n)) return true;
    for (final a in ancestorsOf(id)) {
      if (flag(a)) return true;
    }
    return false;
  }

  Iterable<ConnectorNode> connectorsAttachedTo(NodeId id) {
    final ids = _connectorsByTarget[id];
    if (ids == null) return const [];
    return [
      for (final c in ids)
        if (_nodes[c] case final ConnectorNode n) n,
    ];
  }

  String orderAtEnd(NodeId parent) =>
      FractionalIndex.between(_children[parent]?.maxValidOrder(_nodes), null);

  String orderAtStart(NodeId parent) {
    for (final k in childrenOf(parent)) {
      if (FractionalIndex.isValid(k.order)) {
        return FractionalIndex.between(null, k.order);
      }
    }
    return FractionalIndex.between(null, null);
  }

  int compareZ(NodeId a, NodeId b) {
    if (a == b) return 0;
    final pa = _pathFromTop(a);
    final pb = _pathFromTop(b);
    var i = 0;
    while (i < pa.length && i < pb.length && pa[i] == pb[i]) {
      i++;
    }
    if (i == pa.length) return -1;
    if (i == pb.length) return 1;
    return _compareSiblings(_nodes[pa[i]]!, _nodes[pb[i]]!);
  }

  List<NodeId> _pathFromTop(NodeId id) {
    final n = _nodes[id];
    if (n == null) throw ArgumentError.value(id, 'id', 'no such node');
    return [for (final x in ancestorsOf(id)) x.id].reversed.toList()..add(id);
  }

  Iterable<Node> get allNodes => _nodes.values;

  ChangeSet apply(Transaction tx) {
    if (_busy) {
      throw StateError(
        'Document.apply called while a transaction is being applied or '
        'notified (re-entrancy is a bug: schedule the transaction instead)',
      );
    }
    _busy = true;
    try {
      final lenient =
          tx.origin == TxOrigin.remote || tx.origin == TxOrigin.load;
      final run = _TxRun(
        this,
        lenient: lenient,
        restoring: tx.origin == TxOrigin.history,
      );
      try {
        for (var i = 0; i < tx.ops.length; i++) {
          run.apply(tx.ops[i], i);
        }
        if (lenient) run.ensurePage();
      } catch (_) {
        run.rollback();
        rethrow;
      }
      final changes = run.changeSet();
      if (changes.isEmpty) return changes;
      _revision++;
      final seen = Transaction(
        List<Op>.unmodifiable(tx.ops),
        label: tx.label,
        origin: tx.origin,
        mergeKey: tx.mergeKey,
        interim: tx.interim,
      );
      _changes.emit(DocumentChange(seen, changes));
      return changes;
    } finally {
      _busy = false;
    }
  }

  Emitter<DocumentChange> get changes => _changes;

  List<Node> toNodeList() {
    final out = descendantsOf(NodeId.root, includeSelf: true).toList();
    if (out.length < _nodes.length) {
      final seen = {for (final n in out) n.id};
      final detached = [
        for (final n in _nodes.values)
          if (!seen.contains(n.id)) n,
      ]..sort((x, y) => x.id.value.compareTo(y.id.value));
      out.addAll(detached);
    }
    return out;
  }

  void _insert(Node n) {
    _nodes[n.id] = n;
    final p = n.parent;
    if (p != null) {
      (_children[p] ??= _ChildIndex()).add(n);
      if (p == NodeId.root) _pages = null;
    }
    if (n is ConnectorNode) {
      for (final t in n.boundNodes) {
        (_connectorsByTarget[t] ??= <NodeId>{}).add(n.id);
      }
    }
  }

  void _removeNode(Node n) {
    _nodes.remove(n.id);
    final p = n.parent;
    if (p != null) _unlinkChild(p, n);
    if (n is ConnectorNode) _unlinkConnector(n.id, n.boundNodes);
  }

  void _replace(Node old, Node neu) {
    _nodes[neu.id] = neu;
    final op = old.parent, np = neu.parent;
    if (op == np && old.order == neu.order) {
      if (np != null) _children[np]?.replace(old, neu);
    } else {
      if (op != null) _unlinkChild(op, old);
      if (np != null) (_children[np] ??= _ChildIndex()).add(neu);
    }
    if (op == NodeId.root || np == NodeId.root) _pages = null;
    if (old is ConnectorNode || neu is ConnectorNode) {
      if (old.kind == neu.kind &&
          identical(old.props[K.from], neu.props[K.from]) &&
          identical(old.props[K.to], neu.props[K.to])) {
        return;
      }
      final before = old is ConnectorNode ? old.boundNodes : const <NodeId>{};
      final after = neu is ConnectorNode ? neu.boundNodes : const <NodeId>{};
      _unlinkConnector(old.id, before.difference(after));
      for (final t in after.difference(before)) {
        (_connectorsByTarget[t] ??= <NodeId>{}).add(neu.id);
      }
    }
  }

  void _unlinkChild(NodeId parent, Node child) {
    final idx = _children[parent];
    if (idx == null) return;
    idx.remove(child);
    if (idx.isEmpty) _children.remove(parent);
    if (parent == NodeId.root) _pages = null;
  }

  void _unlinkConnector(NodeId connector, Iterable<NodeId> targets) {
    for (final t in targets) {
      final set = _connectorsByTarget[t];
      if (set == null) continue;
      set.remove(connector);
      if (set.isEmpty) _connectorsByTarget.remove(t);
    }
  }

  void _insertBlankPage(String pageName, String layerName) {
    final page = _ids.next();
    final layer = _ids.next();
    _insert(
      PageNode(
        page,
        Props(
          PageNode.createProps(order: orderAtEnd(NodeId.root), name: pageName),
        ),
      ),
    );
    _insert(
      LayerNode(
        layer,
        Props(LayerNode.createProps(parent: page, order: 'V', name: layerName)),
      ),
    );
  }

  static void _breakCycles(Map<NodeId, Node> byId) {
    final state = <NodeId, int>{};
    for (final start in byId.keys.toList()) {
      final path = <NodeId>[];
      NodeId? cur = start;
      while (cur != null && byId.containsKey(cur) && state[cur] == null) {
        state[cur] = 1;
        path.add(cur);
        cur = byId[cur]!.parent;
      }
      if (cur != null && state[cur] == 1) {
        final closer = byId[path.last]!;
        byId[closer.id] = closer.patched({K.parent: null});
      }
      for (final id in path) {
        state[id] = 2;
      }
    }
  }
}
