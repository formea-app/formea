library;

enum DrawioImportError { notDrawio, malformed, tooLarge }

final class DrawioImportException implements Exception {
  const DrawioImportException(this.error, this.message);

  final DrawioImportError error;

  final String message;

  @override
  String toString() => 'DrawioImportException(${error.name}): $message';
}
