part of 'document.dart';

int _compareSiblings(Node a, Node b) {
  final c = a.order.compareTo(b.order);
  return c != 0 ? c : a.id.value.compareTo(b.id.value);
}

final class _ChildIndex {
  final Set<NodeId> _ids = <NodeId>{};
  List<Node>? _sorted;
  List<Node>? _view;
  bool _shared = false;

  String? _maxOrder;
  bool _maxKnown = true;

  bool get isEmpty => _ids.isEmpty;

  void add(Node n) {
    _ids.add(n.id);
    _invalidate();
    if (_maxKnown && FractionalIndex.isValid(n.order)) {
      final m = _maxOrder;
      if (m == null || n.order.compareTo(m) > 0) _maxOrder = n.order;
    }
  }

  void remove(Node n) {
    _ids.remove(n.id);
    _invalidate();
    if (_maxKnown && n.order == _maxOrder) _maxKnown = false;
  }

  String? maxValidOrder(Map<NodeId, Node> nodes) {
    if (!_maxKnown) {
      String? m;
      for (final id in _ids) {
        final o = nodes[id]!.order;
        if (FractionalIndex.isValid(o) && (m == null || o.compareTo(m) > 0)) {
          m = o;
        }
      }
      _maxOrder = m;
      _maxKnown = true;
    }
    return _maxOrder;
  }

  void _invalidate() {
    _sorted = null;
    _view = null;
    _shared = false;
  }

  List<Node> sorted(Map<NodeId, Node> nodes) {
    var s = _sorted;
    if (s == null) {
      s = [for (final id in _ids) nodes[id]!]..sort(_compareSiblings);
      _sorted = s;
      _view = null;
    }
    _shared = true;
    return _view ??= UnmodifiableListView<Node>(s);
  }

  void replace(Node old, Node neu) {
    var s = _sorted;
    if (s == null) return;
    var lo = 0, hi = s.length - 1, found = -1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      final c = _compareSiblings(s[mid], old);
      if (c == 0) {
        found = mid;
        break;
      }
      if (c < 0) {
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    if (found < 0 || s[found].id != old.id) {
      _invalidate();
      return;
    }
    if (_shared) {
      s = List<Node>.of(s);
      _sorted = s;
      _view = null;
      _shared = false;
    }
    s[found] = neu;
  }
}
