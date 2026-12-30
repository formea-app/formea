library;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';

final class TestShape extends ShapeDef {
  TestShape(this.id, this.builder);

  @override
  final String id;

  final ShapeGeometry Function(ShapeBuildContext c) builder;

  @override
  String get library => 'test';

  @override
  String get name => id;

  @override
  ShapeGeometry build(ShapeBuildContext context) => builder(context);
}

final ShapeDef artShape = TestShape('test.art', (c) {
  final box = Rect2.fromLTWH(0, 0, c.w, c.h);
  return ShapeGeometry(
    outline: PathData.rect(box),
    textBox: box,
    outlinePaint: OutlinePaint.none,
    details: [
      ShapeDetail.art(
        PathData.rect(box),
        fill: ArtLinearGradient(
          from: Vec2.zero,
          to: Vec2(c.w, 0),
          stops: const [0, 1],
          colors: const [ColorValue(0xFFFF0000), ColorValue(0xFF0000FF)],
        ),
      ),
      ShapeDetail.art(
        PathData.build((b) {
          b
            ..addRect(
              Rect2.fromLTWH(c.w * 0.25, c.h * 0.25, c.w * 0.5, c.h * 0.5),
            )
            ..addRect(
              Rect2.fromLTWH(c.w * 0.375, c.h * 0.375, c.w * 0.25, c.h * 0.25),
            );
        }),
        fill: const ArtColor(ColorValue(0xFF00FF00)),
        evenOdd: true,
      ),
    ],
  );
});

final ShapeDef laneShape = TestShape('test.lane', (c) {
  return ShapeGeometry(
    outline: PathData.rect(Rect2.fromLTWH(0, 0, c.w, c.h)),
    textBox: Rect2.fromLTWH(0, 0, 30, c.h),
    textTurns: 3,
  );
});

MapShapeRegistry testRegistry() => StandardShapes.registry()
  ..addLibrary(
    ShapeLibrary(id: 'test', name: 'Test', shapes: [artShape, laneShape]),
  );
