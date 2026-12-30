library;

import 'package:board_core/board_core.dart';

import 'builders.dart' show clampTo;
import 'ports.dart';
import 'shape_defs.dart';
import 'svg.dart';

final class SymbolTerminal {
  const SymbolTerminal(this.id, this.x, this.y, this.direction);

  final String id;

  final double x, y;

  final Vec2 direction;
}

SymbolTerminal westTerminal(String id, double x, double y) =>
    SymbolTerminal(id, x, y, dirW);

SymbolTerminal eastTerminal(String id, double x, double y) =>
    SymbolTerminal(id, x, y, dirE);

SymbolTerminal northTerminal(String id, double x, double y) =>
    SymbolTerminal(id, x, y, dirN);

SymbolTerminal southTerminal(String id, double x, double y) =>
    SymbolTerminal(id, x, y, dirS);

final class SymbolShapeDef extends DslShapeDef {
  factory SymbolShapeDef({
    required String id,
    required String name,
    required List<UnitDetail> art,
    List<SymbolTerminal> terminals = const [],
    Map<String, String> anchors = const {},
    String? outlineSvg,
    Rect2? textRect,
    double labelHeight = symbolLabelHeight,
    double? defaultWidth,
    double? defaultHeight,
    List<String> keywords = const [],
    String? category,
    double minWidth = 8,
    double minHeight = 8,
    bool lockAspect = true,
    StyleRole styleRole = StyleRole.outline,
    bool isContainer = false,
    Map<String, Object?>? initialProps,
    List<SectionStyle> sectionStyles = const [],
    bool isWired = false,
  }) {
    assert(
      anchors.keys.every(const {'n', 'e', 's', 'w'}.contains) &&
          anchors.values.every((t) => terminals.any((s) => s.id == t)),
      'An anchor moves n, e, s or w onto a terminal of the symbol',
    );
    final bounds = _boundsOf(art);
    final band = textRect != null ? 0.0 : labelHeight;
    final dh = defaultHeight ?? bounds.height + band;
    return SymbolShapeDef._(
      id: id,
      name: name,
      art: List.unmodifiable(art),
      bounds: bounds,
      terminals: List.unmodifiable(terminals),
      outline: outlineSvg == null ? null : parseUnitSvg(outlineSvg),
      anchors: [
        for (final id in const ['n', 'e', 's', 'w'])
          terminals.indexWhere((t) => t.id == anchors[id]),
      ],
      textRect: textRect,
      labelFraction: dh > 0 ? band / dh : 0,
      defaultWidth: defaultWidth ?? bounds.width,
      defaultHeight: dh,
      hasText: textRect != null || band > 0,
      keywords: keywords,
      category: category,
      minWidth: minWidth,
      minHeight: minHeight,
      lockAspect: lockAspect,
      styleRole: styleRole,
      isContainer: isContainer,
      initialProps:
          initialProps ??
          (textRect == null ? IconShapeDef.iconLabelProps : const {}),
      sectionStyles: sectionStyles,
      isWired: isWired,
    );
  }

  SymbolShapeDef._({
    required List<UnitDetail> art,
    required Rect2 bounds,
    required List<SymbolTerminal> terminals,
    required PathData? outline,
    required List<int> anchors,
    required Rect2? textRect,
    required double labelFraction,
    required super.id,
    required super.name,
    required super.defaultWidth,
    required super.defaultHeight,
    required super.hasText,
    required super.keywords,
    required super.category,
    required super.minWidth,
    required super.minHeight,
    required super.lockAspect,
    required super.styleRole,
    required super.isContainer,
    required super.initialProps,
    required super.sectionStyles,
    required this.isWired,
  }) : _art = art,
       _bounds = bounds,
       _terminals = terminals,
       _outline = outline,
       _anchors = anchors,
       _textRect = textRect,
       _labelFraction = labelFraction;

  static const double symbolLabelHeight = 20;

  @override
  final bool isWired;

  final List<UnitDetail> _art;
  final Rect2 _bounds;
  final List<SymbolTerminal> _terminals;

  final PathData? _outline;

  final List<int> _anchors;
  final Rect2? _textRect;
  final double _labelFraction;

  List<SymbolTerminal> get terminals => _terminals;

  static Rect2 _boundsOf(List<UnitDetail> art) {
    var r = art.first.path.bounds;
    for (final d in art.skip(1)) {
      r = r.union(d.path.bounds);
    }
    return r;
  }

  @override
  ShapeGeometry build(ShapeBuildContext c) {
    final w = c.w, h = c.h, b = _bounds;
    final areaH = h * (1 - clampTo(_labelFraction, 0, 1));
    final sw = b.width > 0 ? w / b.width : double.infinity;
    final sh = b.height > 0 ? areaH / b.height : double.infinity;
    var s = sw < sh ? sw : sh;
    if (!s.isFinite) s = 0;
    final dx = (w - b.width * s) / 2 - b.left * s;
    final dy = (areaH - b.height * s) / 2 - b.top * s;
    final m = Affine2(s, 0, 0, s, dx, dy);
    Rect2 map(Rect2 r) => Rect2.fromLTRB(
      clampTo(dx + r.left * s, 0, w),
      clampTo(dy + r.top * s, 0, h),
      clampTo(dx + r.right * s, 0, w),
      clampTo(dy + r.bottom * s, 0, h),
    );
    final art = map(b);
    final text = _textRect;
    ShapePort terminal(String id, SymbolTerminal t) => ShapePort(
      id,
      normalized(clampTo(dx + t.x * s, 0, w), w),
      normalized(clampTo(dy + t.y * s, 0, h), h),
      t.direction,
    );
    final standard = rectPorts(art, w, h);
    return ShapeGeometry(
      outline: _outline?.transformed(m) ?? PathData.rect(art),
      details: [for (final d in _art) d.transformed(m)],
      textBox: text != null ? map(text) : Rect2.fromLTRB(0, areaH, w, h),
      ports: [
        for (var i = 0; i < 4; i++)
          _anchors[i] < 0
              ? standard[i]
              : terminal(standard[i].id, _terminals[_anchors[i]]),
        for (final t in _terminals) terminal(t.id, t),
      ],
      outlinePaint: OutlinePaint.none,
    );
  }
}
