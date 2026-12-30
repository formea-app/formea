library;

import 'package:board_core/board_core.dart';

const List<ShapePort> boxPorts = [
  ShapePort('n', 0.5, 0, Vec2(0, -1)),
  ShapePort('e', 1, 0.5, Vec2(1, 0)),
  ShapePort('s', 0.5, 1, Vec2(0, 1)),
  ShapePort('w', 0, 0.5, Vec2(-1, 0)),
];

abstract class CountingDef extends ShapeDef {
  CountingDef(this.id);

  @override
  final String id;

  int builds = 0;

  @override
  String get library => 't';

  @override
  String get name => id;

  @override
  ShapeGeometry build(ShapeBuildContext context) {
    builds++;
    return geometry(context.w, context.h, context);
  }

  ShapeGeometry geometry(double w, double h, ShapeBuildContext context);
}

final class RectDef extends CountingDef {
  RectDef([super.id = 't.rect']);

  @override
  ShapeGeometry geometry(double w, double h, ShapeBuildContext c) =>
      ShapeGeometry(
        outline: PathData.rect(Rect2.fromLTWH(0, 0, w, h)),
        textBox: Rect2.fromLTWH(0, 0, w, h),
        ports: boxPorts,
      );
}

final class EllipseDef extends CountingDef {
  EllipseDef() : super('t.ellipse');

  @override
  ShapeGeometry geometry(double w, double h, ShapeBuildContext c) =>
      ShapeGeometry(
        outline: PathData.ellipse(Rect2.fromLTWH(0, 0, w, h)),
        textBox: Rect2.fromLTRB(0.15 * w, 0.15 * h, 0.85 * w, 0.85 * h),
        ports: boxPorts,
      );
}

final class DiamondDef extends CountingDef {
  DiamondDef() : super('t.diamond');

  @override
  ShapeGeometry geometry(double w, double h, ShapeBuildContext c) =>
      ShapeGeometry(
        outline: PathData.polygon([
          Vec2(w / 2, 0),
          Vec2(w, h / 2),
          Vec2(w / 2, h),
          Vec2(0, h / 2),
        ]),
        textBox: Rect2.fromLTRB(w / 4, h / 4, 3 * w / 4, 3 * h / 4),
        ports: boxPorts,
      );
}

final class ContainerDef extends CountingDef {
  ContainerDef() : super('t.container');

  @override
  bool get isContainer => true;

  @override
  ShapeGeometry geometry(double w, double h, ShapeBuildContext c) =>
      ShapeGeometry(
        outline: PathData.rect(Rect2.fromLTWH(0, 0, w, h)),
        textBox: Rect2.fromLTWH(0, 0, w, h < 32 ? h : 32),
        ports: boxPorts,
      );
}

final class BracketDef extends CountingDef {
  BracketDef() : super('t.bracket');

  @override
  ShapeGeometry geometry(double w, double h, ShapeBuildContext c) =>
      ShapeGeometry(
        outline: PathData.polygon([
          Vec2(w, 0),
          const Vec2(0, 0),
          Vec2(0, h),
          Vec2(w, h),
        ], closed: false),
        textBox: Rect2.fromLTWH(0, 0, w, h),
        outlinePaint: OutlinePaint.strokeOnly,
      );
}

final class ArtDef extends CountingDef {
  ArtDef() : super('t.art');

  @override
  StyleRole get styleRole => StyleRole.artwork;

  @override
  ShapeGeometry geometry(double w, double h, ShapeBuildContext c) =>
      ShapeGeometry(
        outline: PathData.rect(Rect2.fromLTWH(0, 0, w, h)),
        textBox: Rect2.fromLTWH(0, h, w, 0),
        outlinePaint: OutlinePaint.none,
        details: [
          ShapeDetail.art(
            PathData.rect(Rect2.fromLTWH(0, 0, w, h)),
            stroke: const ArtColor(ColorValue.ink),
            strokeWidth: 4,
          ),
        ],
      );
}

final class RoundDef extends CountingDef {
  RoundDef() : super('t.round');

  static final ShapeParam radius = ShapeParam(
    key: 'r',
    min: 0,
    max: 50,
    defaultValue: 10,
    unit: ParamUnit.absolute,
    handleAt: (w, h, v) => Vec2(v, 0),
    valueAt: (w, h, p) => p.x,
  );

  @override
  List<ShapeParam> get params => [radius];

  @override
  ShapeGeometry geometry(double w, double h, ShapeBuildContext c) =>
      ShapeGeometry(
        outline: PathData.roundedRect(Rect2.fromLTWH(0, 0, w, h), c.param('r')),
        textBox: Rect2.fromLTWH(0, 0, w, h),
        ports: boxPorts,
      );
}

final class ClassDef extends CountingDef {
  ClassDef() : super('t.class');

  @override
  List<SectionStyle> get sectionStyles => const [
    SectionStyle(align: HAlign.center, bold: true),
    SectionStyle(align: HAlign.left),
    SectionStyle(align: HAlign.left),
  ];

  @override
  ShapeGeometry geometry(double w, double h, ShapeBuildContext c) =>
      ShapeGeometry(
        outline: PathData.rect(Rect2.fromLTWH(0, 0, w, h)),
        textBox: Rect2.fromLTWH(0, 0, w, h),
        ports: boxPorts,
      );
}

final class DotDef extends CountingDef {
  DotDef() : super('t.dot');

  @override
  bool get hasText => false;

  @override
  ShapeGeometry geometry(double w, double h, ShapeBuildContext c) =>
      ShapeGeometry(
        outline: PathData.ellipse(Rect2.fromLTWH(0, 0, w, h)),
        textBox: Rect2.fromLTWH(0, 0, w, h),
      );
}

final class BandDef extends CountingDef {
  BandDef({this.turns = 3, String id = 't.band'}) : super(id);

  static const double bandWidth = 30;

  final int turns;

  @override
  bool get isContainer => true;

  @override
  ShapeGeometry geometry(double w, double h, ShapeBuildContext c) =>
      ShapeGeometry(
        outline: PathData.rect(Rect2.fromLTWH(0, 0, w, h)),
        textBox: Rect2.fromLTWH(0, 0, bandWidth, h),
        ports: boxPorts,
        textTurns: turns,
      );
}

final class TestShapes implements ShapeRegistry {
  TestShapes();

  final rect = RectDef();

  final ellipse = EllipseDef();

  final diamond = DiamondDef();

  final container = ContainerDef();

  final bracket = BracketDef();

  final art = ArtDef();

  final round = RoundDef();

  final klass = ClassDef();

  final dot = DotDef();

  final band = BandDef();

  final bandDown = BandDef(turns: 1, id: 't.bandDown');

  final bandFlipped = BandDef(turns: 2, id: 't.bandFlipped');

  @override
  final ShapeDef fallback = RectDef('t.fallback');

  late final Map<String, ShapeDef> _byId = {
    for (final d in [
      rect,
      ellipse,
      diamond,
      container,
      bracket,
      art,
      round,
      klass,
      dot,
      band,
      bandDown,
      bandFlipped,
    ])
      d.id: d,
  };

  @override
  ShapeDef resolve(String id) => _byId[id] ?? fallback;

  @override
  bool has(String id) => _byId.containsKey(id);

  @override
  List<ShapeLibrary> get libraries => [
    ShapeLibrary(id: 't', name: 'Test', shapes: _byId.values.toList()),
  ];
}
