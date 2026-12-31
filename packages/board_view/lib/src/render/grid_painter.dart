library;

import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'view_transform.dart';

final class GridPainter extends CustomPainter {
  GridPainter({
    required this.view,
    this.kind = GridKind.dots,
    this.spacing = 20,
    this.color = const ui.Color(0x26000000),
    this.majorColor = const ui.Color(0x40000000),
    this.devicePixelRatio = 1,
  }) : super(repaint: view);

  static const double minSpacingPixels = 8;

  static const double fadePixels = 4;

  static const double dotSize = 1.5;

  static const double lineWidth = 1;

  static const int majorEvery = 5;

  static const int maxPrimitives = 250000;

  static const int maxDotsPerCall = 1024;

  final ValueListenable<ViewTransform> view;

  final GridKind kind;

  final double spacing;

  final ui.Color color;

  final ui.Color majorColor;

  final double devicePixelRatio;

  Float32List _points = Float32List(0);
  Float32List _majorPoints = Float32List(0);

  @override
  void paint(ui.Canvas canvas, ui.Size size) {
    if (kind == GridKind.none || !(spacing > 0) || !spacing.isFinite) return;
    final v = view.value;
    var step = spacing;
    for (var i = 0; i < 64 && step * v.zoom < fadePixels; i++) {
      step *= 2;
    }
    final px = step * v.zoom;
    if (px < minSpacingPixels) {
      final t = ((px - fadePixels) / (minSpacingPixels - fadePixels)).clamp(
        0.0,
        1.0,
      );
      _level(canvas, size, v, step * 2, 1, skipEven: false);
      if (t > 0) _level(canvas, size, v, step, t, skipEven: true);
    } else {
      _level(canvas, size, v, step, 1, skipEven: false);
    }
  }

  void _level(
    ui.Canvas canvas,
    ui.Size size,
    ViewTransform v,
    double step,
    double alpha, {
    required bool skipEven,
  }) {
    final z = v.zoom;
    final x0 = (v.origin.x / step).ceil();
    final x1 = ((v.origin.x + size.width / z) / step).floor();
    final y0 = (v.origin.y / step).ceil();
    final y1 = ((v.origin.y + size.height / z) / step).floor();
    if (x1 < x0 || y1 < y0) return;
    final minor = color.withValues(alpha: color.a * alpha);
    final major = majorColor.withValues(alpha: majorColor.a * alpha);
    double sx(int i) => _snap((i * step - v.origin.x) * z, lineWidth);
    double sy(int j) => _snap((j * step - v.origin.y) * z, lineWidth);
    bool skip(int i) => skipEven && i.isEven;
    bool isMajor(int i) => i % majorEvery == 0;

    if (kind == GridKind.lines) {
      if ((x1 - x0) + (y1 - y0) > maxPrimitives) return;
      final normal = ui.Path();
      final strong = ui.Path();
      for (var i = x0; i <= x1; i++) {
        if (skip(i)) continue;
        final x = sx(i);
        (isMajor(i) ? strong : normal)
          ..moveTo(x, 0)
          ..lineTo(x, size.height);
      }
      for (var j = y0; j <= y1; j++) {
        if (skip(j)) continue;
        final y = sy(j);
        (isMajor(j) ? strong : normal)
          ..moveTo(0, y)
          ..lineTo(size.width, y);
      }
      final paint = ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = lineWidth;
      canvas
        ..drawPath(normal, paint..color = minor)
        ..drawPath(strong, paint..color = major);
      return;
    }

    final count = (x1 - x0 + 1) * (y1 - y0 + 1);
    if (count > maxPrimitives) return;
    if (_points.length < count * 2) _points = Float32List(count * 2);
    if (_majorPoints.length < count * 2) _majorPoints = Float32List(count * 2);
    var n = 0;
    var m = 0;
    for (var j = y0; j <= y1; j++) {
      final y = _snap((j * step - v.origin.y) * z, dotSize);
      for (var i = x0; i <= x1; i++) {
        if (skipEven && i.isEven && j.isEven) continue;
        final x = _snap((i * step - v.origin.x) * z, dotSize);
        if (isMajor(i) && isMajor(j)) {
          _majorPoints[m++] = x;
          _majorPoints[m++] = y;
        } else {
          _points[n++] = x;
          _points[n++] = y;
        }
      }
    }
    final paint = ui.Paint()
      ..strokeWidth = dotSize
      ..strokeCap = ui.StrokeCap.round;
    if (n > 0) {
      _drawDots(canvas, _points, n, paint..color = minor);
    }
    if (m > 0) {
      _drawDots(canvas, _majorPoints, m, paint..color = major);
    }
  }

  static void _drawDots(
    ui.Canvas canvas,
    Float32List points,
    int length,
    ui.Paint paint,
  ) {
    const batch = maxDotsPerCall * 2;
    for (var from = 0; from < length; from += batch) {
      canvas.drawRawPoints(
        ui.PointMode.points,
        Float32List.sublistView(
          points,
          from,
          from + batch < length ? from + batch : length,
        ),
        paint,
      );
    }
  }

  double _snap(double x, double width) {
    final dpr = devicePixelRatio > 0 ? devicePixelRatio : 1.0;
    final device = x * dpr;
    final odd = (width * dpr).round().isOdd;
    final snapped = odd ? device.floorToDouble() + 0.5 : device.roundToDouble();
    return snapped / dpr;
  }

  @override
  bool shouldRepaint(GridPainter oldDelegate) =>
      !identical(oldDelegate.view, view) ||
      oldDelegate.kind != kind ||
      oldDelegate.spacing != spacing ||
      oldDelegate.color != color ||
      oldDelegate.majorColor != majorColor ||
      oldDelegate.devicePixelRatio != devicePixelRatio;
}
