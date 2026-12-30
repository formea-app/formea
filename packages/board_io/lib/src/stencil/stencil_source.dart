library;

import 'dart:typed_data';

import '../container/errors.dart';
import '../container/zip_reader.dart';

final class StencilSourceFile {
  const StencilSourceFile(this.path, this.bytes);

  final String path;

  final Uint8List bytes;
}

final class StencilSourceLimits {
  const StencilSourceLimits({
    this.maxEntries = 100000,
    this.maxFileBytes = 4 << 20,
    this.maxSvgBytes = 256 << 20,
    this.maxNesting = 1,
  });

  final int maxEntries;

  final int maxFileBytes;

  final int maxSvgBytes;

  final int maxNesting;
}

final class StencilSourceException implements Exception {
  const StencilSourceException(this.message);

  final String message;

  @override
  String toString() => 'StencilSourceException: $message';
}

bool isStencilSourcePath(String path) {
  final p = path.toLowerCase();
  if (!p.endsWith('.svg')) return false;
  if (p.startsWith('__macosx/') || p.contains('/__macosx/')) return false;
  final name = path.substring(path.lastIndexOf('/') + 1);
  return !name.startsWith('.');
}

List<StencilSourceFile> readStencilZip(
  Uint8List bytes, {
  StencilSourceLimits limits = const StencilSourceLimits(),
}) {
  final out = <StencilSourceFile>[];
  var total = 0;
  void read(Uint8List zip, String prefix, int depth) {
    final ZipDirectory dir;
    try {
      dir = ZipDirectory.parse(
        zip,
        maxEntries: limits.maxEntries,
        maxTotalSize: 0x10000000000,
      );
    } on BoardFormatException catch (e) {
      throw StencilSourceException('not a readable zip: ${e.message}');
    }
    final names = dir.entries.keys.toList()..sort();
    for (final name in names) {
      final entry = dir.entries[name]!;
      final lower = name.toLowerCase();
      final nested = lower.endsWith('.zip') && !lower.contains('__macosx/');
      if (!nested && !isStencilSourcePath(name)) continue;
      if (nested && depth >= limits.maxNesting) continue;
      if (!nested && entry.size > limits.maxFileBytes) continue;
      total += entry.size;
      if (total > limits.maxSvgBytes) {
        throw const StencilSourceException('too much SVG data in the download');
      }
      final Uint8List data;
      try {
        data = dir.read(entry);
      } on BoardFormatException catch (e) {
        throw StencilSourceException('damaged entry "$name": ${e.message}');
      }
      if (nested) {
        total -= entry.size;
        read(data, '$prefix${name.substring(0, name.length - 4)}/', depth + 1);
      } else {
        out.add(StencilSourceFile('$prefix$name', data));
      }
    }
  }

  read(bytes, '', 0);
  return out;
}
