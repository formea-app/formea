library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart' show getCrc32;

import 'deflate.dart';
import 'errors.dart';

const int _localSig = 0x04034b50;
const int _centralSig = 0x02014b50;
const int _endSig = 0x06054b50;
const int _endSize = 22;
const int _maxComment = 0xFFFF;

final class ZipEntryInfo {
  const ZipEntryInfo._({
    required this.name,
    required this.method,
    required this.crc32,
    required this.compressedSize,
    required this.size,
    required this.localHeaderOffset,
  });

  final String name;

  final int method;

  final int crc32;

  final int compressedSize;

  final int size;

  final int localHeaderOffset;
}

final class ZipDirectory {
  ZipDirectory._(this._bytes, this.entries);

  static ZipDirectory parse(
    Uint8List bytes, {
    required int maxEntries,
    required int maxTotalSize,
  }) {
    if (!_startsLikeZip(bytes)) {
      throw const BoardFormatException(
        BoardFormatError.notABoardFile,
        'not a ZIP archive',
      );
    }
    final data = ByteData.sublistView(bytes);
    final end = _findEnd(bytes, data);
    if (end < 0) {
      throw const BoardFormatException(
        BoardFormatError.corrupt,
        'ZIP end record not found (truncated archive?)',
      );
    }
    final disk = data.getUint16(end + 4, Endian.little);
    final dirDisk = data.getUint16(end + 6, Endian.little);
    final countOnDisk = data.getUint16(end + 8, Endian.little);
    final count = data.getUint16(end + 10, Endian.little);
    final dirSize = data.getUint32(end + 12, Endian.little);
    final dirOffset = data.getUint32(end + 16, Endian.little);
    if (disk != 0 || dirDisk != 0 || countOnDisk != count) {
      throw _corrupt('multi-volume ZIP archives are not supported');
    }
    if (count == 0xFFFF || dirSize == 0xFFFFFFFF || dirOffset == 0xFFFFFFFF) {
      throw _corrupt('ZIP64 archives are not supported');
    }
    if (count > maxEntries) {
      throw _corrupt('too many entries: $count (limit $maxEntries)');
    }
    if (dirOffset + dirSize > end) {
      throw _corrupt('central directory out of bounds');
    }
    final entries = <String, ZipEntryInfo>{};
    var total = 0;
    var p = dirOffset;
    for (var i = 0; i < count; i++) {
      if (p + 46 > dirOffset + dirSize ||
          data.getUint32(p, Endian.little) != _centralSig) {
        throw _corrupt('bad central directory entry #$i');
      }
      final flags = data.getUint16(p + 8, Endian.little);
      final method = data.getUint16(p + 10, Endian.little);
      final crc = data.getUint32(p + 16, Endian.little);
      final compressed = data.getUint32(p + 20, Endian.little);
      final size = data.getUint32(p + 24, Endian.little);
      final nameLength = data.getUint16(p + 28, Endian.little);
      final extraLength = data.getUint16(p + 30, Endian.little);
      final commentLength = data.getUint16(p + 32, Endian.little);
      final offset = data.getUint32(p + 42, Endian.little);
      final next = p + 46 + nameLength + extraLength + commentLength;
      if (next > dirOffset + dirSize) {
        throw _corrupt('central directory entry #$i out of bounds');
      }
      if (flags & 0x0001 != 0) throw _corrupt('encrypted entries');
      final name = utf8.decode(
        Uint8List.sublistView(bytes, p + 46, p + 46 + nameLength),
        allowMalformed: true,
      );
      if (!isSafeEntryName(name)) {
        throw _corrupt('unsafe entry name: "$name"');
      }
      if (entries.containsKey(name)) throw _corrupt('duplicate entry "$name"');
      total += size;
      if (total > maxTotalSize) {
        throw _corrupt(
          'declared uncompressed size exceeds $maxTotalSize bytes',
        );
      }
      if (offset >= dirOffset || compressed > bytes.length) {
        throw _corrupt('entry "$name" out of bounds');
      }
      entries[name] = ZipEntryInfo._(
        name: name,
        method: method,
        crc32: crc,
        compressedSize: compressed,
        size: size,
        localHeaderOffset: offset,
      );
      p = next;
    }
    return ZipDirectory._(bytes, Map.unmodifiable(entries));
  }

  final Uint8List _bytes;

  final Map<String, ZipEntryInfo> entries;

  Uint8List read(ZipEntryInfo entry) {
    final data = ByteData.sublistView(_bytes);
    final at = entry.localHeaderOffset;
    if (at + 30 > _bytes.length ||
        data.getUint32(at, Endian.little) != _localSig) {
      throw _corrupt('bad local header for "${entry.name}"');
    }
    final start =
        at +
        30 +
        data.getUint16(at + 26, Endian.little) +
        data.getUint16(at + 28, Endian.little);
    final stop = start + entry.compressedSize;
    if (stop > _bytes.length) {
      throw _corrupt('entry "${entry.name}" is truncated');
    }
    final payload = Uint8List.sublistView(_bytes, start, stop);
    final Uint8List content;
    switch (entry.method) {
      case 0:
        if (entry.compressedSize != entry.size) {
          throw _corrupt('stored entry "${entry.name}" has inconsistent sizes');
        }
        content = Uint8List.fromList(payload);
      case 8:
        try {
          content = inflateRaw(
            payload,
            maxOutput: entry.size,
            expectedSize: entry.size,
          );
        } on InflateException catch (e) {
          throw _corrupt('entry "${entry.name}": ${e.message}');
        }
      default:
        throw _corrupt(
          'entry "${entry.name}" uses unsupported compression ${entry.method}',
        );
    }
    if (content.length != entry.size) {
      throw _corrupt('entry "${entry.name}" has the wrong size');
    }
    if (getCrc32(content) != entry.crc32) {
      throw _corrupt('entry "${entry.name}" fails its checksum');
    }
    return content;
  }
}

bool isSafeEntryName(String name) {
  if (name.isEmpty || name.length > 1024) return false;
  if (name.startsWith('/')) return false;
  for (var i = 0; i < name.length; i++) {
    final c = name.codeUnitAt(i);
    if (c < 0x20 || c == 0x7F || c == 0x5C || c == 0x3A) {
      return false;
    }
  }
  final segments = name.endsWith('/')
      ? name.substring(0, name.length - 1).split('/')
      : name.split('/');
  for (final s in segments) {
    if (s.isEmpty || s == '.' || s == '..') return false;
  }
  return true;
}

bool _startsLikeZip(Uint8List b) =>
    b.length >= _endSize &&
    b[0] == 0x50 &&
    b[1] == 0x4B &&
    ((b[2] == 3 && b[3] == 4) || (b[2] == 5 && b[3] == 6));

int _findEnd(Uint8List bytes, ByteData data) {
  final last = bytes.length - _endSize;
  final first = last - _maxComment < 0 ? 0 : last - _maxComment;
  for (var p = last; p >= first; p--) {
    if (bytes[p] == 0x50 &&
        data.getUint32(p, Endian.little) == _endSig &&
        p + _endSize + data.getUint16(p + 20, Endian.little) == bytes.length) {
      return p;
    }
  }
  return -1;
}

BoardFormatException _corrupt(String message) =>
    BoardFormatException(BoardFormatError.corrupt, message);
