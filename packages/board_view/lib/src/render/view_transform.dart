library;

import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:flutter/foundation.dart';

@immutable
final class ViewTransform {
  const ViewTransform({this.origin = Vec2.zero, this.zoom = 1})
    : assert(zoom > 0, 'zoom must be positive');

  static const ViewTransform identity = ViewTransform();

  final Vec2 origin;

  final double zoom;

  Rect2 visibleRect(ui.Size size) =>
      Rect2.fromLTWH(origin.x, origin.y, size.width / zoom, size.height / zoom);

  ui.Offset toScreen(Vec2 p) =>
      ui.Offset((p.x - origin.x) * zoom, (p.y - origin.y) * zoom);

  Vec2 toPage(ui.Offset o) =>
      Vec2(origin.x + o.dx / zoom, origin.y + o.dy / zoom);

  ViewTransform zoomedAt(Vec2 focus, double newZoom) {
    final s = toScreen(focus);
    return ViewTransform(
      origin: Vec2(focus.x - s.dx / newZoom, focus.y - s.dy / newZoom),
      zoom: newZoom,
    );
  }

  ViewTransform pannedBy(ui.Offset screenDelta) => ViewTransform(
    origin: Vec2(
      origin.x - screenDelta.dx / zoom,
      origin.y - screenDelta.dy / zoom,
    ),
    zoom: zoom,
  );

  @override
  bool operator ==(Object other) =>
      other is ViewTransform && other.origin == origin && other.zoom == zoom;

  @override
  int get hashCode => Object.hash(origin, zoom);

  @override
  String toString() => 'ViewTransform(origin: $origin, zoom: $zoom)';
}
