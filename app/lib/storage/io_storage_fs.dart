library;

import 'dart:io';
import 'dart:typed_data';

import 'storage_fs.dart';

final class IoStorageFs implements StreamingStorageFs {
  IoStorageFs({this.beforeCommit});

  final void Function(String path)? beforeCommit;

  static int _serial = 0;

  @override
  Future<Uint8List?> read(String path) async {
    final f = File(path);
    if (!await f.exists()) return null;
    return f.readAsBytes();
  }

  @override
  Future<void> writeAtomic(String path, Uint8List bytes) =>
      writeStream(path, Stream.value(bytes));

  @override
  Future<void> writeStream(String path, Stream<Uint8List> pieces) async {
    final target = File(path);
    try {
      await target.parent.create(recursive: true);
    } on FileSystemException {}
    final temp = File('$path.${pid}_${_serial++}.tmp');
    Future<void> fill(RandomAccessFile raf) async {
      try {
        await for (final bytes in pieces) {
          await raf.writeFrom(bytes);
        }
        await raf.flush();
      } finally {
        await raf.close();
      }
    }

    final RandomAccessFile raf;
    try {
      raf = await temp.open(mode: FileMode.writeOnly);
    } on FileSystemException {
      await fill(await target.open(mode: FileMode.writeOnly));
      return;
    }
    try {
      await fill(raf);
      beforeCommit?.call(path);
      await temp.rename(path);
    } catch (_) {
      try {
        if (await temp.exists()) await temp.delete();
      } on FileSystemException {}
      rethrow;
    }
  }

  @override
  Future<void> move(String from, String to) async {
    await File(to).parent.create(recursive: true);
    await File(from).rename(to);
  }

  @override
  Future<void> delete(String path) async {
    final f = File(path);
    if (await f.exists()) await f.delete();
  }

  @override
  Future<bool> exists(String path) => File(path).exists();

  @override
  Future<List<String>> list(String directory) async {
    final dir = Directory(directory);
    if (!await dir.exists()) return const [];
    final names = <String>[];
    await for (final e in dir.list(followLinks: false)) {
      if (e is File) names.add(e.uri.pathSegments.last);
    }
    names.sort();
    return names;
  }
}

StorageFs? platformStorageFs() => IoStorageFs();
