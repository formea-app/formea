library;

enum BoardFormatError { notABoardFile, corrupt, needsNewerApp }

final class BoardFormatException implements Exception {
  const BoardFormatException(this.error, this.message, {this.requiredVersion});

  final BoardFormatError error;

  final String message;

  final int? requiredVersion;

  @override
  String toString() => requiredVersion == null
      ? 'BoardFormatException(${error.name}): $message'
      : 'BoardFormatException(${error.name}, requires reader '
            'v$requiredVersion): $message';
}

final class BoardSizeLimitException implements Exception {
  const BoardSizeLimitException(this.message);

  final String message;

  @override
  String toString() => 'BoardSizeLimitException: $message';
}
