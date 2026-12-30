library;

import 'dart:typed_data';

const List<int> _signature = [137, 80, 78, 71, 13, 10, 26, 10];

bool isPng(Uint8List bytes) {
  if (bytes.length < _signature.length) return false;
  for (var i = 0; i < _signature.length; i++) {
    if (bytes[i] != _signature[i]) return false;
  }
  return true;
}

typedef PngChunk = ({String type, Uint8List data, int offset});

Iterable<PngChunk> pngChunks(Uint8List bytes) sync* {
  if (!isPng(bytes)) return;
  final d = ByteData.sublistView(bytes);
  var at = _signature.length;
  while (at + 12 <= bytes.length) {
    final type = String.fromCharCodes(bytes, at + 4, at + 8);
    final start = at + 8, end = start + d.getUint32(at);
    if (end + 4 > bytes.length) return;
    yield (
      type: type,
      data: Uint8List.sublistView(bytes, start, end),
      offset: at,
    );
    if (type == 'IEND') return;
    at = end + 4;
  }
}
