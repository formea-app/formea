part of '../node.dart';

final class ShapeNode extends Node with BoxedNode {
  ShapeNode(super.id, super.props) : super._();

  static const String defaultShape = 'basic.rect';

  @override
  String get kind => NodeKind.shape;

  late final String shape = switch (props.string(K.shape)) {
    final String s when s.isNotEmpty => s,
    _ => defaultShape,
  };

  late final Map<String, double> params = _decodeParams(props.map(K.params));

  late final Fill fill = Fill.fromJson(props[K.fill]);

  late final StrokeSpec stroke = StrokeSpec.fromProps(props);

  late final bool shadow = props.flag(K.shadow) ?? false;

  late final RichText text = RichText.fromJson(props[K.text]);

  late final TextStyleSpec textStyle = TextStyleSpec.fromProps(props);

  late final HAlign textAlign = HAlign.fromId(props[K.tAlign]);

  late final VAlign textVAlign = VAlign.fromId(props[K.tVAlign]);

  late final double textPadding = () {
    final v = _real(props, K.tPad, 8);
    return v >= 0 ? v : 8.0;
  }();

  late final TextFit textFit = TextFit.fromId(props[K.tFit]);

  late final double? textFitMax = () {
    final v = props[K.tFitMax];
    if (textFit != TextFit.shrink || v is! num || !v.isFinite) return null;
    return v > textStyle.fontSize ? v.toDouble() : null;
  }();

  late final bool isDrawn = props.flag(K.drawn) ?? false;

  static Map<String, Object?> createProps({
    NodeId? parent,
    String? order,
    String? name,
    bool locked = false,
    bool hidden = false,
    String? link,
    Map<String, String>? data,
    double x = 0,
    double y = 0,
    double w = 100,
    double h = 100,
    double rotation = 0,
    bool flipH = false,
    bool flipV = false,
    double opacity = 1,
    String shape = defaultShape,
    Map<String, double>? params,
    Fill fill = const NoFill(),
    StrokeSpec stroke = StrokeSpec.defaults,
    bool shadow = false,
    RichText text = RichText.empty,
    TextStyleSpec textStyle = const TextStyleSpec(),
    HAlign textAlign = HAlign.center,
    VAlign textVAlign = VAlign.middle,
    double textPadding = 8,
    TextFit textFit = TextFit.none,
  }) {
    final out = <String, Object?>{};
    _putCommon(
      out,
      parent: parent,
      order: order,
      name: name,
      locked: locked,
      hidden: hidden,
      link: link,
      data: data,
    );
    _putBox(
      out,
      x: x,
      y: y,
      w: w,
      h: h,
      rotation: rotation,
      flipH: flipH,
      flipV: flipV,
      opacity: opacity,
    );
    if (shape != defaultShape) out[K.shape] = shape;
    if (params != null && params.isNotEmpty) {
      out[K.params] = {for (final e in params.entries) e.key: jsonNum(e.value)};
    }
    if (fill is! NoFill) out[K.fill] = fill.toJson();
    out.addAll(stroke.toProps(omitDefaults: true));
    if (shadow) out[K.shadow] = true;
    if (!text.isEmpty) out[K.text] = text.toJson();
    out.addAll(textStyle.toProps(omitDefaults: true));
    if (textAlign != HAlign.center) out[K.tAlign] = textAlign.id;
    if (textVAlign != VAlign.middle) out[K.tVAlign] = textVAlign.id;
    if (textPadding != 8) out[K.tPad] = jsonNum(textPadding);
    if (textFit != TextFit.none) out[K.tFit] = textFit.id;
    return out;
  }
}

Map<String, double> _decodeParams(Map<String, Object?>? raw) {
  if (raw == null || raw.isEmpty) return const {};
  return Map.unmodifiable({
    for (final e in raw.entries)
      if (e.value case final num v when v.isFinite) e.key: v.toDouble(),
  });
}
