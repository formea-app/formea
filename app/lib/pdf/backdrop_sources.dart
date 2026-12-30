library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'pdf_engine.dart';

const String pdfMimeType = 'application/pdf';

abstract interface class BackdropSource {
  int get pageCount;

  double aspect(int page);

  Future<ui.Image> render(int page, int widthPx);

  Future<void> close();
}

Future<BackdropSource?> openBackdropSource(
  Uint8List bytes,
  String mime,
  PdfEngine engine,
) async {
  try {
    if (mime == pdfMimeType) return PdfBackdropSource(await engine.open(bytes));
    if (mime.startsWith('image/')) {
      return await PictureBackdropSource.open(bytes);
    }
  } on Object {
    return null;
  }
  return null;
}

final class PdfBackdropSource implements BackdropSource {
  PdfBackdropSource(this.file);

  final PdfFile file;

  @override
  int get pageCount => file.pageCount;

  @override
  double aspect(int page) {
    final s = file.pageSize(page);
    return s.width > 0 && s.height > 0 ? s.height / s.width : 1;
  }

  @override
  Future<ui.Image> render(int page, int widthPx) => file.render(page, widthPx);

  @override
  Future<void> close() => file.close();
}

final class PictureBackdropSource implements BackdropSource {
  PictureBackdropSource._(this._bytes, this._width, this._height);

  static Future<PictureBackdropSource> open(Uint8List bytes) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    try {
      final d = await ui.ImageDescriptor.encoded(buffer);
      try {
        if (d.width <= 0 || d.height <= 0) throw StateError('empty picture');
        return PictureBackdropSource._(bytes, d.width, d.height);
      } finally {
        d.dispose();
      }
    } finally {
      buffer.dispose();
    }
  }

  final Uint8List _bytes;
  final int _width;
  final int _height;

  @override
  int get pageCount => 1;

  @override
  double aspect(int page) => _height / _width;

  @override
  Future<ui.Image> render(int page, int widthPx) async {
    final w = widthPx.clamp(1, _width);
    final codec = await ui.instantiateImageCodec(
      _bytes,
      targetWidth: w,
      targetHeight: (w * _height / _width).round().clamp(1, 1 << 15),
    );
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  @override
  Future<void> close() async {}
}
