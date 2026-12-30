library;

import 'dart:convert';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart' show StoredAsset;
import 'package:board_io/board_io.dart' show assetIdOf;
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../storage/storage_fs.dart';

@immutable
final class MyShape {
  const MyShape({
    required this.assetId,
    required this.name,
    required this.spec,
    required this.bytes,
    required this.def,
  });

  final String assetId;

  final String name;

  final CustomShapeSpec spec;

  final Uint8List bytes;

  final ShapeDef def;

  String get id => customShapeIdOf(assetId);
}

final class MyShapesStore extends ChangeNotifier {
  MyShapesStore({required this.fs, required this.directory});

  final StorageFs fs;

  final String directory;

  static const int maxShapes = 2000;

  final List<MyShape> _shapes = [];
  final Map<String, ({Uint8List bytes, ShapeDef def})> _learnt = {};
  ShapeLibrary? _library;
  Future<void>? _loading;
  Future<void> _writing = Future<void>.value();
  bool _disposed = false;

  String get _indexPath => p.join(directory, 'index.json');

  String _shapePath(String assetId) => p.join(directory, '$assetId.json');

  List<MyShape> get shapes => List.unmodifiable(_shapes);

  ShapeLibrary get library => _library ??= ShapeLibrary(
    id: customShapeLibraryId,
    name: 'My shapes',
    shapes: [for (final s in _shapes) s.def],
  );

  MyShape? shape(String id) {
    for (final s in _shapes) {
      if (s.id == id) return s;
    }
    return null;
  }

  ShapeDef? resolve(String id) => shape(id)?.def ?? _learnt[id]?.def;

  StoredAsset? assetFor(String shapeId) {
    final asset = customShapeAssetOf(shapeId);
    if (asset == null) return null;
    final mine = shape(shapeId);
    final bytes = mine?.bytes ?? _learnt[shapeId]?.bytes;
    if (bytes == null) return null;
    return StoredAsset(
      id: asset,
      bytes: bytes,
      mime: customShapeMime,
      name: mine?.name ?? resolve(shapeId)?.name,
    );
  }

  bool learn(String assetId, Uint8List bytes) {
    final id = customShapeIdOf(assetId);
    if (_learnt.containsKey(id) || shape(id) != null) return false;
    if (customShapeAssetOf(id) == null || assetIdOf(bytes) != assetId) {
      return false;
    }
    final CustomShapeSpec spec;
    try {
      spec = CustomShapeSpec.decode(bytes);
    } on CustomShapeException {
      return false;
    }
    _learnt[id] = (bytes: bytes, def: spec.toShapeDef(id));
    _changed();
    return true;
  }

  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    final index = await _readOrNull(_indexPath);
    if (index == null) return;
    Object? json;
    try {
      json = jsonDecode(utf8.decode(index));
    } on FormatException {
      debugPrint('[my shapes] index unreadable');
      return;
    }
    final entries = switch (json) {
      {'shapes': final List<Object?> list} => list,
      _ => const <Object?>[],
    };
    for (final e in entries.take(maxShapes)) {
      if (e case {'asset': final String asset, 'name': final String name}) {
        final bytes = await _readOrNull(_shapePath(asset));
        if (bytes == null || assetIdOf(bytes) != asset) continue;
        final entry = _entry(asset, bytes, name);
        if (entry != null && shape(entry.id) == null) _shapes.add(entry);
      }
    }
    if (_shapes.isNotEmpty) _changed();
  }

  Future<MyShape> add(CustomShapeSpec spec, {String? name}) async {
    await load();
    final bytes = spec.encode();
    final asset = assetIdOf(bytes);
    final existing = shape(customShapeIdOf(asset));
    if (existing != null) return existing;
    if (_shapes.length >= maxShapes) throw StateError('My shapes is full');
    final shown = _nameOr(name, spec.name);
    final entry = _entry(asset, bytes, shown)!;
    await fs.writeAtomic(_shapePath(asset), bytes);
    _shapes.insert(0, entry);
    _learnt.remove(entry.id);
    try {
      await _saveIndex();
    } on Object {
      _shapes.remove(entry);
      rethrow;
    }
    _changed();
    return entry;
  }

  Future<bool> rename(String id, String name) async {
    await load();
    final i = _shapes.indexWhere((s) => s.id == id);
    final shown = name.trim();
    if (i < 0 || shown.isEmpty) return false;
    final old = _shapes[i];
    _shapes[i] = _entry(old.assetId, old.bytes, shown)!;
    try {
      await _saveIndex();
    } on Object catch (e) {
      debugPrint('[my shapes] rename not saved: $e');
      _shapes[i] = old;
      return false;
    }
    _changed();
    return true;
  }

  Future<bool> remove(String id) async {
    await load();
    final i = _shapes.indexWhere((s) => s.id == id);
    if (i < 0) return false;
    final old = _shapes.removeAt(i);
    try {
      await _saveIndex();
    } on Object catch (e) {
      debugPrint('[my shapes] removal not saved: $e');
      _shapes.insert(i, old);
      return false;
    }
    _learnt[old.id] = (bytes: old.bytes, def: old.def);
    try {
      await fs.delete(_shapePath(old.assetId));
    } on Object catch (e) {
      debugPrint('[my shapes] file of a removed shape left: $e');
    }
    _changed();
    return true;
  }

  MyShape? _entry(String asset, Uint8List bytes, String name) {
    final CustomShapeSpec spec;
    try {
      spec = CustomShapeSpec.decode(bytes);
    } on CustomShapeException {
      return null;
    }
    final id = customShapeIdOf(asset);
    final shown = _nameOr(name, spec.name);
    return MyShape(
      assetId: asset,
      name: shown,
      spec: spec,
      bytes: bytes,
      def: spec.toShapeDef(id, displayName: shown),
    );
  }

  static String _nameOr(String? name, String fallback) {
    final n = name?.trim() ?? '';
    final shown = n.isNotEmpty ? n : fallback.trim();
    final cut = shown.length > CustomShapeLimits.maxName
        ? shown.substring(0, CustomShapeLimits.maxName).trimRight()
        : shown;
    return cut.isEmpty ? 'Shape' : cut;
  }

  Future<void> _saveIndex() {
    final bytes = Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'version': 1,
          'shapes': [
            for (final s in _shapes) {'asset': s.assetId, 'name': s.name},
          ],
        }),
      ),
    );
    final write = _writing.then((_) => fs.writeAtomic(_indexPath, bytes));
    _writing = write.catchError((Object _) {});
    return write;
  }

  void _changed() {
    if (_disposed) return;
    _library = null;
    notifyListeners();
  }

  Future<Uint8List?> _readOrNull(String path) async {
    try {
      return await fs.read(path);
    } on Object {
      return null;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
