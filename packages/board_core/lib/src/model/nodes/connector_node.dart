part of '../node.dart';

final class ConnectorNode extends Node {
  ConnectorNode(super.id, super.props) : super._();

  static const Endpoint defaultFrom = FreeEndpoint(Vec2.zero);

  static const Endpoint defaultTo = FreeEndpoint(Vec2(100, 0));

  @override
  String get kind => NodeKind.connector;

  late final Endpoint from = Endpoint.fromJson(
    props[K.from],
    fallback: defaultFrom,
  );

  late final Endpoint to = Endpoint.fromJson(props[K.to], fallback: defaultTo);

  late final RouteKind route = RouteKind.fromId(props[K.route]);

  late final List<Vec2> points = _decodePoints(props.list(K.points));

  late final Marker startMarker = Marker.fromId(props[K.startMarker]);

  late final Marker endMarker = Marker.fromId(
    props[K.endMarker],
    fallback: Marker.arrow,
  );

  late final StrokeSpec stroke = StrokeSpec.fromProps(props);

  late final RichText text = RichText.fromJson(props[K.text]);

  late final RichText textStart = RichText.fromJson(props[K.textStart]);

  late final RichText textEnd = RichText.fromJson(props[K.textEnd]);

  late final TextStyleSpec textStyle = TextStyleSpec.fromProps(
    props,
    defaultFontSize: TextStyleSpec.connectorFontSize,
  );

  late final double opacity = _real(props, K.opacity, 1).clamp(0.0, 1.0);

  late final double corner = switch (_real(props, K.corner, 0)) {
    final v when v > 0 => v,
    _ => 0.0,
  };

  late final bool isDrawn = props.flag(K.drawn) ?? false;

  late final Set<NodeId> boundNodes = Set<NodeId>.unmodifiable({
    if (from case BoundEndpoint(:final node)) node,
    if (to case BoundEndpoint(:final node)) node,
  });

  static Map<String, Object?> createProps({
    NodeId? parent,
    String? order,
    String? name,
    bool locked = false,
    bool hidden = false,
    String? link,
    Map<String, String>? data,
    Endpoint from = defaultFrom,
    Endpoint to = defaultTo,
    RouteKind route = RouteKind.straight,
    List<Vec2>? points,
    Marker startMarker = Marker.none,
    Marker endMarker = Marker.arrow,
    StrokeSpec stroke = StrokeSpec.defaults,
    RichText text = RichText.empty,
    RichText textStart = RichText.empty,
    RichText textEnd = RichText.empty,
    TextStyleSpec textStyle = const TextStyleSpec(
      fontSize: TextStyleSpec.connectorFontSize,
    ),
    double opacity = 1,
    double corner = 0,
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
    if (from != defaultFrom) out[K.from] = from.toJson();
    if (to != defaultTo) out[K.to] = to.toJson();
    if (route != RouteKind.straight) out[K.route] = route.id;
    if (points != null && points.isNotEmpty) {
      out[K.points] = [
        for (final p in points) [jsonNum(p.x), jsonNum(p.y)],
      ];
    }
    if (startMarker != Marker.none) out[K.startMarker] = startMarker.id;
    if (endMarker != Marker.arrow) out[K.endMarker] = endMarker.id;
    out.addAll(stroke.toProps(omitDefaults: true));
    if (!text.isEmpty) out[K.text] = text.toJson();
    if (!textStart.isEmpty) out[K.textStart] = textStart.toJson();
    if (!textEnd.isEmpty) out[K.textEnd] = textEnd.toJson();
    out.addAll(
      textStyle.toProps(
        omitDefaults: true,
        defaultFontSize: TextStyleSpec.connectorFontSize,
      ),
    );
    if (opacity != 1) out[K.opacity] = jsonNum(opacity);
    if (corner.isFinite && corner > 0) out[K.corner] = jsonNum(corner);
    return out;
  }
}

List<Vec2> _decodePoints(List<Object?>? raw) {
  if (raw == null || raw.isEmpty) return const [];
  return List.unmodifiable([
    for (final e in raw)
      if (e case [final num x, final num y] when x.isFinite && y.isFinite)
        Vec2(x.toDouble(), y.toDouble()),
  ]);
}
