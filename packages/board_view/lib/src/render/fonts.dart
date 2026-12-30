library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

@immutable
final class BoardFontFile {
  const BoardFontFile(this.asset, {this.weight = 400, this.italic = false});

  final String asset;

  final int weight;

  final bool italic;
}

abstract final class BoardFonts {
  static const String package = 'board_view';

  static const String inter = 'Inter';

  static const String jetBrainsMono = 'JetBrains Mono';

  static const String caveat = 'Caveat';

  static const List<String> families = [inter, jetBrainsMono, caveat];

  static const Map<String, List<BoardFontFile>> files = {
    inter: [
      BoardFontFile('assets/fonts/Inter-Regular.ttf'),
      BoardFontFile('assets/fonts/Inter-Italic.ttf', italic: true),
      BoardFontFile('assets/fonts/Inter-Medium.ttf', weight: 500),
      BoardFontFile('assets/fonts/Inter-SemiBold.ttf', weight: 600),
      BoardFontFile('assets/fonts/Inter-Bold.ttf', weight: 700),
      BoardFontFile(
        'assets/fonts/Inter-BoldItalic.ttf',
        weight: 700,
        italic: true,
      ),
    ],
    jetBrainsMono: [
      BoardFontFile('assets/fonts/JetBrainsMono-Regular.ttf'),
      BoardFontFile('assets/fonts/JetBrainsMono-Bold.ttf', weight: 700),
    ],
    caveat: [
      BoardFontFile('assets/fonts/Caveat-Regular.ttf'),
      BoardFontFile('assets/fonts/Caveat-Bold.ttf', weight: 700),
    ],
  };

  static const Map<String, String> licenses = {
    inter: 'assets/fonts/LICENSES/Inter-OFL.txt',
    jetBrainsMono: 'assets/fonts/LICENSES/JetBrainsMono-OFL.txt',
    caveat: 'assets/fonts/LICENSES/Caveat-OFL.txt',
  };

  static String resolve(String family) {
    for (final f in families) {
      if (f == family) return f;
    }
    final key = _normalise(family);
    for (final f in families) {
      if (_normalise(f) == key) return f;
    }
    return inter;
  }

  static String engineFamily(String family) =>
      'packages/$package/${resolve(family)}';

  static final Map<String, Future<void>> _loading = {};

  static Future<void> load({AssetBundle? bundle}) {
    final b = bundle ?? rootBundle;
    return loadWith((asset) => b.load('packages/$package/$asset'));
  }

  static Future<void> loadWith(Future<ByteData> Function(String asset) read) {
    final pending = <Future<void>>[];
    for (final family in families) {
      pending.add(
        _loading.putIfAbsent(family, () async {
          final loader = FontLoader(engineFamily(family));
          for (final file in files[family]!) {
            loader.addFont(read(file.asset));
          }
          await loader.load();
        }),
      );
    }
    return Future.wait(pending);
  }

  static void registerLicenses({AssetBundle? bundle}) {
    final b = bundle ?? rootBundle;
    LicenseRegistry.addLicense(() async* {
      for (final e in licenses.entries) {
        final text = await b.loadString('packages/$package/${e.value}');
        yield LicenseEntryWithLineBreaks([e.key], text);
      }
    });
  }

  static String _normalise(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[\s_\-]'), '');
}
