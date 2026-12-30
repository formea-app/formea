library;

import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';

import '../render/art_paint.dart';

final class ArtPictureCache {
  ArtPictureCache({this.capacity = 96});

  static final ArtPictureCache shared = ArtPictureCache();

  final int capacity;

  final Map<String, ui.Picture> _pictures = <String, ui.Picture>{};

  int get length => _pictures.length;

  ui.Picture obtain(String key, List<ShapeDetail> Function() build) {
    final hit = _pictures.remove(key);
    if (hit != null) return _pictures[key] = hit;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    for (final detail in build()) {
      paintArtDetail(canvas, detail);
    }
    final picture = _pictures[key] = recorder.endRecording();
    while (_pictures.length > capacity) {
      _pictures.remove(_pictures.keys.first)!.dispose();
    }
    return picture;
  }

  void clear() {
    for (final p in _pictures.values) {
      p.dispose();
    }
    _pictures.clear();
  }
}
