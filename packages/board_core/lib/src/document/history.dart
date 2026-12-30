library;

import '../model/keys.dart';
import '../util/emitter.dart';
import '../util/ids.dart';
import 'change_set.dart';
import 'document.dart';
import 'document_error.dart';
import 'op.dart';
import 'transaction.dart';

final class HistoryDrop {
  HistoryDrop._(
    this.label,
    List<Op> ops,
    List<String> reasons, {
    required this.isUndo,
  }) : ops = List<Op>.unmodifiable(ops),
       reasons = List<String>.unmodifiable(reasons);

  final String label;

  final bool isUndo;

  final List<Op> ops;

  final List<String> reasons;

  @override
  String toString() =>
      'HistoryDrop(${isUndo ? 'undo' : 'redo'} "$label", ${ops.length} ops)';
}

final class History {
  History(this._document, {int limit = 300}) : _limit = limit < 1 ? 1 : limit {
    _unlisten = _document.changes.listen(_onChange);
  }

  final Document _document;
  final int _limit;
  late final void Function() _unlisten;
  final Emitter<void> _changed = Emitter<void>();
  final Emitter<HistoryDrop> _dropped = Emitter<HistoryDrop>();

  final List<_Step> _undo = [];
  final List<_Step> _redo = [];

  bool _topOpen = false;

  int _groupDepth = 0;

  _Step? _groupStep;
  String _groupLabel = '';

  bool _applying = false;
  ChangeSet? _captured;

  List<_Step>? _clearedRedo;
  _Step? _clearedBy;

  bool get canUndo => _undo.isNotEmpty;

  bool get canRedo => _redo.isNotEmpty;

  String? get undoLabel => _undo.isEmpty ? null : _undo.last.label;

  String? get redoLabel => _redo.isEmpty ? null : _redo.last.label;

  Emitter<void> get changed => _changed;

  Emitter<HistoryDrop> get dropped => _dropped;

  bool undo() => _move(_undo, _redo, isUndo: true);

  bool redo() => _move(_redo, _undo, isUndo: false);

  bool rollback() => _move(_undo, _redo, isUndo: true, forget: true);

  void clear() {
    _undo.clear();
    _redo.clear();
    _retireClearedRedo();
    _topOpen = false;
    _changed.emit(null);
  }

  void group(String label, void Function() body) {
    if (_groupDepth == 0) {
      _groupStep = null;
      _groupLabel = label;
    }
    _groupDepth++;
    try {
      body();
    } finally {
      _groupDepth--;
      if (_groupDepth == 0) {
        _groupStep = null;
        _topOpen = false;
      }
    }
  }

  void dispose() {
    _unlisten();
    _changed.dispose();
    _dropped.dispose();
    _undo.clear();
    _redo.clear();
    _retireClearedRedo();
  }

  bool _move(
    List<_Step> from,
    List<_Step> to, {
    required bool isUndo,
    bool forget = false,
  }) {
    final what = forget ? 'rollback' : (isUndo ? 'undo' : 'redo');
    if (_groupDepth > 0) {
      throw StateError('History.$what called inside History.group');
    }
    if (_document.isApplying) {
      throw StateError(
        'History.$what called while the document is applying or notifying '
        'a transaction (schedule it instead)',
      );
    }
    _topOpen = false;
    if (from.isEmpty) return false;
    final step = from.removeLast();

    final dropped = <Op>[];
    final reasons = <String>[];
    final ops = _guardDeletes(step, dropped, reasons);
    ChangeSet? applied;
    Object? error;
    StackTrace? trace;
    _applying = true;
    _captured = null;
    try {
      applied = _applyBestEffort(step.label, ops, dropped, reasons);
    } catch (e, st) {
      error = e;
      trace = st;
      applied = _captured;
    } finally {
      _applying = false;
      _captured = null;
    }
    if (applied == null) {
      from.add(step);
      Error.throwWithStackTrace(error!, trace!);
    }

    if (forget) {
      final cleared = _clearedRedo;
      if (cleared != null && identical(step, _clearedBy)) to.addAll(cleared);
      _retireClearedRedo();
    } else if (applied.inverse.isNotEmpty) {
      final next = _Step(
        step.label,
        applied.inverse,
        created: applied.created.keys.toSet(),
      );
      if (isUndo) {
        to.add(next);
      } else {
        _push(next);
      }
    }
    try {
      if (dropped.isNotEmpty) {
        _dropped.emit(
          HistoryDrop._(step.label, dropped, reasons, isUndo: isUndo),
        );
      }
    } finally {
      _changed.emit(null);
    }
    if (error != null) Error.throwWithStackTrace(error, trace!);
    return true;
  }

  void _onChange(DocumentChange change) {
    final tx = change.transaction;
    if (_applying && tx.origin == TxOrigin.history) {
      _captured = change.changes;
      return;
    }
    if (tx.origin != TxOrigin.local || change.changes.isEmpty) return;
    final inverse = change.changes.inverse;
    final created = change.changes.created.keys;
    final cleared = _redo.isEmpty ? null : List<_Step>.of(_redo);
    _redo.clear();
    if (_groupDepth > 0) {
      final step = _groupStep;
      if (step == null) {
        _push(_Step(_groupLabel, inverse, created: created.toSet()));
        _groupStep = _undo.last;
        _rememberClearedRedo(cleared);
      } else {
        step.ops = _compose(inverse, step.ops);
        step.created.addAll(created);
      }
      _topOpen = false;
    } else {
      final top = _undo.isEmpty ? null : _undo.last;
      final key = tx.mergeKey;
      if (top != null && _topOpen && key != null && key == top.mergeKey) {
        top.ops = _compose(inverse, top.ops);
        top.created.addAll(created);
      } else {
        _push(
          _Step(tx.label, inverse, mergeKey: key, created: created.toSet()),
        );
        _topOpen = key != null;
        _rememberClearedRedo(cleared);
      }
    }
    _changed.emit(null);
  }

  void _rememberClearedRedo(List<_Step>? cleared) {
    _clearedRedo = cleared;
    _clearedBy = cleared == null ? null : _undo.last;
  }

  void _retireClearedRedo() {
    _clearedRedo = null;
    _clearedBy = null;
  }

  void _push(_Step step) {
    _undo.add(step);
    if (_undo.length > _limit) _undo.removeRange(0, _undo.length - _limit);
  }

  List<Op> _guardDeletes(_Step step, List<Op> dropped, List<String> reasons) {
    if (!step.ops.any((op) => op is DeleteOp)) return step.ops;
    final movedAway = <NodeId, String?>{};
    for (final op in step.ops) {
      if (op is UpdateOp && op.patch.containsKey(K.parent)) {
        final p = op.patch[K.parent];
        movedAway[op.id] = p is String ? p : null;
      }
    }
    bool foreignBelow(NodeId top) {
      final stack = [top];
      while (stack.isNotEmpty) {
        final cur = stack.removeLast();
        for (final child in _document.childrenOf(cur)) {
          if (movedAway.containsKey(child.id) &&
              movedAway[child.id] != cur.value) {
            continue;
          }
          if (!step.created.contains(child.id)) return true;
          stack.add(child.id);
        }
      }
      return false;
    }

    final kept = <Op>[];
    for (final op in step.ops) {
      if (op is DeleteOp && _document.contains(op.id) && foreignBelow(op.id)) {
        dropped.add(op);
        reasons.add(
          'node ${op.id.value} was kept: it contains content this step did '
          'not create',
        );
      } else {
        kept.add(op);
      }
    }
    return kept;
  }

  ChangeSet _applyBestEffort(
    String label,
    List<Op> ops,
    List<Op> dropped,
    List<String> reasons,
  ) {
    var remaining = ops;
    while (remaining.isNotEmpty) {
      try {
        return _document.apply(
          Transaction(remaining, label: label, origin: TxOrigin.history),
        );
      } on DocumentError catch (e) {
        final i = e.opIndex;
        if (i == null || i < 0 || i >= remaining.length) {
          dropped.addAll(remaining);
          reasons.addAll([for (final _ in remaining) e.message]);
          return ChangeSet.empty;
        }
        dropped.add(remaining[i]);
        reasons.add(e.message);
        remaining = [...remaining.sublist(0, i), ...remaining.sublist(i + 1)];
      }
    }
    return ChangeSet.empty;
  }

  static List<Op> _compose(List<Op> later, List<Op> earlier) {
    final all = [...later, ...earlier];
    final lastDelete = <NodeId, int>{};
    for (var i = 0; i < all.length; i++) {
      if (all[i] is DeleteOp) lastDelete[all[i].id] = i;
    }
    final out = List<Op?>.of(all);
    final foldInto = <NodeId, int>{};
    for (var i = all.length - 1; i >= 0; i--) {
      final op = all[i];
      if (op is UpdateOp) {
        if ((lastDelete[op.id] ?? -1) > i) {
          out[i] = null;
          continue;
        }
        if (!op.patch.containsKey(K.parent) && !op.patch.containsKey(K.order)) {
          final j = foldInto[op.id];
          if (j == null) {
            foldInto[op.id] = i;
          } else {
            out[j] = _fold(op, out[j]! as UpdateOp);
            out[i] = null;
          }
          continue;
        }
      }
      foldInto.remove(op.id);
    }
    return [for (final op in out) ?op];
  }

  static UpdateOp _fold(UpdateOp first, UpdateOp second) {
    if (first.patch.keys.every(second.patch.containsKey)) return second;
    return UpdateOp(second.id, {...first.patch, ...second.patch});
  }
}

final class _Step {
  _Step(this.label, this.ops, {this.mergeKey, Set<NodeId>? created})
    : created = created ?? <NodeId>{};

  final String label;
  List<Op> ops;
  final String? mergeKey;
  final Set<NodeId> created;
}
