library;

import 'package:board_packs/board_packs.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

void registerPackLicenses({
  AssetBundle? bundle,
  List<String> ids = BoardPackAssets.bundled,
}) {
  LicenseRegistry.addLicense(() async* {
    final b = bundle ?? rootBundle;
    for (final id in ids) {
      final String notice;
      final String license;
      final String name;
      try {
        notice = await b.loadString(BoardPackAssets.notice(id));
        license = await b.loadString(BoardPackAssets.license(id));
        final data = await b.load(BoardPackAssets.pack(id));
        final pack = StencilPack.decode(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        name = pack.source.name ?? pack.name;
      } on Object catch (e) {
        debugPrint('[packs] licence of "$id" not listed: $e');
        continue;
      }
      yield LicenseEntryWithLineBreaks([name], notice);
      yield LicenseEntryWithLineBreaks([name], license);
    }
  });
}
