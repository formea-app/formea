library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import '../camera.dart';
import 'page_strip.dart';

const double stripMarginPx = 16;

const double stripMaxZoom = 16;

const double readingMaxZoom = 1.6;

const double _restTolerancePx = 0.01;

final class StripInsets {
  const StripInsets({this.top = 0, this.bottom = 0});

  static const StripInsets zero = StripInsets();

  final double top;

  final double bottom;

  StripInsets get sanitized {
    double px(double v) => v.isFinite && v > 0 ? v : 0.0;
    final t = px(top), b = px(bottom);
    return t == top && b == bottom ? this : StripInsets(top: t, bottom: b);
  }

  @override
  bool operator ==(Object other) =>
      other is StripInsets && other.top == top && other.bottom == bottom;

  @override
  int get hashCode => Object.hash(top, bottom);

  @override
  String toString() => 'StripInsets(top: $top, bottom: $bottom)';
}

double fitWidthZoom(double width, Vec2 viewport) {
  final room = math.max(1.0, viewport.x - 2 * stripMarginPx);
  return Camera.clampZoom(room / math.max(width, 1e-9));
}

double readingZoom(double width, Vec2 viewport) =>
    math.min(fitWidthZoom(width, viewport), readingMaxZoom);

double stripMinZoom(PageStrip strip, Vec2 viewport) => math.min(
  stripMaxZoom,
  math.max(Camera.minZoom, fitWidthZoom(strip.bounds.width, viewport) / 4),
);

Camera constrainStripCamera(
  Camera requested,
  PageStrip strip,
  Vec2 sheetOrigin,
  Vec2 viewport, {
  Camera? previous,
  StripInsets insets = StripInsets.zero,
}) {
  if (strip.isEmpty) return requested;
  var cam = requested;
  final lo = stripMinZoom(strip, viewport);
  final z = cam.zoom.clamp(lo, stripMaxZoom).toDouble();
  if (z != cam.zoom) {
    cam = cam.zoomAbout(_zoomFocus(previous, requested, viewport), z);
  }
  final zoom = cam.zoom;
  final w = viewport.x / zoom;
  final h = viewport.y / zoom;
  final m = stripMarginPx / zoom;
  final mTop = (stripMarginPx + insets.top) / zoom;
  final mBottom = (stripMarginPx + insets.bottom) / zoom;
  final room = h - (insets.top + insets.bottom) / zoom;
  final sheets = strip.bounds;
  final top = sheets.top;
  final bottom = strip.addZone.bottom;
  var x = cam.origin.x + sheetOrigin.x;
  var y = cam.origin.y + sheetOrigin.y;
  x = sheets.width <= w
      ? sheets.center.x - w / 2
      : x.clamp(sheets.left - m, sheets.right + m - w).toDouble();
  y = bottom - top <= room
      ? (top + bottom) / 2 - room / 2 - insets.top / zoom
      : y.clamp(top - mTop, bottom + mBottom - h).toDouble();
  return Camera(origin: Vec2(x, y) - sheetOrigin, zoom: zoom);
}

Camera sheetTopCamera(
  Vec2 paper,
  Vec2 viewport,
  double zoom, {
  double? originX,
  StripInsets insets = StripInsets.zero,
}) => Camera(
  origin: Vec2(
    originX ?? paper.x / 2 - viewport.x / zoom / 2,
    -(stripMarginPx + insets.top) / zoom,
  ),
  zoom: zoom,
);

Camera reinsetStripCamera(
  Camera camera,
  PageStrip strip,
  Vec2 sheetOrigin,
  Vec2 viewport, {
  required StripInsets from,
  required StripInsets to,
}) {
  if (strip.isEmpty) return camera;
  final z = camera.zoom;
  final y = camera.origin.y + sheetOrigin.y;
  bool restsUnder(double top) =>
      ((top - y) * z - (stripMarginPx + from.top)).abs() < _restTolerancePx;
  var cam = camera;
  if (restsUnder(strip.bounds.top) || restsUnder(sheetOrigin.y)) {
    cam = Camera(
      origin: Vec2(cam.origin.x, cam.origin.y - (to.top - from.top) / z),
      zoom: z,
    );
  }
  return constrainStripCamera(cam, strip, sheetOrigin, viewport, insets: to);
}

Vec2 _zoomFocus(Camera? a, Camera b, Vec2 viewport) {
  final centre = viewport / 2;
  if (a == null || a.zoom == b.zoom) return centre;
  final k = 1 / a.zoom - 1 / b.zoom;
  final s = (b.origin - a.origin) / k;
  final inside =
      s.x.isFinite &&
      s.y.isFinite &&
      s.x >= -viewport.x &&
      s.x <= 2 * viewport.x &&
      s.y >= -viewport.y &&
      s.y <= 2 * viewport.y;
  return inside ? s : centre;
}
