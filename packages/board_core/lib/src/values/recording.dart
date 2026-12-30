library;

final class PageRecording {
  const PageRecording({
    required this.asset,
    required this.durationMs,
    required this.startedAtMs,
  });

  final String asset;

  final int durationMs;

  final int startedAtMs;

  Map<String, Object?> toJson() => {
    'asset': asset,
    'ms': durationMs,
    'at': startedAtMs,
  };

  static PageRecording? tryParse(Object? value) {
    if (value is! Map) return null;
    final asset = value['asset'];
    final ms = value['ms'];
    final at = value['at'];
    if (asset is! String || asset.isEmpty) return null;
    return PageRecording(
      asset: asset,
      durationMs: ms is num && ms.isFinite && ms > 0 ? ms.round() : 0,
      startedAtMs: at is num && at.isFinite ? at.round() : 0,
    );
  }

  static List<PageRecording> listOf(Object? value) => [
    if (value is List)
      for (final e in value) ?tryParse(e),
  ];

  static List<Object?>? withAdded(Object? value, PageRecording recording) {
    final list = value is List ? value : const <Object?>[];
    for (final e in list) {
      if (tryParse(e)?.asset == recording.asset) return null;
    }
    return [...list, recording.toJson()];
  }

  static Object? withRemoved(Object? value, String asset) {
    if (value is! List) return value;
    final kept = [
      for (final e in value)
        if (tryParse(e)?.asset != asset) e,
    ];
    if (kept.length == value.length) return value;
    return kept.isEmpty ? null : kept;
  }

  @override
  bool operator ==(Object other) =>
      other is PageRecording &&
      other.asset == asset &&
      other.durationMs == durationMs &&
      other.startedAtMs == startedAtMs;

  @override
  int get hashCode => Object.hash(asset, durationMs, startedAtMs);

  @override
  String toString() => 'PageRecording($asset, ${durationMs}ms)';
}
