library;

import 'package:board_core/board_core.dart';

import 'basic/basic_shapes.dart';

final class MapShapeRegistry implements ShapeRegistry {
  MapShapeRegistry({
    Iterable<ShapeLibrary> libraries = const [],
    ShapeDef? fallback,
    this.standIn,
  }) : fallback = fallback ?? basicRect {
    for (final l in libraries) {
      _entries.add(_Entry(l, null));
    }
    _reindex();
  }

  final List<_Entry> _entries = [];
  Map<String, ShapeDef> _byId = const {};
  List<ShapeLibrary> _libraries = const [];

  @override
  final ShapeDef fallback;

  final ShapeDef? Function(String id)? standIn;

  final Map<String, ShapeDef?> _standIns = {};

  final Emitter<void> changed = Emitter<void>();

  @override
  List<ShapeLibrary> get libraries => _libraries;

  ShapeLibrary? library(String id) {
    for (final e in _entries) {
      if (e.library.id == id) return e.library;
    }
    return null;
  }

  void addLibrary(
    ShapeLibrary library, {
    ShapeDef? Function(String id)? resolver,
  }) {
    final entry = _Entry(library, resolver);
    final i = _entries.indexWhere((e) => e.library.id == library.id);
    if (i >= 0) {
      _entries[i] = entry;
    } else {
      _entries.add(entry);
    }
    _reindex();
    changed.emit(null);
  }

  bool removeLibrary(String id) {
    final i = _entries.indexWhere((e) => e.library.id == id);
    if (i < 0) return false;
    _entries.removeAt(i);
    _reindex();
    changed.emit(null);
    return true;
  }

  ShapeDef? lookup(String id) {
    final listed = _byId[id];
    if (listed != null) return listed;
    for (final e in _entries) {
      final r = e.resolver;
      if (r == null) continue;
      ShapeDef? found;
      try {
        found = r(id);
      } catch (_) {
        found = null;
      }
      if (found != null) return found;
    }
    return null;
  }

  @override
  ShapeDef resolve(String id) => lookup(id) ?? _absent(id) ?? fallback;

  ShapeDef? _absent(String id) {
    final make = standIn;
    final dot = id.indexOf('.');
    if (make == null || dot <= 0 || library(id.substring(0, dot)) != null) {
      return null;
    }
    return _standIns.putIfAbsent(id, () => make(id));
  }

  @override
  bool has(String id) => lookup(id) != null;

  Iterable<ShapeDef> get shapes sync* {
    for (final l in _libraries) {
      yield* l.shapes;
    }
  }

  void dispose() => changed.dispose();

  void _reindex() {
    _standIns.clear();
    final map = <String, ShapeDef>{};
    for (final e in _entries) {
      for (final s in e.library.shapes) {
        map.putIfAbsent(s.id, () => s);
      }
    }
    _byId = Map.unmodifiable(map);
    _libraries = List.unmodifiable([for (final e in _entries) e.library]);
  }
}

final class _Entry {
  _Entry(this.library, this.resolver);

  final ShapeLibrary library;
  final ShapeDef? Function(String id)? resolver;
}
