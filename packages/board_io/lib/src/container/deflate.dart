library;

import 'dart:typed_data';

import 'package:archive/archive.dart';

Uint8List deflateRaw(Uint8List bytes) => Deflate(bytes).getBytes();

final class InflateException implements Exception {
  const InflateException(this.message, {this.overLimit = false});

  final String message;

  final bool overLimit;

  @override
  String toString() => 'InflateException: $message';
}

Uint8List inflateRaw(
  Uint8List data, {
  required int maxOutput,
  int? expectedSize,
}) {
  final initial = expectedSize == null
      ? (data.length * 4).clamp(1024, 1 << 20)
      : expectedSize.clamp(1, maxOutput);
  final out = _CappedOutput(maxOutput, initial);
  final Inflate inflater;
  try {
    inflater = Inflate(data, output: out);
  } on InflateException {
    rethrow;
  } catch (e) {
    throw InflateException('invalid DEFLATE data ($e)');
  }
  if (!inflater.isFinished) {
    throw const InflateException('truncated DEFLATE data');
  }
  return out.getBytes();
}

Uint8List? inflateRawPrefix(Uint8List data, int length) {
  final out = _PrefixOutput(length);
  try {
    Inflate(data, output: out);
  } on _PrefixFull {
  } catch (_) {
    return null;
  }
  return out.getBytes();
}

final class _PrefixFull implements Exception {
  const _PrefixFull();
}

final class _PrefixOutput extends OutputMemoryStream {
  _PrefixOutput(this._max) : super(size: _max.clamp(1, 1 << 16));

  final int _max;

  int _room(int more) => (_max - length).clamp(0, more);

  @override
  void writeByte(int value) {
    if (_room(1) == 0) throw const _PrefixFull();
    super.writeByte(value);
  }

  @override
  void writeBytes(List<int> bytes, {int? length}) {
    final n = length ?? bytes.length;
    final fit = _room(n);
    super.writeBytes(bytes, length: fit);
    if (fit < n) throw const _PrefixFull();
  }

  @override
  void writeStream(InputStream stream) => writeBytes(stream.toUint8List());

  @override
  void writeBackReference(int distance, int count) {
    final fit = _room(count);
    if (fit > 0) super.writeBackReference(distance, fit);
    if (fit < count) throw const _PrefixFull();
  }
}

final class _CappedOutput extends OutputMemoryStream {
  _CappedOutput(this._max, int initialSize) : super(size: initialSize);

  final int _max;

  void _check(int more) {
    if (length + more > _max) {
      throw InflateException(
        'inflated data exceeds $_max bytes',
        overLimit: true,
      );
    }
  }

  @override
  void writeByte(int value) {
    _check(1);
    super.writeByte(value);
  }

  @override
  void writeBytes(List<int> bytes, {int? length}) {
    _check(length ?? bytes.length);
    super.writeBytes(bytes, length: length);
  }

  @override
  void writeStream(InputStream stream) {
    _check(stream.length);
    super.writeStream(stream);
  }

  @override
  void writeBackReference(int distance, int count) {
    _check(count);
    super.writeBackReference(distance, count);
  }
}
