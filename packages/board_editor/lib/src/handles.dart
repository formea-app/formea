library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import 'overlay.dart';

final class SelectionFrame {
  const SelectionFrame({
    required this.center,
    required this.width,
    required this.height,
    this.rotation = 0,
  });

  factory SelectionFrame.fromRect(Rect2 r) =>
      SelectionFrame(center: r.center, width: r.width, height: r.height);

  factory SelectionFrame.ofBox(BoxedNode n) => SelectionFrame(
    center: n.toPage.apply(Vec2(n.w / 2, n.h / 2)),
    width: n.w,
    height: n.h,
    rotation: n.rotation,
  );

  final Vec2 center;

  final double width;

  final double height;

  final double rotation;

  bool get isAxisAligned => rotation % 360 == 0;

  Vec2 get axisX {
    final (c, s) = cosSinDegrees(rotation);
    return Vec2(c, s);
  }

  Vec2 get axisY {
    final (c, s) = cosSinDegrees(rotation);
    return Vec2(-s, c);
  }

  Vec2 toPage(Vec2 local) => center + axisX * local.x + axisY * local.y;

  Vec2 toLocal(Vec2 page) {
    final d = page - center;
    return Vec2(d.dot(axisX), d.dot(axisY));
  }

  List<Vec2> get corners {
    final hw = width / 2, hh = height / 2;
    return [
      toPage(Vec2(-hw, -hh)),
      toPage(Vec2(hw, -hh)),
      toPage(Vec2(hw, hh)),
      toPage(Vec2(-hw, hh)),
    ];
  }

  PathData get path => PathData.polygon(corners);

  Rect2 get bounds => Rect2.fromPoints(corners);

  @override
  bool operator ==(Object other) =>
      other is SelectionFrame &&
      other.center == center &&
      other.width == width &&
      other.height == height &&
      other.rotation == rotation;

  @override
  int get hashCode => Object.hash(center, width, height, rotation);

  @override
  String toString() => 'SelectionFrame($center, ${width}x$height, $rotation°)';
}

({int ax, int ay}) resizeRole(HandleKind kind) => switch (kind) {
  HandleKind.resizeN => (ax: 0, ay: -1),
  HandleKind.resizeNE => (ax: 1, ay: -1),
  HandleKind.resizeE => (ax: 1, ay: 0),
  HandleKind.resizeSE => (ax: 1, ay: 1),
  HandleKind.resizeS => (ax: 0, ay: 1),
  HandleKind.resizeSW => (ax: -1, ay: 1),
  HandleKind.resizeW => (ax: -1, ay: 0),
  HandleKind.resizeNW => (ax: -1, ay: -1),
  _ => (ax: 0, ay: 0),
};

const List<HandleKind> resizeHandleKinds = [
  HandleKind.resizeNW,
  HandleKind.resizeN,
  HandleKind.resizeNE,
  HandleKind.resizeE,
  HandleKind.resizeSE,
  HandleKind.resizeS,
  HandleKind.resizeSW,
  HandleKind.resizeW,
];

const double rotateHandleOffsetPx = 24;

List<Handle> frameHandles(
  SelectionFrame frame, {
  required double zoom,
  required double handleSizePx,
  bool rotate = true,
  Set<HandleKind>? only,
  double? hitPx,
  double rotateOffsetPx = rotateHandleOffsetPx,
}) {
  final screenW = frame.width * zoom, screenH = frame.height * zoom;
  final minSpan = hitPx == null ? 3 * handleSizePx : 2 * hitPx;
  final pushBelow = hitPx ?? 0.0;
  final push = hitPx == null ? 0.0 : hitPx / 2 / zoom;
  final hw = frame.width / 2 + (screenW < pushBelow ? push : 0);
  final hh = frame.height / 2 + (screenH < pushBelow ? push : 0);
  final out = <Handle>[];
  for (final k in resizeHandleKinds) {
    if (only != null && !only.contains(k)) continue;
    final r = resizeRole(k);
    final isEdge = r.ax == 0 || r.ay == 0;
    if (isEdge && only == null) {
      final along = r.ax == 0 ? screenW : screenH;
      if (along < minSpan) continue;
    }
    out.add(
      Handle(
        k,
        frame.toPage(Vec2(r.ax * hw, r.ay * hh)),
        angle: frame.rotation,
      ),
    );
  }
  if (rotate) {
    final offset = (rotateOffsetPx + handleSizePx / 2) / zoom;
    out.add(
      Handle(
        HandleKind.rotate,
        frame.toPage(Vec2(0, -hh - offset)),
        angle: frame.rotation,
      ),
    );
  }
  return out;
}

double resizeHandleDirection(HandleKind kind, double rotation) {
  final r = resizeRole(kind);
  return math.atan2(r.ay.toDouble(), r.ax.toDouble()) * 180 / math.pi +
      rotation;
}

final class ResizeResult {
  const ResizeResult(this.rect, {this.flipX = false, this.flipY = false});

  final Rect2 rect;

  final bool flipX;

  final bool flipY;
}

ResizeResult resizeLocal({
  required double w,
  required double h,
  required int ax,
  required int ay,
  required Vec2 pointer,
  bool keepAspect = false,
  bool fromCenter = false,
  double minW = 0,
  double minH = 0,
  bool allowFlip = true,
  double? fixedHeight,
}) {
  final hw = w / 2, hh = h / 2;
  var width = w, height = h;
  var flipX = false, flipY = false;

  ({double size, bool flip}) axis(int role, double half, double p) {
    var span = fromCenter ? 2 * p * role : (p + role * half) * role;
    var flip = false;
    if (span < 0) {
      if (allowFlip) {
        flip = true;
        span = -span;
      } else {
        span = 0;
      }
    }
    return (size: span, flip: flip);
  }

  if (ax != 0) {
    final r = axis(ax, hw, pointer.x);
    width = r.size;
    flipX = r.flip;
  }
  if (ay != 0) {
    final r = axis(ay, hh, pointer.y);
    height = r.size;
    flipY = r.flip;
  }
  final aspect = keepAspect && fixedHeight == null && w > 0 && h > 0;
  if (aspect) {
    if (ax != 0 && ay != 0) {
      final s = math.max(width / w, height / h);
      width = w * s;
      height = h * s;
    } else if (ax != 0) {
      height = width * h / w;
    } else if (ay != 0) {
      width = height * w / h;
    }
    final k = math.max(
      1.0,
      math.max(
        width > 0 ? minW / width : (minW > 0 ? double.infinity : 1),
        height > 0 ? minH / height : (minH > 0 ? double.infinity : 1),
      ),
    );
    if (k.isFinite) {
      width *= k;
      height *= k;
    } else {
      final s = math.max(minW / w, minH / h);
      width = w * s;
      height = h * s;
    }
  } else {
    width = math.max(width, minW);
    height = math.max(height, minH);
  }
  if (fixedHeight != null) height = fixedHeight;

  ({double lo, double hi}) extent(
    int role,
    double half,
    double size,
    bool flip, {
    required bool anchorTop,
  }) {
    if (fromCenter && role != 0) return (lo: -size / 2, hi: size / 2);
    if (role == 0) {
      return anchorTop
          ? (lo: -half, hi: -half + size)
          : (lo: -size / 2, hi: size / 2);
    }
    final fixed = -role * half;
    final dir = flip ? -role : role;
    return dir > 0
        ? (lo: fixed, hi: fixed + size)
        : (lo: fixed - size, hi: fixed);
  }

  final x = extent(ax, hw, width, flipX, anchorTop: false);
  final y = extent(ay, hh, height, flipY, anchorTop: fixedHeight != null);
  return ResizeResult(
    Rect2.fromLTRB(x.lo, y.lo, x.hi, y.hi),
    flipX: flipX,
    flipY: flipY,
  );
}
