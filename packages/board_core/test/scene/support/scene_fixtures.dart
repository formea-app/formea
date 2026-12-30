library;

import 'package:board_core/board_core.dart';

import 'test_shapes.dart';

const page1 = NodeId('n1');

const layer1 = NodeId('n2');

Document blankDoc() => Document.blank(ids: SequentialIdGenerator());

const double testMarkerSize = 8;

final class StraightRouter implements ConnectorRouter {
  final List<RouteRequest> requests = [];

  @override
  ConnectorRoute route(RouteRequest request) {
    requests.add(request);
    final points = [request.from.point, ...request.waypoints, request.to.point];
    final path = PathData.polygon(points, closed: false);
    var bounds = Rect2.fromPoints(points);
    if (request.startMarker != Marker.none) {
      bounds = bounds.union(
        Rect2.fromCenter(points.first, 2 * testMarkerSize, 2 * testMarkerSize),
      );
    }
    if (request.endMarker != Marker.none) {
      bounds = bounds.union(
        Rect2.fromCenter(points.last, 2 * testMarkerSize, 2 * testMarkerSize),
      );
    }
    Vec2 into(Vec2 end, Vec2 neighbour) {
      final d = (end - neighbour).normalized();
      return d == Vec2.zero ? const Vec2(1, 0) : d;
    }

    return ConnectorRoute(
      points: points,
      path: path,
      start: points.first,
      end: points.last,
      startDirection: into(points.first, points[1]),
      endDirection: into(points.last, points[points.length - 2]),
      bounds: bounds,
    );
  }
}

SceneGeometry sceneOf(
  Document doc, {
  TestShapes? shapes,
  ConnectorRouter? router,
}) => SceneGeometry(
  doc,
  shapes ?? TestShapes(),
  textMeasurer: const FakeTextMeasurer(),
  router: router ?? StraightRouter(),
);

CreateOp shapeOp(
  String id, {
  NodeId parent = layer1,
  String order = 'V',
  String shape = 't.rect',
  double x = 0,
  double y = 0,
  double w = 100,
  double h = 100,
  double rotation = 0,
  bool flipH = false,
  bool flipV = false,
  bool hidden = false,
  bool locked = false,
  StrokeSpec stroke = StrokeSpec.none,
  String text = '',
  TextFit fit = TextFit.none,
  VAlign vAlign = VAlign.middle,
  Map<String, double>? params,
  Map<String, Object?> extra = const {},
}) => CreateOp(
  NodeId(id),
  NodeKind.shape,
  Props({
    ...ShapeNode.createProps(
      parent: parent,
      order: order,
      shape: shape,
      x: x,
      y: y,
      w: w,
      h: h,
      rotation: rotation,
      flipH: flipH,
      flipV: flipV,
      hidden: hidden,
      locked: locked,
      stroke: stroke,
      text: RichText.plain(text),
      textFit: fit,
      textVAlign: vAlign,
      params: params,
    ),
    ...extra,
  }),
);

CreateOp groupOp(
  String id, {
  NodeId parent = layer1,
  String order = 'V',
  bool hidden = false,
}) => CreateOp(
  NodeId(id),
  NodeKind.group,
  Props(GroupNode.createProps(parent: parent, order: order, hidden: hidden)),
);

CreateOp connectorOp(
  String id, {
  required Endpoint from,
  required Endpoint to,
  NodeId parent = layer1,
  String order = 'z',
  Marker startMarker = Marker.none,
  Marker endMarker = Marker.none,
  StrokeSpec stroke = StrokeSpec.defaults,
  List<Vec2>? points,
  String text = '',
  String textStart = '',
  String textEnd = '',
  RouteKind route = RouteKind.straight,
  double corner = 0,
}) => CreateOp(
  NodeId(id),
  NodeKind.connector,
  Props(
    ConnectorNode.createProps(
      parent: parent,
      order: order,
      from: from,
      to: to,
      route: route,
      corner: corner,
      startMarker: startMarker,
      endMarker: endMarker,
      stroke: stroke,
      points: points,
      text: RichText.plain(text),
      textStart: RichText.plain(textStart),
      textEnd: RichText.plain(textEnd),
    ),
  ),
);

ChangeSet run(Document d, List<Op> ops) => d.apply(Transaction(ops));

ChangeSet patch(Document d, String id, Map<String, Object?> patch) =>
    run(d, [UpdateOp(NodeId(id), patch)]);

bool rectClose(Rect2 a, Rect2 b, [double eps = 1e-6]) =>
    (a.left - b.left).abs() <= eps &&
    (a.top - b.top).abs() <= eps &&
    (a.right - b.right).abs() <= eps &&
    (a.bottom - b.bottom).abs() <= eps;

bool vecClose(Vec2 a, Vec2 b, [double eps = 1e-6]) =>
    (a.x - b.x).abs() <= eps && (a.y - b.y).abs() <= eps;
