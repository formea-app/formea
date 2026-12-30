library;

import 'package:board_core/board_core.dart';

enum SyncConnection { offline, online }

final class SyncSnapshot {
  SyncSnapshot({required Iterable<Node> nodes, required this.seq})
    : nodes = List.unmodifiable(nodes);

  final List<Node> nodes;

  final int seq;
}

final class RemoteBatch {
  RemoteBatch({
    required this.seq,
    required this.clientId,
    required this.txId,
    required Iterable<Op> ops,
  }) : ops = List.unmodifiable(ops);

  factory RemoteBatch.fromJson(Json json) {
    final seq = json['seq'];
    final clientId = json['client'];
    final txId = json['tx'];
    final ops = json['ops'];
    if (seq is! int || clientId is! String || txId is! String || ops is! List) {
      throw FormatException('Not a batch', json);
    }
    return RemoteBatch(
      seq: seq,
      clientId: clientId,
      txId: txId,
      ops: [
        for (final op in ops)
          if (op is Map<String, Object?>)
            Op.fromJson(op)
          else
            throw FormatException('Not an op', op),
      ],
    );
  }

  final int seq;

  final String clientId;

  final String txId;

  final List<Op> ops;

  Json toJson() => {
    'seq': seq,
    'client': clientId,
    'tx': txId,
    'ops': [for (final op in ops) op.toJson()],
  };

  @override
  String toString() => 'RemoteBatch($seq by $clientId, ${ops.length} ops)';
}

final class SyncRejected implements Exception {
  const SyncRejected(this.reason);

  final String reason;

  @override
  String toString() => 'SyncRejected($reason)';
}

final class SyncUnavailable implements Exception {
  const SyncUnavailable([this.cause]);

  final Object? cause;

  @override
  String toString() => 'SyncUnavailable(${cause ?? ''})';
}

final class SyncLogTruncated implements Exception {
  const SyncLogTruncated();

  @override
  String toString() => 'SyncLogTruncated()';
}
