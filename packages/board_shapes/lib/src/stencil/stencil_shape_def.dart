library;

import 'package:board_core/board_core.dart';

import '../dsl/ports.dart';
import '../dsl/shape_defs.dart' show IconShapeDef;
import 'stencil_art.dart';

const double stencilArtSide = 64;

const double stencilLabelHeight = 24;

final class StencilShapeDef extends ShapeDef {
  StencilShapeDef({
    required this.id,
    required this.name,
    required this.viewWidth,
    required this.viewHeight,
    required List<StencilArtLayer> Function() loadArt,
    this.category,
    this.keywords = const [],
    this.hasText = true,
    this.legacy = false,
    double? defaultWidth,
    double? defaultHeight,
  }) : library = id.substring(0, id.indexOf('.')),
       _loadArt = loadArt,
       defaultWidth = _positive(defaultWidth) ?? _fit(viewWidth, viewHeight).w,
       defaultHeight =
           _positive(defaultHeight) ??
           _fit(viewWidth, viewHeight).h + (hasText ? stencilLabelHeight : 0);

  StencilShapeDef.fromLayers({
    required String id,
    required String name,
    required double viewWidth,
    required double viewHeight,
    required List<StencilArtLayer> layers,
    String? category,
    List<String> keywords = const [],
    bool hasText = true,
    bool legacy = false,
    double? defaultWidth,
    double? defaultHeight,
  }) : this(
         id: id,
         name: name,
         viewWidth: viewWidth,
         viewHeight: viewHeight,
         loadArt: () => layers,
         category: category,
         keywords: keywords,
         hasText: hasText,
         legacy: legacy,
         defaultWidth: defaultWidth,
         defaultHeight: defaultHeight,
       );

  @override
  final String id;

  @override
  final String library;

  @override
  final String name;

  @override
  final String? category;

  @override
  final List<String> keywords;

  @override
  final bool hasText;

  @override
  final double defaultWidth;

  @override
  final double defaultHeight;

  final double viewWidth;

  final double viewHeight;

  final bool legacy;

  final List<StencilArtLayer> Function() _loadArt;
  List<StencilArtLayer>? _art;
  Rect2? _artBounds;

  @override
  bool get lockAspect => true;

  @override
  StyleRole get styleRole => StyleRole.artwork;

  @override
  Map<String, Object?> get initialProps =>
      hasText ? IconShapeDef.iconLabelProps : const {};

  List<StencilArtLayer> get art {
    final cached = _art;
    if (cached != null) return cached;
    List<StencilArtLayer> loaded;
    try {
      loaded = _loadArt();
    } catch (_) {
      loaded = const [];
    }
    return _art = loaded;
  }

  bool get isArtLoaded => _art != null;

  Rect2 get artBounds {
    final cached = _artBounds;
    if (cached != null) return cached;
    Rect2? r;
    for (final l in art) {
      var b = l.path.bounds;
      if (l.stroke != null && l.strokeWidth > 0) {
        b = b.inflate(l.strokeWidth / 2);
      }
      r = r == null ? b : r.union(b);
    }
    final view = Rect2.fromLTWH(0, 0, viewWidth, viewHeight);
    final bounds = r == null ? view : (r.intersection(view) ?? view);
    return _artBounds = bounds;
  }

  ({double s, double dx, double dy, double labelTop}) layout(
    double w,
    double h,
  ) {
    final band = hasText ? stencilLabelHeight / defaultHeight : 0.0;
    final areaH = h * (1 - band);
    final sw = viewWidth > 0 ? w / viewWidth : 0.0;
    final sh = viewHeight > 0 ? areaH / viewHeight : 0.0;
    final s = sw < sh ? sw : sh;
    return (
      s: s,
      dx: (w - viewWidth * s) / 2,
      dy: (areaH - viewHeight * s) / 2,
      labelTop: areaH,
    );
  }

  @override
  ShapeGeometry build(ShapeBuildContext context) {
    final w = context.w < 0 ? 0.0 : context.w;
    final h = context.h < 0 ? 0.0 : context.h;
    final l = layout(w, h);
    final b = artBounds;
    final box = Rect2.fromLTRB(
      l.dx + b.left * l.s,
      l.dy + b.top * l.s,
      l.dx + b.right * l.s,
      l.dy + b.bottom * l.s,
    );
    return ShapeGeometry(
      outline: PathData.rect(box),
      details: [for (final layer in art) layer.placed(l.s, l.dx, l.dy)],
      textBox: hasText
          ? Rect2.fromLTRB(0, l.labelTop, w, h)
          : Rect2.fromLTRB(0, 0, w, h),
      ports: rectPorts(box, w, h),
      outlinePaint: OutlinePaint.none,
    );
  }

  @override
  String toString() => 'StencilShapeDef($id)';
}

double? _positive(double? v) => v != null && v.isFinite && v > 0 ? v : null;

({double w, double h}) _fit(double vw, double vh) {
  if (!(vw > 0) || !(vh > 0) || !vw.isFinite || !vh.isFinite) {
    return (w: stencilArtSide, h: stencilArtSide);
  }
  return vw >= vh
      ? (w: stencilArtSide, h: stencilArtSide * vh / vw)
      : (w: stencilArtSide * vw / vh, h: stencilArtSide);
}
