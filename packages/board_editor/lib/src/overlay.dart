library;

import 'package:board_core/board_core.dart';

import 'handles.dart';

enum HandleKind {
  resizeN,

  resizeNE,

  resizeE,

  resizeSE,

  resizeS,

  resizeSW,

  resizeW,

  resizeNW,

  rotate,

  param,

  connectorStart,

  connectorEnd,

  waypoint,

  segmentMid;

  bool get isResize => index <= resizeNW.index;
}

final class Handle {
  const Handle(this.kind, this.position, {this.angle = 0, this.data});

  final HandleKind kind;

  final Vec2 position;

  final double angle;

  final Object? data;

  @override
  String toString() =>
      'Handle(${kind.name} $position${data == null ? '' : ' $data'})';
}

enum GuideKind { edge, center, spacing, size }

final class GuideLine {
  const GuideLine(this.from, this.to, this.kind);

  final Vec2 from;

  final Vec2 to;

  final GuideKind kind;

  @override
  bool operator ==(Object other) =>
      other is GuideLine &&
      other.from == from &&
      other.to == to &&
      other.kind == kind;

  @override
  int get hashCode => Object.hash(from, to, kind);

  @override
  String toString() => 'GuideLine(${kind.name} $from → $to)';
}

final class PortHint {
  const PortHint({
    required this.node,
    required this.portId,
    required this.position,
    required this.direction,
    this.active = false,
  });

  final NodeId node;

  final String portId;

  final Vec2 position;

  final Vec2 direction;

  final bool active;
}

final class QuickConnectArrow {
  const QuickConnectArrow({
    required this.node,
    required this.side,
    required this.position,
    required this.direction,
  });

  final NodeId node;

  final String side;

  final Vec2 position;

  final Vec2 direction;
}

final class LiveStroke {
  const LiveStroke({
    required this.samples,
    required this.brush,
    required this.color,
    required this.size,
  });

  final List<InkSample> samples;

  final InkBrush brush;

  final ColorValue color;

  final double size;
}

enum SizeMatch {
  width('sameWidth'),

  height('sameHeight'),

  both('sameSize');

  const SizeMatch(this.id);

  final String id;
}

final class SizeMatchHint {
  const SizeMatchHint({
    required this.match,
    required this.target,
    required this.position,
  });

  final SizeMatch match;

  final NodeId target;

  final Vec2 position;
}

final class PenTipPreview {
  const PenTipPreview({required this.center, required this.radius, this.color});

  final Vec2 center;

  final double radius;

  final ColorValue? color;
}

final class TrailPoint {
  const TrailPoint(this.at, this.left);

  final Vec2 at;

  final double left;
}

final class ToolOverlay {
  const ToolOverlay({
    this.marquee,
    this.loop = const [],
    this.guides = const [],
    this.ports = const [],
    this.connectorPreview,
    this.liveStroke,
    this.trails = const [],
    this.hideHandles = false,
    this.sizeMatch,
    this.tip,
    this.into,
  });

  static const ToolOverlay none = ToolOverlay();

  final Rect2? marquee;

  final List<Vec2> loop;

  final List<GuideLine> guides;

  final List<PortHint> ports;

  final ConnectorRoute? connectorPreview;

  final LiveStroke? liveStroke;

  final List<List<TrailPoint>> trails;

  final bool hideHandles;

  final SizeMatchHint? sizeMatch;

  final PenTipPreview? tip;

  final NodeId? into;
}

final class OverlayState {
  const OverlayState({
    this.selectionOutlines = const [],
    this.frame,
    this.handles = const [],
    this.marquee,
    this.loop = const [],
    this.guides = const [],
    this.hovered,
    this.hoverOutline,
    this.ports = const [],
    this.connectorPreview,
    this.quickArrows = const [],
    this.liveStroke,
    this.trails = const [],
    this.sizeMatch,
    this.penTip,
  });

  static const OverlayState empty = OverlayState();

  final List<PathData> selectionOutlines;

  final SelectionFrame? frame;

  final List<Handle> handles;

  final Rect2? marquee;

  final List<Vec2> loop;

  final List<GuideLine> guides;

  final NodeId? hovered;

  final PathData? hoverOutline;

  final List<PortHint> ports;

  final ConnectorRoute? connectorPreview;

  final List<QuickConnectArrow> quickArrows;

  final LiveStroke? liveStroke;

  final List<List<TrailPoint>> trails;

  final SizeMatchHint? sizeMatch;

  final PenTipPreview? penTip;
}
