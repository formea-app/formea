import 'dart:convert';
import 'dart:io' show File, Platform;

import 'package:flutter/services.dart';

final String? _pictureFonts = Platform.environment['STORE_FONTS'];

Future<void> loadAppFonts() async {
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json'))
          as List<Object?>;
  for (final entry in manifest.cast<Map<String, Object?>>()) {
    final family = entry['family']! as String;
    if (family.contains('lucide') && !family.endsWith('/Lucide')) continue;
    final loader = FontLoader(family);
    for (final font
        in (entry['fonts']! as List<Object?>).cast<Map<String, Object?>>()) {
      final asset = font['asset']! as String;
      final other = _pictureFonts == null
          ? null
          : File('$_pictureFonts/${asset.split('/').last}');
      loader.addFont(
        other != null && other.existsSync()
            ? other.readAsBytes().then(ByteData.sublistView)
            : rootBundle.load(asset),
      );
    }
    await loader.load();
  }
}
