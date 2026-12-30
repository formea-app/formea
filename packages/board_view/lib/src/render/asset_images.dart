library;

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

sealed class AssetImageState {
  const AssetImageState();
}

final class AssetImageLoading extends AssetImageState {
  const AssetImageLoading._();
}

final class AssetImageMissing extends AssetImageState {
  const AssetImageMissing._();
}

final class AssetImageReady extends AssetImageState {
  const AssetImageReady(this.image);

  final ui.Image image;
}

abstract final class AssetImageStates {
  static const AssetImageState loading = AssetImageLoading._();

  static const AssetImageState missing = AssetImageMissing._();
}

abstract interface class AssetImages implements Listenable {
  AssetImageState stateOf(String asset);

  Future<void> preload(Iterable<String> assets);
}

final class MemoryAssetImages extends ChangeNotifier implements AssetImages {
  MemoryAssetImages([Map<String, Uint8List>? bytes]) {
    if (bytes != null) _bytes.addAll(bytes);
  }

  final Map<String, Uint8List> _bytes = {};
  final Map<String, AssetImageState> _states = {};
  final Map<String, Future<void>> _decoding = {};
  bool _disposed = false;

  void put(String asset, Uint8List bytes) {
    _bytes[asset] = bytes;
    final old = _states.remove(asset);
    _decoding.remove(asset);
    if (old is AssetImageReady) old.image.dispose();
    if (old != null) notifyListeners();
  }

  void putImage(String asset, ui.Image image) {
    final old = _states[asset];
    if (old is AssetImageReady) old.image.dispose();
    _states[asset] = AssetImageReady(image);
    notifyListeners();
  }

  @override
  AssetImageState stateOf(String asset) {
    final known = _states[asset];
    if (known != null) return known;
    if (!_bytes.containsKey(asset)) return AssetImageStates.missing;
    _decode(asset);
    return _states[asset] ?? AssetImageStates.loading;
  }

  @override
  Future<void> preload(Iterable<String> assets) async {
    final pending = <Future<void>>[];
    for (final a in assets) {
      if (stateOf(a) is AssetImageLoading) pending.add(_decoding[a]!);
    }
    await Future.wait(pending);
  }

  Future<void> _decode(String asset) => _decoding.putIfAbsent(asset, () async {
    final bytes = _bytes[asset]!;
    AssetImageState result;
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      codec.dispose();
      result = AssetImageReady(frame.image);
    } on Object {
      result = AssetImageStates.missing;
    }
    if (_disposed || !identical(_bytes[asset], bytes)) {
      if (result is AssetImageReady) result.image.dispose();
      return;
    }
    _states[asset] = result;
    notifyListeners();
  });

  @override
  void dispose() {
    _disposed = true;
    for (final s in _states.values) {
      if (s is AssetImageReady) s.image.dispose();
    }
    _states.clear();
    super.dispose();
  }
}
