library;

import 'package:board_core/board_core.dart';

import 'asset_images.dart';
import 'text_layout.dart';

enum PaintDetail { full, noText }

final class PaintContext {
  const PaintContext({
    this.background = ColorValue.white,
    this.detail = PaintDetail.full,
    this.images,
    this.text,
    this.shadows = true,
  });

  final ColorValue background;

  final PaintDetail detail;

  final AssetImages? images;

  final FlutterTextMeasurer? text;

  final bool shadows;

  PaintContext copyWith({
    ColorValue? background,
    PaintDetail? detail,
    AssetImages? images,
    FlutterTextMeasurer? text,
    bool? shadows,
  }) => PaintContext(
    background: background ?? this.background,
    detail: detail ?? this.detail,
    images: images ?? this.images,
    text: text ?? this.text,
    shadows: shadows ?? this.shadows,
  );

  FlutterTextMeasurer measurerFor(SceneGeometry scene) {
    final own = text;
    if (own != null) return own;
    final m = scene.textMeasurer;
    if (m is FlutterTextMeasurer) return m;
    return _fallback ??= FlutterTextMeasurer();
  }

  static FlutterTextMeasurer? _fallback;
}
