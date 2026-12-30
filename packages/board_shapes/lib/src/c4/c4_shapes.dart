library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import '../basic/basic_marks.dart' show cylinderCapParam;
import '../dsl.dart';

Map<String, Object?> _colours(String fill, String stroke, String text) =>
    Map.unmodifiable({K.fill: fill, K.stroke: stroke, K.tColor: text});

const String _white = '#FFFFFF';

const double _radius = 10;

ShapeGeometry _box(ShapeBuildContext c) =>
    roundRectGeometry(c.w, c.h, minOf(_radius, c.minSide / 2));

final ShapeDef c4Person = CustomShapeDef(
  id: 'c4.person',
  name: 'Person',
  keywords: const ['person', 'user', 'actor', 'customer', 'c4'],
  defaultWidth: 160,
  defaultHeight: 180,
  initialProps: _colours('#08427B', '#073B6F', _white),
  builder: (c) {
    final w = c.w, h = c.h;
    final d = minOf(w * 0.42, h * 0.38);
    final top = d + minOf(4, h * 0.02);
    final r = minOf(w * 0.2, (h - top) * 0.3);
    final outline = PathData.build((b) {
      b.addEllipse(Rect2.fromLTRB(w / 2 - d / 2, 0, w / 2 + d / 2, d));
      b.addRoundedRect(Rect2.fromLTRB(0, top, w, h), r);
    });
    final y = h / 2;
    double half;
    if (y >= top + r) {
      half = w / 2;
    } else if (y >= top) {
      final dy = top + r - y;
      half = w / 2 - r + math.sqrt(maxOf(0, r * r - dy * dy));
    } else if (y <= d && d > 0) {
      final t = (y - d / 2) / (d / 2);
      half = d / 2 * math.sqrt(maxOf(0, 1 - t * t));
    } else {
      half = 0;
    }
    return ShapeGeometry(
      outline: outline,
      textBox: Rect2.fromLTRB(0, top, w, h),
      ports: [
        boxPorts[0],
        ShapePort('e', normalized(w / 2 + half, w), 0.5, dirE),
        boxPorts[2],
        ShapePort('w', normalized(w / 2 - half, w), 0.5, dirW),
      ],
    );
  },
);

final ShapeDef c4System = CustomShapeDef(
  id: 'c4.system',
  name: 'Software system',
  keywords: const ['system', 'software', 'application', 'c4', 'context'],
  defaultWidth: 200,
  defaultHeight: 120,
  initialProps: _colours('#1168BD', '#0B4884', _white),
  builder: _box,
);

final ShapeDef c4ExternalSystem = CustomShapeDef(
  id: 'c4.externalSystem',
  name: 'External system',
  keywords: const ['external', 'system', 'third party', 'c4'],
  defaultWidth: 200,
  defaultHeight: 120,
  initialProps: _colours('#999999', '#7A7A7A', _white),
  builder: _box,
);

final ShapeDef c4Container = CustomShapeDef(
  id: 'c4.container',
  name: 'Container',
  keywords: const ['container', 'application', 'app', 'service', 'c4'],
  defaultWidth: 200,
  defaultHeight: 120,
  initialProps: _colours('#438DD5', '#3C7FC0', _white),
  builder: _box,
);

final ShapeDef c4Component = CustomShapeDef(
  id: 'c4.component',
  name: 'Component',
  keywords: const ['component', 'module', 'class', 'c4'],
  defaultWidth: 180,
  defaultHeight: 100,
  initialProps: _colours('#85BBF0', '#5D82A8', '#0B2540'),
  builder: _box,
);

final ShapeDef c4Database = CustomShapeDef(
  id: 'c4.database',
  name: 'Database',
  keywords: const ['database', 'db', 'store', 'container', 'c4'],
  defaultWidth: 160,
  defaultHeight: 120,
  initialProps: _colours('#438DD5', '#3C7FC0', _white),
  params: [cylinderCapParam],
  builder: (c) => cylinderGeometry(c.w, c.h, paramOf(c, cylinderCapParam)),
);

final ShapeDef c4Boundary = CustomShapeDef(
  id: 'c4.boundary',
  name: 'Boundary',
  keywords: const ['boundary', 'scope', 'system boundary', 'group', 'c4'],
  defaultWidth: 360,
  defaultHeight: 240,
  isContainer: true,
  styleRole: StyleRole.container,
  initialProps: Map.unmodifiable({
    K.dash: Dash.dashed.id,
    K.tAlign: HAlign.left.id,
    K.tVAlign: VAlign.bottom.id,
  }),
  builder: _box,
);

final List<ShapeDef> c4Shapes = List.unmodifiable([
  c4Person,
  c4System,
  c4ExternalSystem,
  c4Container,
  c4Component,
  c4Database,
  c4Boundary,
]);
