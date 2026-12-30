part of 'controller.dart';

final class GestureTx {
  GestureTx._(this._c, this.label)
    : mergeKey = 'gesture:${++_c._gestureSeq}:$label';

  final EditorController _c;

  final String label;

  final String mergeKey;

  final MessageKeeper _messages = MessageKeeper();

  List<Op>? _lastOps;
  List<Op>? _lastInverse;
  bool _lastInterim = false;
  bool _recorded = false;
  bool _open = true;

  bool get isOpen => _open;

  bool get hasChanges => _recorded;

  ChangeSet frame(List<Op> ops) {
    if (!_open) throw StateError('GestureTx.frame after the gesture ended');
    final live = _withMessages(ops);
    if (live.isEmpty) return ChangeSet.empty;
    final interim = !live.any((op) => op is CreateOp || op is DeleteOp);
    final cs = _c._applyExact(
      live,
      label: label,
      mergeKey: mergeKey,
      interim: interim,
    );
    if (!cs.isEmpty) {
      _recorded = true;
      _lastOps = live;
      _lastInverse = cs.inverse;
      _lastInterim = interim;
    }
    return cs;
  }

  List<Op> _withMessages(List<Op> ops) {
    final live = _c._liveOps(ops);
    return [...live, ..._messages.follow(_c.document, _c.scene, live)];
  }

  void commit([List<Op>? ops]) {
    if (!_open) return;
    _open = false;
    final finalOps = ops == null
        ? _c._liveOps(_lastOps ?? const [])
        : _withMessages(ops);
    if (finalOps.isEmpty && !_recorded) return;
    final cs = finalOps.isEmpty
        ? ChangeSet.empty
        : _c._applyExact(finalOps, label: label, mergeKey: mergeKey);
    if (!cs.isEmpty || !_recorded || !_lastInterim) return;
    final inverse = _lastInverse;
    final last = _lastOps;
    if (inverse == null || last == null) return;
    _c
      .._applyExact(inverse, label: label, mergeKey: mergeKey, interim: true)
      .._applyExact(_c._liveOps(last), label: label, mergeKey: mergeKey);
  }

  void settle(Iterable<NodeId> moved) {
    if (!_open || !_recorded) return;
    final ops = settleOps(_c.document, _c.scene, moved);
    if (ops.isNotEmpty) frame([...?_lastOps, ...ops]);
  }

  void cancel() {
    if (!_open) return;
    _open = false;
    if (_recorded) _c._discardTopStep();
  }
}
