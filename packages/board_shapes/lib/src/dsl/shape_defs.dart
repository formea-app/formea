library;

import 'package:board_core/board_core.dart';

import 'ports.dart';
import 'svg.dart';

const double unitSide = 100;

const Rect2 unitBox = Rect2.fromLTRB(0, 0, unitSide, unitSide);

const double iconLabelHeight = 28;

abstract base class DslShapeDef extends ShapeDef {
  DslShapeDef({
    required this.id,
    required this.name,
    this.keywords = const [],
    this.category,
    this.defaultWidth = 120,
    this.defaultHeight = 80,
    this.minWidth = 8,
    this.minHeight = 8,
    this.lockAspect = false,
    this.hasText = true,
    this.isContainer = false,
    this.styleRole = StyleRole.surface,
    this.initialProps = const {},
    this.params = const [],
    this.sectionStyles = const [],
  }) : library = id.substring(0, id.indexOf('.'));

  @override
  final String id;

  @override
  final String library;

  @override
  final String name;

  @override
  final List<String> keywords;

  @override
  final String? category;

  @override
  final double defaultWidth;

  @override
  final double defaultHeight;

  @override
  final double minWidth;

  @override
  final double minHeight;

  @override
  final bool lockAspect;

  @override
  final bool hasText;

  @override
  final bool isContainer;

  @override
  final StyleRole styleRole;

  @override
  final Map<String, Object?> initialProps;

  @override
  final List<ShapeParam> params;

  @override
  final List<SectionStyle> sectionStyles;

  @override
  String toString() => 'ShapeDef($id)';
}

final class UnitDetail {
  UnitDetail(String svg, this.paint) : path = parseUnitSvg(svg);

  UnitDetail.stroke(String svg) : this(svg, DetailPaint.stroke);

  UnitDetail.body(String svg) : this(svg, DetailPaint.fillAndStroke);

  UnitDetail.solid(String svg) : this(svg, DetailPaint.strokeFill);

  UnitDetail.fill(String svg) : this(svg, DetailPaint.fill);

  const UnitDetail.path(this.path, this.paint);

  final PathData path;

  final DetailPaint paint;

  ShapeDetail transformed(Affine2 m) => ShapeDetail(path.transformed(m), paint);
}

final class UnitShapeDef extends DslShapeDef {
  UnitShapeDef({
    required super.id,
    required super.name,
    required String outline,
    List<UnitDetail> details = const [],
    Rect2 textBox = unitBox,
    List<ShapePort> extraPorts = const [],
    this.outlinePaint = OutlinePaint.fillAndStroke,
    super.keywords,
    super.category,
    super.defaultWidth,
    super.defaultHeight,
    super.minWidth,
    super.minHeight,
    super.lockAspect,
    super.hasText,
    super.isContainer,
    super.styleRole,
    super.initialProps,
    super.sectionStyles,
  }) : _outline = parseUnitSvg(outline),
       _details = List.unmodifiable(details),
       _textBox = textBox,
       _extraPorts = extraPorts;

  final PathData _outline;
  final List<UnitDetail> _details;
  final Rect2 _textBox;
  final List<ShapePort> _extraPorts;

  final OutlinePaint outlinePaint;

  late final List<ShapePort> ports = List.unmodifiable([
    ...unitPorts(_outline),
    ..._extraPorts,
  ]);

  @override
  ShapeGeometry build(ShapeBuildContext c) {
    final m = unitToBox(c.w, c.h);
    return ShapeGeometry(
      outline: _outline.transformed(m),
      details: [for (final d in _details) d.transformed(m)],
      textBox: unitRectToBox(_textBox, c.w, c.h),
      ports: ports,
      outlinePaint: outlinePaint,
    );
  }
}

Affine2 unitToBox(double w, double h) =>
    Affine2.scale(w / unitSide, h / unitSide);

Rect2 unitRectToBox(Rect2 r, double w, double h) {
  final sx = w / unitSide, sy = h / unitSide;
  return Rect2.fromLTRB(r.left * sx, r.top * sy, r.right * sx, r.bottom * sy);
}

List<ShapePort> unitPorts(PathData unitOutline) => pathPorts(
  unitOutline.transformed(Affine2.scale(unitSide, unitSide)),
  unitSide * unitSide,
  unitSide * unitSide,
);

PathData fitPath(PathData path, Rect2 target) {
  final b = path.bounds;
  final sx = b.width > 0 ? target.width / b.width : 1.0;
  final sy = b.height > 0 ? target.height / b.height : 1.0;
  return path.transformed(
    Affine2(sx, 0, 0, sy, target.left - b.left * sx, target.top - b.top * sy),
  );
}

final class CustomShapeDef extends DslShapeDef {
  CustomShapeDef({
    required super.id,
    required super.name,
    required ShapeGeometry Function(ShapeBuildContext c) builder,
    super.keywords,
    super.category,
    super.defaultWidth,
    super.defaultHeight,
    super.minWidth,
    super.minHeight,
    super.lockAspect,
    super.hasText,
    super.isContainer,
    super.styleRole,
    super.initialProps,
    super.params,
    super.sectionStyles,
    this.carries = const {},
  }) : _builder = builder;

  final ShapeGeometry Function(ShapeBuildContext c) _builder;

  @override
  final Set<String> carries;

  @override
  ShapeGeometry build(ShapeBuildContext c) => _builder(c);
}

final class IconShapeDef extends DslShapeDef {
  IconShapeDef({
    required super.id,
    required super.name,
    required List<UnitDetail> art,
    this.frameWidth = unitSide,
    this.frameHeight = unitSide,
    double labelHeight = iconLabelHeight,
    super.keywords,
    super.category,
    super.defaultWidth = 80,
    super.defaultHeight = 64 + iconLabelHeight,
    super.minWidth,
    super.minHeight,
    super.lockAspect = true,
    super.styleRole = StyleRole.icon,
    Map<String, Object?>? initialProps,
  }) : _art = List.unmodifiable(art),
       _labelFraction = labelHeight / defaultHeight,
       _artBounds = _boundsOf(art),
       super(initialProps: initialProps ?? iconLabelProps);

  static final Map<String, Object?> iconLabelProps = Map.unmodifiable({
    K.tVAlign: VAlign.top.id,
    K.tPad: 2,
  });

  final double frameWidth;

  final double frameHeight;

  final List<UnitDetail> _art;
  final double _labelFraction;
  final Rect2 _artBounds;

  static Rect2 _boundsOf(List<UnitDetail> art) {
    var r = art.first.path.bounds;
    for (final d in art.skip(1)) {
      r = r.union(d.path.bounds);
    }
    return r;
  }

  ({double s, double dx, double dy, double labelTop}) layout(
    double w,
    double h,
  ) {
    final areaH = h * (1 - _labelFraction);
    final sw = w / frameWidth, sh = areaH / frameHeight;
    final s = sw < sh ? sw : sh;
    return (
      s: s,
      dx: (w - frameWidth * s) / 2,
      dy: (areaH - frameHeight * s) / 2,
      labelTop: areaH,
    );
  }

  @override
  ShapeGeometry build(ShapeBuildContext c) {
    final w = c.w, h = c.h;
    final l = layout(w, h);
    final m = Affine2(l.s, 0, 0, l.s, l.dx, l.dy);
    final b = _artBounds;
    final art = Rect2.fromLTRB(
      l.dx + b.left * l.s,
      l.dy + b.top * l.s,
      l.dx + b.right * l.s,
      l.dy + b.bottom * l.s,
    );
    return ShapeGeometry(
      outline: PathData.rect(art),
      details: [for (final d in _art) d.transformed(m)],
      textBox: Rect2.fromLTRB(0, l.labelTop, w, h),
      ports: rectPorts(art, w, h),
      outlinePaint: OutlinePaint.none,
    );
  }
}
