library;

import 'failure.dart';
import 'limits.dart';

extension type const Args(Map<String, Object?> _map) {
  bool has(String key) => _map[key] != null;

  Object? raw(String key) => _map[key];

  String? string(String key, {required int max, bool trim = true}) {
    final v = _map[key];
    if (v == null) return null;
    if (v is! String) throw ToolFailure('"$key" must be a string.');
    final s = trim ? v.trim() : v;
    if (s.length > max) {
      throw ToolFailure('"$key" is longer than $max characters.');
    }
    return s;
  }

  String requiredString(String key, {required int max}) {
    final s = string(key, max: max);
    if (s == null || s.isEmpty) throw ToolFailure('"$key" is required.');
    return s;
  }

  double? number(String key, {double bound = Limits.maxCoordinate}) {
    final v = _map[key];
    if (v == null) return null;
    if (v is! num || !v.isFinite || v.abs() > bound) {
      throw ToolFailure('"$key" must be a number between -$bound and $bound.');
    }
    return v.toDouble();
  }

  double? size(String key) {
    final v = number(key);
    if (v == null) return null;
    if (v < 1 || v > 20000) {
      throw ToolFailure('"$key" must be between 1 and 20000.');
    }
    return v;
  }

  int? integer(String key, {required int min, required int max}) {
    final v = _map[key];
    if (v == null) return null;
    final i = switch (v) {
      final int i => i,
      final double d when d == d.truncateToDouble() => d.toInt(),
      _ => throw ToolFailure('"$key" must be a whole number.'),
    };
    if (i < min || i > max) {
      throw ToolFailure('"$key" must be between $min and $max.');
    }
    return i;
  }

  bool flag(String key, {bool fallback = false}) => switch (_map[key]) {
    null => fallback,
    final bool b => b,
    _ => throw ToolFailure('"$key" must be true or false.'),
  };

  List<Object?> list(String key, {int max = Limits.maxItemsPerCall}) {
    final v = _map[key];
    if (v == null) return const [];
    if (v is! List<Object?>) throw ToolFailure('"$key" must be a list.');
    if (v.length > max) {
      throw ToolFailure(
        '"$key" has ${v.length} entries; at most $max fit in one call. '
        'Send the rest in another call.',
      );
    }
    return v;
  }

  List<Args> objects(String key, {int max = Limits.maxItemsPerCall}) {
    final items = list(key, max: max);
    if (items.isEmpty) {
      throw ToolFailure('"$key" must have at least one entry.');
    }
    return [
      for (final (i, e) in items.indexed)
        if (e is Map<String, Object?>)
          Args(e)
        else
          throw ToolFailure('Entry ${i + 1} of "$key" must be an object.'),
    ];
  }

  String? colour(String key, {bool allowNone = false}) {
    final s = string(key, max: 16);
    if (s == null) return null;
    final lower = s.toLowerCase();
    if (allowNone && lower == 'none') return lower;
    if (!_hex.hasMatch(lower)) {
      throw ToolFailure(
        '"$key" must be a colour such as "#1f6feb"'
        '${allowNone ? ' or "none"' : ''}.',
      );
    }
    return lower;
  }

  static final RegExp _hex = RegExp(r'^#[0-9a-f]{6}$');

  Object? page([String key = 'page']) => switch (_map[key]) {
    null => null,
    final int i => i,
    final double d when d == d.truncateToDouble() => d.toInt(),
    final String s when s.length <= 64 => s,
    _ => throw ToolFailure('"$key" must be a page number or a page id.'),
  };
}
