library;

import 'dart:typed_data';

import 'package:board_core/board_core.dart' show Rect2;

final class ExportFont {
  const ExportFont({
    required this.family,
    required this.bytes,
    this.bold = false,
    this.italic = false,
  });

  final String family;

  final bool bold;

  final bool italic;

  final Uint8List bytes;

  String get mime {
    if (bytes.length >= 4) {
      final tag = String.fromCharCodes(bytes.sublist(0, 4));
      if (tag == 'OTTO') return 'font/otf';
      if (tag == 'wOFF') return 'font/woff';
      if (tag == 'wOF2') return 'font/woff2';
    }
    return 'font/ttf';
  }
}

final class ExportMetadata {
  const ExportMetadata({
    this.names = false,
    this.links = false,
    this.data = false,
  });

  static const ExportMetadata none = ExportMetadata();

  final bool names;

  final bool links;

  final bool data;
}

typedef BackdropWord = ({String text, Rect2 box});

final class BackdropRef {
  const BackdropRef(this.asset, [this.page = 0]);

  final String asset;

  final int page;

  @override
  bool operator ==(Object other) =>
      other is BackdropRef && other.asset == asset && other.page == page;

  @override
  int get hashCode => Object.hash(asset, page);

  @override
  String toString() => 'BackdropRef($asset, $page)';
}
