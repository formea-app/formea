library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../render/convert.dart';
import '../render/view_transform.dart';
import 'board_view_theme.dart';

final class OverlayPainter extends CustomPainter {
  OverlayPainter({
    required this.controller,
    required this.view,
    required this.theme,
    super.repaint,
  });

  static const double selectionWidth = 1.5;

  static const double hairline = 1;

  static const double marqueeFillOpacity = 0.08;

  static const ui.Color pointerColor = ui.Color(0xFFF0323C);

  static const double pointerWidth = 7;

  static const double portDiameter = 8;

  static const double arrowDiameter = 22;

  static const double touchArrowDiameter = 28;

  static const List<double> matchDash = [4, 3];

  static const double guideTick = 3;

  static const List<double> previewDash = [6, 4];

  final EditorController controller;

  final ValueListenable<ViewTransform> view;

  final BoardViewTheme theme;

  final Expando<ui.Path> _paths = Expando<ui.Path>('overlay path');
  final ui.Paint _stroke = ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..isAntiAlias = true
    ..strokeJoin = ui.StrokeJoin.round
    ..strokeCap = ui.StrokeCap.round;
  final ui.Paint _fill = ui.Paint()..isAntiAlias = true;

  @override
  void paint(ui.Canvas canvas, ui.Size size) {
    final o = controller.overlay;
    final v = view.value;
    final px = 1 / v.zoom;
    canvas
      ..save()
      ..clipRect(ui.Offset.zero & size)
      ..scale(v.zoom)
      ..translate(-v.origin.x, -v.origin.y);

    final hover = o.hoverOutline;
    if (hover != null) {
      _strokePath(
        canvas,
        hover,
        theme.accent.withValues(alpha: 0.5),
        selectionWidth * px,
      );
    }
    for (final outline in o.selectionOutlines) {
      _strokePath(canvas, outline, theme.accent, selectionWidth * px);
    }
    final frame = o.frame;
    if (frame != null && o.selectionOutlines.length > 1) {
      _strokePath(canvas, frame.path, theme.accent, hairline * px);
    }
    final preview = o.connectorPreview;
    if (preview != null) _dashed(canvas, _path(preview.path), previewDash, px);
    final match = o.sizeMatch;
    if (match != null) {
      final target = controller.document.node(match.target);
      if (target != null) {
        _dashed(
          canvas,
          toUiPath(PathData.rect(controller.scene.frameOf(match.target))),
          matchDash,
          px,
        );
      }
    }
    for (final g in o.guides) {
      _guide(canvas, g, px);
    }
    final marquee = o.marquee;
    if (marquee != null) {
      final r = toUiRect(marquee);
      _fill.color = theme.accent.withValues(alpha: marqueeFillOpacity);
      canvas.drawRect(r, _fill);
      _stroke
        ..color = theme.accent
        ..strokeWidth = hairline * px;
      canvas.drawRect(r, _stroke);
    }
    if (o.loop.length > 1) _lasso(canvas, o.loop, px);
    final portSize = controller.portHintPx;
    for (final p in o.ports) {
      _port(canvas, p, portSize, px);
    }
    final handleSize = controller.handleSizePx;
    for (final h in o.handles) {
      _handle(canvas, h, handleSize, px);
    }
    final arrowSize = controller.touchDensity
        ? touchArrowDiameter
        : arrowDiameter;
    for (final a in o.quickArrows) {
      _arrow(canvas, a, arrowSize, px);
    }
    final grip = SelectTool.editGripCenter(controller);
    if (grip != null) {
      _editGrip(canvas, grip, SelectTool.editGripDiameter(controller), px);
    }
    final tip = o.penTip;
    if (tip != null) _penTip(canvas, tip, px);
    for (final trail in o.trails) {
      _trail(canvas, trail, px);
    }
    canvas.restore();
  }

  void _trail(ui.Canvas canvas, List<TrailPoint> trail, double px) {
    double width(double left) => pointerWidth * math.sqrt(left.clamp(0, 1));
    _fill.color = pointerColor;
    final end = trail.last;
    canvas.drawCircle(toUiOffset(end.at), width(end.left) / 2 * px, _fill);
    final line = ui.Paint()
      ..style = ui.PaintingStyle.stroke
      ..strokeCap = ui.StrokeCap.round
      ..color = pointerColor;
    for (var i = 1; i < trail.length; i++) {
      final a = trail[i - 1], b = trail[i];
      line.strokeWidth = width((a.left + b.left) / 2) * px;
      canvas.drawLine(toUiOffset(a.at), toUiOffset(b.at), line);
    }
  }

  ui.Path _path(PathData data) => _paths[data] ??= toUiPath(data);

  void _strokePath(
    ui.Canvas canvas,
    PathData path,
    ui.Color color,
    double width,
  ) {
    _stroke
      ..color = color
      ..strokeWidth = width;
    canvas.drawPath(_path(path), _stroke);
  }

  void _lasso(ui.Canvas canvas, List<Vec2> loop, double px) {
    final path = ui.Path();
    for (final (i, p) in loop.indexed) {
      i == 0 ? path.moveTo(p.x, p.y) : path.lineTo(p.x, p.y);
    }
    path.close();
    _fill.color = theme.accent.withValues(alpha: marqueeFillOpacity);
    canvas.drawPath(path, _fill);
    _dashed(canvas, path, previewDash, px);
  }

  void _dashed(ui.Canvas canvas, ui.Path path, List<double> dash, double px) {
    _stroke
      ..color = theme.accent
      ..strokeWidth = selectionWidth * px;
    final on = dash[0] * px, off = dash[1] * px;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(
          metric.extractPath(d, math.min(d + on, metric.length)),
          _stroke,
        );
        d += on + off;
      }
    }
  }

  void _guide(ui.Canvas canvas, GuideLine g, double px) {
    _stroke
      ..color = theme.guide
      ..strokeWidth = hairline * px;
    final a = toUiOffset(g.from), b = toUiOffset(g.to);
    canvas.drawLine(a, b, _stroke);
    final d = g.to - g.from;
    final len = d.length;
    if (len == 0) return;
    final n = Vec2(-d.y / len, d.x / len) * (guideTick * px);
    for (final end in [g.from, g.to]) {
      canvas.drawLine(toUiOffset(end - n), toUiOffset(end + n), _stroke);
    }
  }

  void _port(ui.Canvas canvas, PortHint p, double diameter, double px) {
    final c = toUiOffset(p.position);
    final r = diameter / 2 * px;
    _fill.color = p.active ? theme.accent : theme.handleFill;
    canvas.drawCircle(c, r, _fill);
    _stroke
      ..color = theme.accent
      ..strokeWidth = selectionWidth * px;
    canvas.drawCircle(c, r, _stroke);
  }

  void _editGrip(ui.Canvas canvas, Vec2 at, double sizePx, double px) {
    final c = toUiOffset(at);
    final r = sizePx / 2 * px;
    _fill.color = theme.accent;
    canvas.drawCircle(c, r, _fill);
    _stroke
      ..color = theme.handleFill
      ..strokeWidth = selectionWidth * px;
    final arm = r * 0.55, head = r * 0.2;
    for (final d in const [(1.0, 0.0), (-1.0, 0.0), (0.0, 1.0), (0.0, -1.0)]) {
      final tip = c + ui.Offset(d.$1, d.$2) * arm;
      final side = ui.Offset(-d.$2, d.$1) * head;
      final back = ui.Offset(d.$1, d.$2) * head;
      canvas
        ..drawLine(c, tip, _stroke)
        ..drawLine(tip, tip - back + side, _stroke)
        ..drawLine(tip, tip - back - side, _stroke);
    }
  }

  void _handle(ui.Canvas canvas, Handle h, double sizePx, double px) {
    final c = toUiOffset(h.position);
    final half = sizePx / 2 * px;
    _stroke
      ..color = theme.handleBorder
      ..strokeWidth = hairline * px;
    switch (h.kind) {
      case HandleKind.rotate ||
          HandleKind.connectorStart ||
          HandleKind.connectorEnd ||
          HandleKind.waypoint:
        _fill.color = theme.handleFill;
        canvas
          ..drawCircle(c, half, _fill)
          ..drawCircle(c, half, _stroke);
      case HandleKind.segmentMid:
        _fill.color = theme.handleFill.withValues(alpha: 0.85);
        _stroke.color = theme.handleBorder.withValues(alpha: 0.6);
        canvas
          ..drawCircle(c, half * 0.7, _fill)
          ..drawCircle(c, half * 0.7, _stroke);
      case HandleKind.param:
        _fill.color = theme.accent;
        _stroke.color = theme.handleFill;
        final r = half * 0.9;
        final diamond = ui.Rect.fromCenter(
          center: ui.Offset.zero,
          width: r * 2,
          height: r * 2,
        );
        canvas
          ..save()
          ..translate(c.dx, c.dy)
          ..rotate((h.angle + 45) * math.pi / 180)
          ..drawRect(diamond, _fill)
          ..drawRect(diamond, _stroke)
          ..restore();
      case HandleKind.resizeN ||
          HandleKind.resizeNE ||
          HandleKind.resizeE ||
          HandleKind.resizeSE ||
          HandleKind.resizeS ||
          HandleKind.resizeSW ||
          HandleKind.resizeW ||
          HandleKind.resizeNW:
        _fill.color = theme.handleFill;
        final square = ui.Rect.fromCenter(
          center: ui.Offset.zero,
          width: half * 2,
          height: half * 2,
        );
        canvas
          ..save()
          ..translate(c.dx, c.dy)
          ..rotate(h.angle * math.pi / 180)
          ..drawRect(square, _fill)
          ..drawRect(square, _stroke)
          ..restore();
    }
  }

  void _penTip(ui.Canvas canvas, PenTipPreview tip, double px) {
    final c = toUiOffset(tip.center);
    final r = math.max(tip.radius, 2 * px);
    final color = tip.color;
    if (color == null) {
      _fill.color = theme.handleFill.withValues(alpha: 0.35);
      _stroke
        ..color = theme.handleBorder
        ..strokeWidth = hairline * px;
      canvas
        ..drawCircle(c, r, _fill)
        ..drawCircle(c, r, _stroke);
      return;
    }
    _stroke
      ..color = toUiColor(color)
      ..strokeWidth = selectionWidth * px;
    canvas.drawCircle(c, r, _stroke);
    _stroke
      ..color = theme.handleBorder.withValues(alpha: 0.5)
      ..strokeWidth = hairline * px;
    canvas.drawCircle(c, r + selectionWidth * px, _stroke);
  }

  void _arrow(
    ui.Canvas canvas,
    QuickConnectArrow a,
    double diameter,
    double px,
  ) {
    final c = toUiOffset(a.position);
    final r = diameter / 2 * px;
    _fill.color = theme.handleFill;
    _stroke
      ..color = theme.accent
      ..strokeWidth = hairline * px;
    canvas
      ..drawCircle(c, r, _fill)
      ..drawCircle(c, r, _stroke);
    final d = a.direction;
    final n = Vec2(-d.y, d.x);
    final tip = a.position + d * (5 * px);
    final base = a.position - d * (3 * px);
    final glyph = ui.Path()
      ..moveTo(tip.x, tip.y)
      ..lineTo(base.x + n.x * 4 * px, base.y + n.y * 4 * px)
      ..lineTo(base.x - n.x * 4 * px, base.y - n.y * 4 * px)
      ..close();
    _fill.color = theme.accent;
    canvas.drawPath(glyph, _fill);
  }

  @override
  bool shouldRepaint(OverlayPainter oldDelegate) =>
      !identical(oldDelegate.controller, controller) ||
      !identical(oldDelegate.view, view) ||
      oldDelegate.theme != theme;
}
