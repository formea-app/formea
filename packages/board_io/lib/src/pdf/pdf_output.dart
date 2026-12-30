library;

import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:pdf/pdf.dart';

const int _idLength = 16;

final Uint8List _placeholderId = Uint8List(_idLength);

final class ReproduciblePdfDocument extends PdfDocument {
  ReproduciblePdfDocument() : super(deflate: zlibDeflate);

  @override
  Uint8List get documentID => _placeholderId;
}

List<int> zlibDeflate(List<int> data) {
  final raw = Deflate(data).getBytes();
  final adler = getAdler32(data);
  return Uint8List(raw.length + 6)
    ..[0] = 0x78
    ..[1] = 0x9C
    ..setRange(2, raw.length + 2, raw)
    ..[raw.length + 2] = (adler >> 24) & 0xFF
    ..[raw.length + 3] = (adler >> 16) & 0xFF
    ..[raw.length + 4] = (adler >> 8) & 0xFF
    ..[raw.length + 5] = adler & 0xFF;
}

Future<Uint8List> finishPdf(ReproduciblePdfDocument document) async {
  final bytes = Uint8List.fromList(await document.save());
  final placeholder = '<${'00' * _idLength}>'.codeUnits;
  final digest = sha256.convert(bytes).bytes.sublist(0, _idLength);
  final hex =
      '<${[for (final b in digest) b.toRadixString(16).padLeft(2, '0')].join()}>'
          .codeUnits;
  for (
    var i = _indexOf(bytes, placeholder, 0);
    i >= 0;
    i = _indexOf(bytes, placeholder, i + placeholder.length)
  ) {
    bytes.setRange(i, i + hex.length, hex);
  }
  return bytes;
}

int _indexOf(Uint8List data, List<int> pattern, int from) {
  final last = data.length - pattern.length;
  outer:
  for (var i = from; i <= last; i++) {
    for (var j = 0; j < pattern.length; j++) {
      if (data[i + j] != pattern[j]) continue outer;
    }
    return i;
  }
  return -1;
}
