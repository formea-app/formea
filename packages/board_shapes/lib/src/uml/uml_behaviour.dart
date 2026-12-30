library;

import 'package:board_core/board_core.dart';

import '../dsl.dart';

const double _lifelineBand = 6;

final ShapeParam _head = absoluteYParam(
  key: 'head',
  defaultValue: 40,
  max: 400,
);

final ShapeDef umlLifeline = CustomShapeDef(
  id: 'uml.lifeline',
  name: 'Lifeline',
  keywords: const ['lifeline', 'sequence', 'participant', 'object'],
  defaultWidth: 100,
  defaultHeight: 300,
  params: [_head],
  carries: const {'uml.activation'},
  builder: (c) {
    final w = c.w, h = c.h, hd = clampTo(paramOf(c, _head), 0, h);
    final cx = w / 2, band = minOf(_lifelineBand, w / 2);
    final head = Rect2.fromLTRB(0, 0, w, hd);
    final outline = PathData.build((b) {
      b.addRect(head);
      b.addRect(Rect2.fromLTRB(cx - band, hd, cx + band, h));
    });
    final mid = h / 2;
    final ew = mid <= hd ? 0.0 : cx - band, ee = mid <= hd ? w : cx + band;
    return ShapeGeometry(
      outline: outline,
      outlinePaint: OutlinePaint.none,
      details: [
        ShapeDetail(PathData.rect(head), DetailPaint.fillAndStroke),
        ShapeDetail(verticalDashes(cx, hd, h), DetailPaint.stroke),
      ],
      textBox: head,
      ports: [
        boxPorts[0],
        ShapePort('e', normalized(ee, w), 0.5, dirE),
        boxPorts[2],
        ShapePort('w', normalized(ew, w), 0.5, dirW),
      ],
      timeline: Rect2.fromLTRB(cx, hd, cx, h),
    );
  },
);

final ShapeDef umlActivation = CustomShapeDef(
  id: 'uml.activation',
  name: 'Activation',
  keywords: const ['activation', 'execution', 'focus', 'bar'],
  defaultWidth: 16,
  defaultHeight: 80,
  minWidth: 4,
  hasText: false,
  builder: (c) => rectGeometry(c.w, c.h, timeline: boxRect(c.w, c.h)),
);

final ShapeDef umlState = CustomShapeDef(
  id: 'uml.state',
  name: 'State',
  keywords: const ['state', 'status', 'mode'],
  defaultWidth: 140,
  defaultHeight: 80,
  sectionStyles: const [
    SectionStyle(align: HAlign.center),
    SectionStyle(align: HAlign.left),
  ],
  builder: (c) => roundRectGeometry(c.w, c.h, minOf(14, c.minSide / 2)),
);

final ShapeDef umlInitial = CustomShapeDef(
  id: 'uml.initial',
  name: 'Initial state',
  keywords: const ['initial', 'start', 'begin', 'disc'],
  defaultWidth: 30,
  defaultHeight: 30,
  lockAspect: true,
  hasText: false,
  styleRole: StyleRole.solid,
  builder: (c) => ellipseGeometry(c.w, c.h),
);

final ShapeDef umlFinal = CustomShapeDef(
  id: 'uml.final',
  name: 'Final state',
  keywords: const ['final', 'end', 'stop', 'bullseye'],
  defaultWidth: 30,
  defaultHeight: 30,
  lockAspect: true,
  hasText: false,
  styleRole: StyleRole.outline,
  builder: (c) {
    final w = c.w, h = c.h;
    final disc = PathData.ellipse(
      Rect2.fromLTRB(w * 0.22, h * 0.22, w * 0.78, h * 0.78),
    );
    return ellipseGeometry(
      w,
      h,
      details: [ShapeDetail(disc, DetailPaint.strokeFill)],
    );
  },
);

final ShapeDef umlChoice = CustomShapeDef(
  id: 'uml.choice',
  name: 'Choice',
  keywords: const ['choice', 'decision', 'merge', 'diamond', 'branch'],
  defaultWidth: 40,
  defaultHeight: 40,
  lockAspect: true,
  builder: (c) => diamondGeometry(c.w, c.h),
);

final ShapeDef umlFork = CustomShapeDef(
  id: 'uml.fork',
  name: 'Fork / join',
  keywords: const ['fork', 'join', 'bar', 'parallel', 'synchronisation'],
  defaultWidth: 120,
  defaultHeight: 8,
  minHeight: 2,
  hasText: false,
  styleRole: StyleRole.solid,
  builder: (c) => rectGeometry(c.w, c.h),
);
