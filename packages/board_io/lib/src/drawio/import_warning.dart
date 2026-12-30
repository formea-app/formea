library;

enum ImportWarningKind {
  unknownShape,

  approximatedShape,

  missingIcons,

  unsupportedStyle,

  unsupportedArrow,

  unresolvedEndpoint,

  droppedLink,

  externalImage,

  unreadableImage,

  misplacedCell,

  droppedContent,

  hiddenContent,

  unreadablePage,
}

final class ImportWarning {
  const ImportWarning({
    required this.kind,
    this.detail = '',
    this.page,
    this.count = 1,
    this.cellIds = const [],
  });

  final ImportWarningKind kind;

  final String detail;

  final String? page;

  final int count;

  final List<String> cellIds;

  static const int maxCellIds = 20;

  String get message {
    final where = page == null ? '' : ' on page "$page"';
    final what = detail.isEmpty ? '' : ' ($detail)';
    return '${kind.name}$what$where ×$count';
  }

  @override
  String toString() => 'ImportWarning($message)';
}

final class WarningSink {
  final Map<(ImportWarningKind, String, String?), _Tally> _tallies = {};

  void add(
    ImportWarningKind kind, {
    String detail = '',
    String? page,
    String? cellId,
  }) {
    final tally = _tallies.putIfAbsent((kind, detail, page), _Tally.new);
    tally.count++;
    if (cellId != null && tally.cellIds.length < ImportWarning.maxCellIds) {
      tally.cellIds.add(cellId);
    }
  }

  List<ImportWarning> toList() => List.unmodifiable([
    for (final MapEntry(key: (kind, detail, page), value: t)
        in _tallies.entries)
      ImportWarning(
        kind: kind,
        detail: detail,
        page: page,
        count: t.count,
        cellIds: List.unmodifiable(t.cellIds),
      ),
  ]);
}

final class _Tally {
  int count = 0;
  final List<String> cellIds = [];
}
