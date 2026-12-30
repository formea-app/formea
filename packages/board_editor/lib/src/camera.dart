library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

final class Camera {
  const Camera({this.origin = Vec2.zero, this.zoom = 1});

  final Vec2 origin;

  final double zoom;

  static const double minZoom = 0.02;

  static const double maxZoom = 64;

  static double clampZoom(double z) {
    if (!z.isFinite || z <= 0) return 1;
    return z.clamp(minZoom, maxZoom).toDouble();
  }

  Vec2 toPage(Vec2 screen) =>
      Vec2(origin.x + screen.x / zoom, origin.y + screen.y / zoom);

  Vec2 toScreen(Vec2 page) =>
      Vec2((page.x - origin.x) * zoom, (page.y - origin.y) * zoom);

  Rect2 visibleRect(Vec2 viewportSize) => Rect2.fromLTWH(
    origin.x,
    origin.y,
    viewportSize.x / zoom,
    viewportSize.y / zoom,
  );

  Camera panBy(Vec2 screenDelta) => Camera(
    origin: Vec2(
      origin.x - screenDelta.x / zoom,
      origin.y - screenDelta.y / zoom,
    ),
    zoom: zoom,
  );

  Camera zoomAbout(Vec2 screenFocus, double newZoom) {
    final z = clampZoom(newZoom);
    final anchor = toPage(screenFocus);
    return Camera(
      origin: Vec2(anchor.x - screenFocus.x / z, anchor.y - screenFocus.y / z),
      zoom: z,
    );
  }

  static Camera fit(
    Rect2 pageRect,
    Vec2 viewportSize, {
    double padding = 48,
    double maxZoom = 1,
  }) {
    final vw = math.max(1.0, viewportSize.x - 2 * padding);
    final vh = math.max(1.0, viewportSize.y - 2 * padding);
    final w = math.max(pageRect.width, 1e-9);
    final h = math.max(pageRect.height, 1e-9);
    final z = clampZoom(math.min(math.min(vw / w, vh / h), maxZoom));
    final c = pageRect.center;
    return Camera(
      origin: Vec2(c.x - viewportSize.x / 2 / z, c.y - viewportSize.y / 2 / z),
      zoom: z,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Camera && other.origin == origin && other.zoom == zoom;

  @override
  int get hashCode => Object.hash(origin, zoom);

  @override
  String toString() => 'Camera(origin: $origin, zoom: $zoom)';
}
