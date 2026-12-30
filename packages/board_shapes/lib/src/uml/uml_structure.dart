library;

import 'package:board_core/board_core.dart';

import '../basic/basic_marks.dart';
import '../dsl.dart';

final Map<String, Object?> compartmentProps = Map.unmodifiable({
  K.tVAlign: VAlign.top.id,
  K.tFit: TextFit.grow.id,
});

final ShapeDef umlClass = CustomShapeDef(
  id: 'uml.class',
  name: 'Class',
  keywords: const ['class', 'uml', 'attributes', 'operations', 'methods'],
  defaultWidth: 160,
  defaultHeight: 110,
  initialProps: compartmentProps,
  sectionStyles: const [
    SectionStyle(align: HAlign.center, bold: true),
    SectionStyle(align: HAlign.left),
    SectionStyle(align: HAlign.left),
  ],
  builder: (c) => rectGeometry(c.w, c.h),
);

final ShapeDef umlInterface = CustomShapeDef(
  id: 'uml.interface',
  name: 'Interface',
  keywords: const ['interface', 'uml', 'abstract', 'protocol'],
  defaultWidth: 160,
  defaultHeight: 110,
  initialProps: compartmentProps,
  sectionStyles: const [
    SectionStyle(align: HAlign.center, bold: true, italic: true),
    SectionStyle(align: HAlign.left),
    SectionStyle(align: HAlign.left),
  ],
  builder: (c) => rectGeometry(c.w, c.h),
);

final ShapeDef umlPackage = CustomShapeDef(
  id: 'uml.package',
  name: 'Package',
  keywords: const ['package', 'namespace', 'module', 'folder'],
  defaultWidth: 240,
  defaultHeight: 160,
  isContainer: true,
  styleRole: StyleRole.container,
  initialProps: Map.unmodifiable({K.tAlign: HAlign.left.id, K.tPad: 4}),
  builder: (c) {
    final w = c.w, h = c.h;
    final tw = minOf(w, maxOf(72, w * 0.35)), th = minOf(h / 2, 26);
    final points = [
      Vec2.zero,
      Vec2(tw, 0),
      Vec2(tw, th),
      Vec2(w, th),
      Vec2(w, h),
      Vec2(0, h),
    ];
    final rule = PathData.build((b) {
      b.moveTo(0, th);
      b.lineTo(tw, th);
    });
    return polygonGeometry(
      points,
      w,
      h,
      textBox: Rect2.fromLTRB(0, 0, tw, th),
      details: [ShapeDetail(rule, DetailPaint.stroke)],
    );
  },
);

final ShapeDef umlNote = CustomShapeDef(
  id: 'uml.note',
  name: 'Note',
  keywords: const ['note', 'comment', 'remark'],
  defaultWidth: 140,
  defaultHeight: 80,
  builder: (c) {
    final w = c.w, h = c.h, f = minOf(14, c.minSide / 2);
    final fold = PathData.polygon([Vec2(w - f, 0), Vec2(w - f, f), Vec2(w, f)]);
    return polygonGeometry(
      [Vec2.zero, Vec2(w - f, 0), Vec2(w, f), Vec2(w, h), Vec2(0, h)],
      w,
      h,
      textBox: boxRect(w, h),
      details: [ShapeDetail(fold, DetailPaint.fillAndStroke)],
    );
  },
);

double _glyphScale(double minSide) => clampTo(minSide / 60, 0, 1);

final ShapeDef umlComponent = CustomShapeDef(
  id: 'uml.component',
  name: 'Component',
  keywords: const ['component', 'module', 'library', 'service'],
  defaultWidth: 160,
  defaultHeight: 90,
  builder: (c) {
    final w = c.w, h = c.h, k = _glyphScale(c.minSide);
    final r = w - 8 * k, l = r - 14 * k, t = 8 * k, b = t + 18 * k;
    final tl = l - 5 * k, tr = l + 5 * k;
    return rectGeometry(
      w,
      h,
      details: [
        ShapeDetail(
          PathData.rect(Rect2.fromLTRB(l, t, r, b)),
          DetailPaint.fillAndStroke,
        ),
        ShapeDetail(
          PathData.rect(Rect2.fromLTRB(tl, t + 3.5 * k, tr, t + 7.5 * k)),
          DetailPaint.fillAndStroke,
        ),
        ShapeDetail(
          PathData.rect(Rect2.fromLTRB(tl, t + 10.5 * k, tr, t + 14.5 * k)),
          DetailPaint.fillAndStroke,
        ),
      ],
    );
  },
);

final ShapeDef umlNode = CustomShapeDef(
  id: 'uml.node',
  name: 'Node',
  keywords: const ['node', 'deployment', 'device', 'server', 'environment'],
  defaultWidth: 160,
  defaultHeight: 110,
  params: [depthParam],
  builder: (c) => cubeGeometry(c.w, c.h, paramOf(c, depthParam)),
);

final ShapeDef umlArtifact = CustomShapeDef(
  id: 'uml.artifact',
  name: 'Artifact',
  keywords: const ['artifact', 'file', 'jar', 'binary', 'deliverable'],
  defaultWidth: 140,
  defaultHeight: 80,
  builder: (c) {
    final w = c.w, h = c.h, k = _glyphScale(c.minSide);
    final r = w - 8 * k, l = r - 12 * k, t = 7 * k, b = t + 16 * k;
    final f = 5 * k;
    final page = PathData.polygon([
      Vec2(l, t),
      Vec2(r - f, t),
      Vec2(r, t + f),
      Vec2(r, b),
      Vec2(l, b),
    ]);
    final fold = PathData.build((p) {
      p.moveTo(r - f, t);
      p.lineTo(r - f, t + f);
      p.lineTo(r, t + f);
    });
    return rectGeometry(
      w,
      h,
      details: [
        ShapeDetail(page, DetailPaint.fillAndStroke),
        ShapeDetail(fold, DetailPaint.stroke),
      ],
    );
  },
);

final ShapeDef umlObject = CustomShapeDef(
  id: 'uml.object',
  name: 'Object',
  keywords: const ['object', 'instance'],
  defaultWidth: 140,
  defaultHeight: 60,
  initialProps: Map.unmodifiable({K.underline: true}),
  sectionStyles: const [
    SectionStyle(align: HAlign.center),
    SectionStyle(align: HAlign.left),
  ],
  builder: (c) => rectGeometry(c.w, c.h),
);

final ShapeDef umlUseCase = CustomShapeDef(
  id: 'uml.useCase',
  name: 'Use case',
  keywords: const ['use case', 'usecase', 'ellipse', 'scenario'],
  defaultWidth: 140,
  defaultHeight: 70,
  builder: (c) => ellipseGeometry(c.w, c.h),
);

final ShapeDef umlFrame = CustomShapeDef(
  id: 'uml.frame',
  name: 'Frame',
  keywords: const ['frame', 'fragment', 'sd', 'alt', 'loop', 'opt'],
  defaultWidth: 400,
  defaultHeight: 260,
  isContainer: true,
  styleRole: StyleRole.container,
  initialProps: Map.unmodifiable({K.tAlign: HAlign.left.id, K.tPad: 4}),
  builder: (c) {
    final w = c.w, h = c.h;
    final lw = minOf(w, maxOf(80, w * 0.25)), lh = minOf(h, 26);
    final cut = minOf(lh * 0.4, lw);
    final label = PathData.build((b) {
      b.moveTo(lw, 0);
      b.lineTo(lw, lh - cut);
      b.lineTo(lw - cut, lh);
      b.lineTo(0, lh);
    });
    return rectGeometry(
      w,
      h,
      textBox: Rect2.fromLTRB(0, 0, lw - cut / 2, lh),
      details: [ShapeDetail(label, DetailPaint.stroke)],
    );
  },
);
