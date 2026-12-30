library;

final class ToolFailure implements Exception {
  const ToolFailure(this.message);

  final String message;

  @override
  String toString() => 'ToolFailure: $message';
}
