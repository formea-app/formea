library;

import 'op.dart';

final class DocumentError implements Exception {
  const DocumentError(this.message, {this.opIndex, this.op});

  final String message;

  final int? opIndex;

  final Op? op;

  @override
  String toString() => opIndex == null
      ? 'DocumentError: $message'
      : 'DocumentError: $message (op #$opIndex: $op)';
}
