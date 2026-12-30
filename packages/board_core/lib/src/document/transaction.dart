library;

import 'op.dart';

enum TxOrigin { local, remote, history, load }

final class Transaction {
  const Transaction(
    this.ops, {
    this.label = '',
    this.origin = TxOrigin.local,
    this.mergeKey,
    this.interim = false,
  });

  final List<Op> ops;

  final String label;

  final TxOrigin origin;

  final String? mergeKey;

  final bool interim;

  @override
  String toString() =>
      'Transaction(${ops.length} ops, label: $label, origin: ${origin.name}'
      '${mergeKey == null ? '' : ', mergeKey: $mergeKey'}'
      '${interim ? ', interim' : ''})';
}
