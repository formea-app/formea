library;

import 'package:board_core/board_core.dart';

import 'drawio_context.dart';
import 'drawio_model.dart';
import 'drawio_shapes.dart';
import 'drawio_style.dart';
import 'drawio_vertices.dart';

const String _plan = 'mxgraph.floorplan.';

const double _wallThickness = 10;

bool isCorneredWall(PageContext ctx, String name) =>
    (name == '${_plan}wallCorner' || name == '${_plan}wallU') &&
    ctx.shapes.has('plan.wall');

List<Map<String, Object?>> wallProps(
  PageContext ctx,
  RawCell c,
  DrawioStyle s,
  String name,
  CellBox box, {
  required bool hidden,
}) {
  final vis = visualOf(ctx, c, s, name);
  final direction = directionAngle(s['direction']);
  final degrees = direction + (s.number('rotation') ?? 0);
  final (w, h) = direction % 180 == 90 ? (box.h, box.w) : (box.w, box.h);
  final least = w < h ? w : h;
  final asked = s.number('wallThickness') ?? _wallThickness;
  final thick = asked < 1
      ? 1.0
      : asked > least
      ? least
      : asked;
  final middle = Vec2(box.x + box.w / 2, box.y + box.h / 2);
  Map<String, Object?> wall(Vec2 centre, double long, {bool upright = false}) {
    final flipped = Vec2(
      s.flag('flipH') ? w - centre.x : centre.x,
      s.flag('flipV') ? h - centre.y : centre.y,
    );
    final at =
        middle +
        (flipped - Vec2(w / 2, h / 2)).rotatedRadians(
          degrees * 3.141592653589793 / 180,
        );
    return ShapeNode.createProps(
      hidden: hidden,
      x: roundCoord(at.x - long / 2),
      y: roundCoord(at.y - thick / 2),
      w: roundCoord(long),
      h: roundCoord(thick),
      rotation: normalizeDegrees(degrees + (upright ? 90 : 0)),
      opacity: vis.opacity,
      shape: 'plan.wall',
      fill: vis.fill,
      stroke: vis.stroke,
    );
  }

  return [
    wall(Vec2(w / 2, thick / 2), w),
    wall(Vec2(thick / 2, h / 2), h, upright: true),
    if (name == '${_plan}wallU')
      wall(Vec2(w - thick / 2, h / 2), h, upright: true),
  ];
}
