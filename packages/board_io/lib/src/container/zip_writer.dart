library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart' show getCrc32;

import 'deflate.dart';

final class ZipWriteEntry {
  const ZipWriteEntry(this.name, this.data, {this.compress = true});

  final String name;

  final Uint8List data;

  final bool compress;
}

const int _localSig = 0x04034b50;
const int _centralSig = 0x02014b50;
const int _endSig = 0x06054b50;
const int _version = 20;
const int _flagUtf8 = 0x0800;
const int _dosDate = (0 << 9) | (1 << 5) | 1;
const int _dosTime = 0;
const int _max32 = 0xFFFFFFFF;

Uint8List writeZip(List<ZipWriteEntry> entries) {
  if (entries.length > 0xFFFF) {
    throw ArgumentError('too many ZIP entries: ${entries.length}');
  }
  final out = BytesBuilder(copy: false);
  final zip = _ZipParts();
  for (final e in entries) {
    zip.entry(e).forEach(out.add);
  }
  zip.end().forEach(out.add);
  return out.takeBytes();
}

Stream<Uint8List> writeZipStream(Stream<ZipWriteEntry> entries) async* {
  final zip = _ZipParts();
  await for (final e in entries) {
    yield* Stream.fromIterable(zip.entry(e));
  }
  yield* Stream.fromIterable(zip.end());
}

final class _ZipParts {
  final BytesBuilder _central = BytesBuilder(copy: false);
  int _offset = 0;
  int _count = 0;

  List<Uint8List> entry(ZipWriteEntry e) {
    if (_count == 0xFFFF) throw ArgumentError('too many ZIP entries');
    final name = utf8.encode(e.name);
    final crc = getCrc32(e.data);
    final payload = e.compress ? deflateRaw(e.data) : e.data;
    final method = e.compress ? 8 : 0;
    if (e.data.length > _max32 || payload.length > _max32) {
      throw ArgumentError('ZIP entry too large: ${e.name}');
    }
    final local = ByteData(30)
      ..setUint32(0, _localSig, Endian.little)
      ..setUint16(4, _version, Endian.little)
      ..setUint16(6, _flagUtf8, Endian.little)
      ..setUint16(8, method, Endian.little)
      ..setUint16(10, _dosTime, Endian.little)
      ..setUint16(12, _dosDate, Endian.little)
      ..setUint32(14, crc, Endian.little)
      ..setUint32(18, payload.length, Endian.little)
      ..setUint32(22, e.data.length, Endian.little)
      ..setUint16(26, name.length, Endian.little)
      ..setUint16(28, 0, Endian.little);
    final dir = ByteData(46)
      ..setUint32(0, _centralSig, Endian.little)
      ..setUint16(4, _version, Endian.little)
      ..setUint16(6, _version, Endian.little)
      ..setUint16(8, _flagUtf8, Endian.little)
      ..setUint16(10, method, Endian.little)
      ..setUint16(12, _dosTime, Endian.little)
      ..setUint16(14, _dosDate, Endian.little)
      ..setUint32(16, crc, Endian.little)
      ..setUint32(20, payload.length, Endian.little)
      ..setUint32(24, e.data.length, Endian.little)
      ..setUint16(28, name.length, Endian.little)
      ..setUint16(30, 0, Endian.little)
      ..setUint16(32, 0, Endian.little)
      ..setUint16(34, 0, Endian.little)
      ..setUint16(36, 0, Endian.little)
      ..setUint32(38, 0, Endian.little)
      ..setUint32(42, _offset, Endian.little);
    _central
      ..add(dir.buffer.asUint8List())
      ..add(name);
    _offset += 30 + name.length + payload.length;
    _count++;
    if (_offset > _max32) throw ArgumentError('ZIP archive too large');
    return [local.buffer.asUint8List(), name, payload];
  }

  List<Uint8List> end() {
    final dirBytes = _central.takeBytes();
    final end = ByteData(22)
      ..setUint32(0, _endSig, Endian.little)
      ..setUint16(4, 0, Endian.little)
      ..setUint16(6, 0, Endian.little)
      ..setUint16(8, _count, Endian.little)
      ..setUint16(10, _count, Endian.little)
      ..setUint32(12, dirBytes.length, Endian.little)
      ..setUint32(16, _offset, Endian.little)
      ..setUint16(20, 0, Endian.little);
    return [dirBytes, end.buffer.asUint8List()];
  }
}
