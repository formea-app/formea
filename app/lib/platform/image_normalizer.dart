library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:board_io/board_io.dart';

const int maxStoredImageSide = 8192;

final class NormalizedImage {
  const NormalizedImage({
    required this.bytes,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;

  final int width;

  final int height;
}

abstract interface class ImageNormalizer {
  Future<NormalizedImage?> normalize(Uint8List bytes, {int maxSide});
}

final class CodecImageNormalizer implements ImageNormalizer {
  const CodecImageNormalizer();

  @override
  Future<NormalizedImage?> normalize(
    Uint8List bytes, {
    int maxSide = maxStoredImageSide,
  }) async {
    ui.ImmutableBuffer? buffer;
    ui.ImageDescriptor? descriptor;
    ui.Codec? codec;
    ui.Image? image;
    try {
      buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      descriptor = await ui.ImageDescriptor.encoded(buffer);
      final w = descriptor.width, h = descriptor.height;
      if (w <= 0 || h <= 0) return null;
      final longest = w > h ? w : h;
      final scale = longest > maxSide ? maxSide / longest : 1.0;
      final tw = (w * scale).round().clamp(1, maxSide);
      final th = (h * scale).round().clamp(1, maxSide);
      codec = await descriptor.instantiateCodec(
        targetWidth: tw,
        targetHeight: th,
      );
      image = (await codec.getNextFrame()).image;
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) return null;
      return NormalizedImage(
        bytes: data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        width: image.width,
        height: image.height,
      );
    } on Object {
      return null;
    } finally {
      image?.dispose();
      codec?.dispose();
      descriptor?.dispose();
      buffer?.dispose();
    }
  }
}

bool needsNormalizing(Uint8List bytes) {
  final s = sniffImage(bytes);
  if (s == null) return false;
  if (!s.isStorable) return true;
  return s.width! > maxStoredImageSide || s.height! > maxStoredImageSide;
}

Future<OutsideContent> normalizeOutside(
  OutsideContent content,
  ImageNormalizer normalizer,
) async {
  var changed = false;
  final items = <OutsideItem>[];
  for (final item in content.items) {
    final forms = <String, Uint8List>{};
    var itemChanged = false;
    for (final e in item.forms.entries) {
      final type = OutsideItem.mediaTypeOf(e.key);
      final candidate =
          type.startsWith('image/') && type != 'image/svg+xml' ||
          item.fileName != null && !type.startsWith('text/');
      if (candidate && needsNormalizing(e.value)) {
        final n = await normalizer.normalize(e.value);
        if (n != null) {
          forms['image/png'] = n.bytes;
          itemChanged = true;
          continue;
        }
      }
      forms[e.key] = e.value;
    }
    if (itemChanged) {
      changed = true;
      final name = item.fileName;
      items.add(
        OutsideItem(
          forms: forms,
          fileName: name == null ? null : '${item.baseName ?? 'image'}.png',
        ),
      );
    } else {
      items.add(item);
    }
  }
  return changed
      ? OutsideContent(items: items, origin: content.origin)
      : content;
}
