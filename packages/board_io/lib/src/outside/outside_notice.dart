library;

enum OutsideNoticeKind {
  unsupported,

  unreadableImage,

  unconvertedImage,

  imageTooLarge,

  pasteTooLarge,

  tooManyPictures,

  textTruncated,

  newerClipboard,

  failed,
}

final class OutsideNotice {
  const OutsideNotice({required this.kind, this.count = 1, this.detail = ''});

  final OutsideNoticeKind kind;

  final int count;

  final String detail;

  String get message =>
      '${kind.name}${detail.isEmpty ? '' : ' ($detail)'} ×$count';

  @override
  bool operator ==(Object other) =>
      other is OutsideNotice &&
      other.kind == kind &&
      other.count == count &&
      other.detail == detail;

  @override
  int get hashCode => Object.hash(kind, count, detail);

  @override
  String toString() => 'OutsideNotice($message)';
}

final class NoticeSink {
  final Map<(OutsideNoticeKind, String), int> _counts = {};

  void add(OutsideNoticeKind kind, {String detail = '', int count = 1}) {
    _counts.update((kind, detail), (c) => c + count, ifAbsent: () => count);
  }

  bool get isEmpty => _counts.isEmpty;

  int get total => _counts.values.fold(0, (a, b) => a + b);

  List<OutsideNotice> toList() => List.unmodifiable([
    for (final MapEntry(key: (kind, detail), value: count) in _counts.entries)
      OutsideNotice(kind: kind, count: count, detail: detail),
  ]);
}
