library;

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

abstract interface class PageBackdrops implements Listenable {
  ui.Image? imageFor(String assetId, int page, double widthPx);

  Future<ui.Image?> load(String assetId, int page, double widthPx);
}
