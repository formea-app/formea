part of 'scene_geometry.dart';

final class _Entry {
  _Entry(this.node);

  Node node;

  bool ownDone = false;
  Rect2? ownFrame;
  Rect2? ownBounds;
  Affine2? inverse;
  PathData? pageOutline;
  List<Vec2>? inkPoints;
  double inkHalfWidth = 0;
  PathData? inkCentreLine;

  ConnectorRoute? route;
  List<ConnectorLabel>? labels;

  bool subtreeDone = false;
  Rect2? subtreeBounds;
  Rect2? subtreeFrame;
}

final class _GeometryCache {
  _GeometryCache(
    this.def,
    this.w,
    this.h,
    this.rawParams,
    this.params,
    this.geometry,
  );

  final ShapeDef def;
  final double w;
  final double h;

  final Object? rawParams;
  final Map<String, double> params;
  final ShapeGeometry geometry;

  bool matches(ShapeDef d, ShapeNode node, double w, double h) {
    if (!identical(d, def) || w != this.w || h != this.h) return false;
    if (identical(rawParams, node.props[K.params])) return true;
    return _sameParams(params, d.resolveParams(node.params));
  }

  static bool _sameParams(Map<String, double> a, Map<String, double> b) {
    if (a.length != b.length) return false;
    for (final e in a.entries) {
      if (b[e.key] != e.value) return false;
    }
    return true;
  }
}

final class _TextCache {
  _TextCache(ShapeNode node, this.def, this.geometry, this.layout)
    : rawText = node.props[K.text],
      text = node.text,
      style = node.textStyle,
      align = node.textAlign,
      vAlign = node.textVAlign,
      padding = node.textPadding,
      fit = node.textFit,
      fitMax = node.textFitMax,
      flipH = node.flipH,
      flipV = node.flipV;

  final ShapeDef def;
  final ShapeGeometry geometry;
  final ShapeTextLayout? layout;
  final Object? rawText;
  final RichText text;
  final TextStyleSpec style;
  final HAlign align;
  final VAlign vAlign;
  final double padding;
  final TextFit fit;
  final double? fitMax;

  final bool flipH;
  final bool flipV;

  bool matches(ShapeNode node, ShapeDef d, ShapeGeometry g) =>
      identical(d, def) &&
      identical(g, geometry) &&
      (identical(rawText, node.props[K.text]) || text == node.text) &&
      style == node.textStyle &&
      align == node.textAlign &&
      vAlign == node.textVAlign &&
      padding == node.textPadding &&
      fit == node.textFit &&
      fitMax == node.textFitMax &&
      flipH == node.flipH &&
      flipV == node.flipV;
}

extension on SceneGeometry {
  _Entry _entry(Node n) {
    final e = _entries[n.id];
    if (e == null) return _entries[n.id] = _Entry(n);
    e.node = n;
    return e;
  }

  ShapeGeometry _shapeGeometry(ShapeNode node) {
    final def = shapes.resolve(node.shape);
    final w = math.max(0.0, node.w);
    final h = math.max(0.0, node.h);
    final cached = _geometryCache[node.id];
    if (cached != null && cached.matches(def, node, w, h)) {
      return cached.geometry;
    }
    final params = def.resolveParams(node.params);
    final geometry = def.build(ShapeBuildContext(w, h, params));
    _geometryCache[node.id] = _GeometryCache(
      def,
      w,
      h,
      node.props[K.params],
      params,
      geometry,
    );
    return geometry;
  }

  ShapeTextLayout? _textLayout(ShapeNode node) {
    final def = shapes.resolve(node.shape);
    final geometry = _shapeGeometry(node);
    final cached = _textCache[node.id];
    if (cached != null && cached.matches(node, def, geometry)) {
      return cached.layout;
    }
    final layout = layoutShapeText(
      node: node,
      def: def,
      geometry: geometry,
      measurer: textMeasurer,
    );
    _textCache[node.id] = _TextCache(node, def, geometry, layout);
    return layout;
  }
}
