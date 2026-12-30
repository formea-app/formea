library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart' show isDrawioKey, withoutReplaced;
import 'package:board_sync/board_sync.dart';

import 'board_ops.dart';

final class ReplacedRecords implements OutgoingFilter {
  ReplacedRecords(Document document) {
    if (!_hasRecords(document)) return;
    for (final n in withoutReplaced(document.allNodes)) {
      final whole = document.node(n.id)!;
      if (!identical(whole, n)) _cut[n.id] = (whole: whole, sent: null);
    }
  }

  final Map<NodeId, ({Node whole, Json? sent})> _cut = {};

  @override
  List<Set<NodeId>> besides(Document document, List<Op> ops) {
    if (!ops.any(_replaces) || _cut.isEmpty && !_hasRecords(document)) {
      return const [];
    }
    final out = <UpdateOp>[];
    final gone = {..._cut.keys};
    for (final n in withoutReplaced(document.allNodes)) {
      final whole = document.node(n.id)!;
      final before = _cut[n.id];
      if (identical(whole, n)) {
        if (before != null && _saysTheSame(before.whole, whole)) {
          out.add(_record(n));
        }
        continue;
      }
      gone.remove(n.id);
      final op = _record(n);
      if (!jsonEquals(before?.sent, op.patch)) out.add(op);
      _cut[n.id] = (whole: whole, sent: op.patch);
    }
    gone.forEach(_cut.remove);
    return _runs(ops, out);
  }

  @override
  List<Op> outgoing(Document document, List<Op> ops, Set<NodeId> also) {
    if (also.isEmpty && !ops.any(_carriesRecord)) return ops;
    final clean = {for (final n in withoutReplaced(document.allNodes)) n.id: n};
    final out = [
      for (final op in ops)
        if (_carriesRecord(op)) _cleaned(op, clean[op.id]) else op,
    ];
    final made = {
      for (final op in ops)
        if (op is CreateOp) op.id,
    };
    return [
      ...out,
      for (final id in also)
        if (clean[id] case final n? when !made.contains(id)) _record(n),
    ];
  }

  @override
  List<Set<NodeId>> confirmed(Document document, List<Op> ops) {
    final said = {
      for (final op in ops)
        if (op is UpdateOp && _carriesRecord(op)) op.id: op.patch,
    };
    if (said.isEmpty) return const [];
    final out = <UpdateOp>[];
    for (final n in withoutReplaced(document.allNodes)) {
      final was = said[n.id];
      if (was == null) continue;
      final op = _record(n);
      if (op.patch.entries.every((e) => jsonEquals(e.value, was[e.key]))) {
        continue;
      }
      out.add(op);
      final whole = document.node(n.id)!;
      if (!identical(whole, n)) _cut[n.id] = (whole: whole, sent: op.patch);
    }
    return _runs(const [], out);
  }

  static Op _cleaned(Op op, Node? now) {
    switch (op) {
      case CreateOp(:final id, :final kind, :final props):
        final n = now ?? withoutReplaced([Node.decode(id, kind, props)]).single;
        return CreateOp(id, kind, props.merged(_record(n).patch));
      case UpdateOp(:final id, :final patch):
        return UpdateOp(id, {
          ...patch,
          K.data: now == null
              ? {
                  for (final e in (patch[K.data]! as Json).entries)
                    if (!isDrawioKey(e.key)) e.key: e.value,
                }
              : now.props[K.data],
        });
      case DeleteOp():
        return op;
    }
  }

  static UpdateOp _record(Node n) => UpdateOp(n.id, {
    K.data: n.props[K.data],
    if (n is ImageNode) K.alt: n.props[K.alt],
  });

  static bool _saysTheSame(Node a, Node b) =>
      jsonEquals(_record(a).patch, _record(b).patch);

  static List<Set<NodeId>> _runs(List<Op> ops, List<UpdateOp> updates) {
    if (updates.isEmpty) return const [];
    final runs = [<NodeId>{}];
    var size = jsonbBytes([for (final op in ops) op.toJson()]);
    for (final op in updates) {
      final own = jsonbBytes(op.toJson()) + 2;
      if (size + own > maxBatchBytes) {
        runs.add({});
        size = 2;
      }
      size = math.min(size + own, maxBatchBytes);
      runs.last.add(op.id);
    }
    return runs;
  }

  static bool _hasRecords(Document document) =>
      document.allNodes.any((n) => n.data.keys.any(isDrawioKey));

  static bool _carriesRecord(Op op) => switch (op) {
    CreateOp(:final props) => _isRecord(props[K.data]),
    UpdateOp(:final patch) => _isRecord(patch[K.data]),
    DeleteOp() => false,
  };

  static bool _isRecord(Object? data) =>
      data is Map && data.keys.any((key) => key is String && isDrawioKey(key));

  static bool _replaces(Op op) =>
      op is! UpdateOp || op.patch.keys.any((key) => !_mute.contains(key));

  static const Set<String> _mute = {
    K.x,
    K.y,
    K.w,
    K.h,
    K.rot,
    K.flipH,
    K.flipV,
    K.order,
    K.opacity,
    K.locked,
    K.hidden,
    K.fill,
    K.stroke,
    K.strokeW,
    K.dash,
    K.shadow,
    K.points,
    K.from,
    K.to,
    K.route,
    K.startMarker,
    K.endMarker,
    K.corner,
    K.font,
    K.fontSize,
    K.tColor,
    K.bold,
    K.italic,
    K.underline,
    K.strike,
    K.tAlign,
    K.tVAlign,
    K.tPad,
    K.tFit,
    K.tFitMax,
  };
}
