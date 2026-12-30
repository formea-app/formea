library;

import 'dart:collection';

import 'frozen.dart';

typedef Json = Map<String, Object?>;

bool jsonEquals(Object? a, Object? b) {
  if (identical(a, b)) return true;
  switch (a) {
    case null:
      return b == null;
    case num():
      return b is num && a == b;
    case String():
    case bool():
      return a == b;
    case List<Object?>():
      if (b is! List<Object?> || a.length != b.length) return false;
      for (var i = 0; i < a.length; i++) {
        if (!jsonEquals(a[i], b[i])) return false;
      }
      return true;
    case Map<Object?, Object?>():
      if (b is! Map<Object?, Object?> || a.length != b.length) return false;
      for (final entry in a.entries) {
        if (!b.containsKey(entry.key)) return false;
        if (!jsonEquals(entry.value, b[entry.key])) return false;
      }
      return true;
    default:
      return a == b;
  }
}

int jsonHash(Object? v) {
  switch (v) {
    case null:
      return 0;
    case num():
      return v.toDouble().hashCode;
    case String():
    case bool():
      return v.hashCode;
    case List<Object?>():
      return Object.hashAll(v.map(jsonHash));
    case Map<Object?, Object?>():
      var h = 0;
      for (final entry in v.entries) {
        h = (h + Object.hash(entry.key, jsonHash(entry.value))) & 0x3FFFFFFF;
      }
      return Object.hash(v.length, h);
    default:
      return v.hashCode;
  }
}

Object? jsonFreeze(Object? v) {
  switch (v) {
    case null:
    case num():
    case String():
    case bool():
      return v;
    case List<Object?>():
      if (isJsonFrozen(v)) return v;
      return markFrozen(List<Object?>.unmodifiable(v.map(jsonFreeze)));
    case Map<Object?, Object?>():
      if (isJsonFrozen(v)) return v;
      final copy = <String, Object?>{};
      for (final entry in v.entries) {
        final key = entry.key;
        if (key is! String) {
          throw ArgumentError.value(v, 'v', 'JSON map keys must be strings');
        }
        copy[key] = jsonFreeze(entry.value);
      }
      return markFrozen(UnmodifiableMapView<String, Object?>(copy));
    default:
      throw ArgumentError.value(v, 'v', 'not a JSON value');
  }
}

double roundCoord(double v) {
  if (!v.isFinite) return v;
  final r = (v * 1000).roundToDouble() / 1000;
  return r == 0 ? 0.0 : r;
}

num jsonNum(double v) => _integral(roundCoord(v));

num jsonFraction(double v) {
  if (!v.isFinite) return v;
  final r = (v * 1000000).roundToDouble() / 1000000;
  return _integral(r == 0 ? 0.0 : r);
}

num _integral(double r) {
  if (r.isFinite && r == r.truncateToDouble() && r.abs() < 9007199254740992) {
    return r.toInt();
  }
  return r;
}
