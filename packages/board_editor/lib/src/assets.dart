library;

import 'dart:typed_data';

import 'package:board_core/board_core.dart';

final class StoredAsset {
  const StoredAsset({
    required this.id,
    required this.bytes,
    required this.mime,
    this.name,
  });

  final String id;

  final Uint8List bytes;

  final String mime;

  final String? name;
}

abstract interface class AssetStore {
  bool contains(String id);

  StoredAsset? operator [](String id);

  void put(StoredAsset asset);

  Iterable<String> get ids;

  Emitter<String> get changed;
}

final class MemoryAssetStore implements AssetStore {
  MemoryAssetStore([Iterable<StoredAsset> assets = const []]) {
    for (final a in assets) {
      _assets[a.id] = a;
    }
  }

  final Map<String, StoredAsset> _assets = {};
  final Emitter<String> _changed = Emitter<String>();

  @override
  bool contains(String id) => _assets.containsKey(id);

  @override
  StoredAsset? operator [](String id) => _assets[id];

  @override
  void put(StoredAsset asset) {
    _assets[asset.id] = asset;
    _changed.emit(asset.id);
  }

  @override
  Iterable<String> get ids => _assets.keys;

  @override
  Emitter<String> get changed => _changed;
}
