library;

import 'dart:typed_data';

import 'package:path/path.dart' as p;

abstract interface class StorageFs {
  Future<Uint8List?> read(String path);

  Future<void> writeAtomic(String path, Uint8List bytes);

  Future<void> move(String from, String to);

  Future<void> delete(String path);

  Future<bool> exists(String path);

  Future<List<String>> list(String directory);
}

abstract interface class StreamingStorageFs implements StorageFs {
  Future<void> writeStream(String path, Stream<Uint8List> pieces);
}

final class MemoryStorageFs implements StorageFs {
  MemoryStorageFs();

  final Map<String, Uint8List> _files = {};

  Object? failure;

  Iterable<String> get paths => _files.keys;

  @override
  Future<Uint8List?> read(String path) async {
    final b = _files[path];
    return b == null ? null : Uint8List.fromList(b);
  }

  @override
  Future<void> writeAtomic(String path, Uint8List bytes) async {
    final f = failure;
    if (f != null) throw f;
    _files[path] = Uint8List.fromList(bytes);
  }

  @override
  Future<void> move(String from, String to) async {
    final f = failure;
    if (f != null) throw f;
    final b = _files.remove(from);
    if (b == null) throw StateError('no file at $from');
    _files[to] = b;
  }

  @override
  Future<void> delete(String path) async {
    _files.remove(path);
  }

  @override
  Future<bool> exists(String path) async => _files.containsKey(path);

  @override
  Future<List<String>> list(String directory) async {
    final dir = p.normalize(directory);
    return [
      for (final path in _files.keys)
        if (p.normalize(p.dirname(path)) == dir) p.basename(path),
    ]..sort();
  }
}
