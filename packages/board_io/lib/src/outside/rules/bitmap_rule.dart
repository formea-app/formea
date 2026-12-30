library;

import 'dart:typed_data';

import '../image_piece.dart';
import '../outside_content.dart';
import '../outside_limits.dart';
import '../outside_notice.dart';
import '../plan_builder.dart';
import '../sniff/sniff_image.dart';
import '../sniff/sniffed_image.dart';
import 'outside_rule.dart';

const List<String> _storedTypes = [
  'image/png',
  'image/jpeg',
  'image/gif',
  'image/webp',
];

const Set<String> _bitmapExtensions = {
  'png',
  'jpg',
  'jpeg',
  'jpe',
  'jfif',
  'gif',
  'webp',
  'bmp',
  'dib',
  'tif',
  'tiff',
  'heic',
  'heif',
  'avif',
};

final class BitmapRule extends OutsideRule {
  const BitmapRule();

  @override
  int get number => 3;

  @override
  bool recognises(ItemView item) => _candidates(item).isNotEmpty;

  @override
  bool apply(ItemView item, PlanBuilder builder) {
    final candidates = _candidates(item);
    SniffedImage? other;
    var tooLarge = false;
    for (final (_, bytes) in candidates) {
      if (bytes.length > OutsideLimits.maxImageBytes) {
        tooLarge = true;
        continue;
      }
      final sniffed = sniffImage(bytes);
      if (sniffed == null) continue;
      if (!sniffed.isStorable) {
        other ??= sniffed;
        continue;
      }
      if (builder.takePicture()) {
        addImagePiece(
          builder,
          bytes,
          sniffed,
          name: item.item.baseName,
          fileName: item.item.fileName,
        );
      }
      return true;
    }
    if (other != null) {
      builder.notices.add(
        OutsideNoticeKind.unconvertedImage,
        detail: other.type.name,
      );
      return true;
    }
    if (tooLarge) {
      builder.notices.add(
        OutsideNoticeKind.imageTooLarge,
        detail: item.item.fileName ?? '',
      );
      return true;
    }
    builder.notices.add(
      OutsideNoticeKind.unreadableImage,
      detail: item.item.fileName ?? candidates.first.$1,
    );
    return false;
  }

  static List<(String, Uint8List)> _candidates(ItemView view) {
    final item = view.item;
    final out = <(String, Uint8List)>[];
    final seen = <String>{};
    void take(String key) {
      if (seen.add(key)) {
        out.add((OutsideItem.mediaTypeOf(key), item.forms[key]!));
      }
    }

    for (final type in _storedTypes) {
      for (final key in item.forms.keys) {
        if (OutsideItem.mediaTypeOf(key) == type) take(key);
      }
    }
    for (final key in item.forms.keys) {
      final type = OutsideItem.mediaTypeOf(key);
      if (type.startsWith('image/') && type != svgType) take(key);
    }
    if (_bitmapExtensions.contains(item.extension)) {
      item.forms.keys.forEach(take);
    }
    return out;
  }
}
