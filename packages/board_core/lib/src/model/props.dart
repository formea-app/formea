library;

import '../util/frozen.dart';
import '../util/json.dart';

extension type const Props._(Map<String, Object?> _map) implements Object {
  factory Props(Map<String, Object?> map) {
    final copy = <String, Object?>{};
    for (final entry in map.entries) {
      final v = entry.value;
      if (v != null) copy[entry.key] = jsonFreeze(v);
    }
    return Props._(adoptFrozenMap(copy));
  }

  static const Props empty = Props._(<String, Object?>{});

  Object? operator [](String key) => _map[key];

  bool has(String key) => _map.containsKey(key);

  Iterable<String> get keys => _map.keys;

  int get length => _map.length;

  Map<String, Object?> toJson() => _map;

  Props merged(Map<String, Object?> patch) {
    if (patch.isEmpty) return this;
    final copy = Map<String, Object?>.of(_map);
    for (final entry in patch.entries) {
      final v = entry.value;
      if (v == null) {
        copy.remove(entry.key);
      } else {
        copy[entry.key] = jsonFreeze(v);
      }
    }
    return Props._(adoptFrozenMap(copy));
  }

  bool sameAs(Props other) => jsonEquals(_map, other._map);

  int get contentHash => jsonHash(_map);

  num? number(String k) => switch (_map[k]) {
    final num v => v,
    _ => null,
  };

  double? real(String k) => switch (_map[k]) {
    final num v => v.toDouble(),
    _ => null,
  };

  String? string(String k) => switch (_map[k]) {
    final String v => v,
    _ => null,
  };

  bool? flag(String k) => switch (_map[k]) {
    final bool v => v,
    _ => null,
  };

  List<Object?>? list(String k) => switch (_map[k]) {
    final List<Object?> v => v,
    _ => null,
  };

  Map<String, Object?>? map(String k) => switch (_map[k]) {
    final Map<String, Object?> v => v,
    _ => null,
  };
}
