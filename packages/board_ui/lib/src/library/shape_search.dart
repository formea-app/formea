library;

import 'package:board_core/board_core.dart';

import '../l10n/generated/board_l10n.dart';
import '../l10n/l10n_lookup.dart';

String shapeLabel(BoardL10n l, ShapeDef def) =>
    shapeNameOf(l, def.id) ?? def.name;

String libraryLabel(BoardL10n l, ShapeLibrary library) =>
    libraryNameOf(l, library.id) ?? library.name;

String libraryGroupLabel(BoardL10n l, String group) => switch (group) {
  'General' => l.libraryGroupGeneral,
  'Software' => l.libraryGroupSoftware,
  'Business' => l.libraryGroupBusiness,
  'Engineering' => l.libraryGroupEngineering,
  'Design' => l.libraryGroupDesign,
  'Network' => l.libraryGroupNetwork,
  'Cloud' => l.libraryGroupCloud,
  _ => group,
};

final class ShapeSearchHit {
  const ShapeSearchHit(this.def, this.library);

  final ShapeDef def;

  final ShapeLibrary library;
}

final class ShapeSearchIndex {
  ShapeSearchIndex(List<ShapeLibrary> libraries, BoardL10n l) {
    for (var li = 0; li < libraries.length; li++) {
      final lib = libraries[li];
      final libName = foldForSearch('${libraryLabel(l, lib)} ${lib.name}');
      for (final def in lib.shapes) {
        final name = foldForSearch(shapeLabel(l, def));
        final english = foldForSearch(def.name);
        final words = foldForSearch(
          [...def.keywords, def.category ?? ''].join(' '),
        );
        _entries.add(
          _Entry(
            ShapeSearchHit(def, lib),
            name,
            english,
            words,
            libName,
            li,
            _entries.length,
          ),
        );
      }
    }
  }

  final List<_Entry> _entries = [];

  int get length => _entries.length;

  List<ShapeSearchHit> search(String query) {
    final q = foldForSearch(query.trim());
    if (q.isEmpty) return const [];
    final words = q.split(RegExp(r'\s+'));
    final scored = <(int, _Entry)>[];
    for (final e in _entries) {
      final all = '${e.name} ${e.english} ${e.words} ${e.library}';
      if (!words.every(all.contains)) continue;
      final score = e.name.startsWith(q)
          ? 0
          : e.name.contains(q)
          ? 1
          : e.english.contains(q)
          ? 2
          : e.words.contains(q)
          ? 3
          : 4;
      scored.add((score, e));
    }
    scored.sort((a, b) {
      final s = a.$1.compareTo(b.$1);
      if (s != 0) return s;
      final l = a.$2.libraryIndex.compareTo(b.$2.libraryIndex);
      return l != 0 ? l : a.$2.index.compareTo(b.$2.index);
    });
    return [for (final s in scored) s.$2.hit];
  }
}

final class _Entry {
  _Entry(
    this.hit,
    this.name,
    this.english,
    this.words,
    this.library,
    this.libraryIndex,
    this.index,
  );

  final ShapeSearchHit hit;
  final String name;
  final String english;
  final String words;
  final String library;
  final int libraryIndex;
  final int index;
}
