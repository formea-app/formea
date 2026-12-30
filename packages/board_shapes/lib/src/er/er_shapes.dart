library;

import 'package:board_core/board_core.dart';

import '../dsl.dart';
import '../uml/uml_structure.dart' show compartmentProps;

const double _doubleBorderGap = 5;

final ShapeDef erEntity = CustomShapeDef(
  id: 'er.entity',
  name: 'Entity',
  keywords: const ['entity', 'table', 'er', 'columns', 'record'],
  defaultWidth: 160,
  defaultHeight: 110,
  initialProps: compartmentProps,
  sectionStyles: const [
    SectionStyle(align: HAlign.center, bold: true),
    SectionStyle(align: HAlign.left),
  ],
  builder: (c) => rectGeometry(c.w, c.h),
);

final ShapeDef erWeakEntity = CustomShapeDef(
  id: 'er.weakEntity',
  name: 'Weak entity',
  keywords: const ['weak', 'entity', 'dependent', 'er'],
  defaultWidth: 140,
  defaultHeight: 70,
  builder: (c) {
    final w = c.w, h = c.h;
    final inner = deflated(boxRect(w, h), _doubleBorderGap);
    return rectGeometry(
      w,
      h,
      textBox: inner,
      details: [ShapeDetail(PathData.rect(inner), DetailPaint.stroke)],
    );
  },
);

final ShapeDef erAttribute = CustomShapeDef(
  id: 'er.attribute',
  name: 'Attribute',
  keywords: const ['attribute', 'property', 'field', 'ellipse'],
  defaultWidth: 120,
  defaultHeight: 60,
  builder: (c) => ellipseGeometry(c.w, c.h),
);

final ShapeDef erKeyAttribute = CustomShapeDef(
  id: 'er.keyAttribute',
  name: 'Key attribute',
  keywords: const ['key', 'primary', 'attribute', 'identifier'],
  defaultWidth: 120,
  defaultHeight: 60,
  initialProps: Map.unmodifiable({K.underline: true}),
  builder: (c) => ellipseGeometry(c.w, c.h),
);

final ShapeDef erMultivaluedAttribute = CustomShapeDef(
  id: 'er.multivaluedAttribute',
  name: 'Multivalued attribute',
  keywords: const ['multivalued', 'multi', 'attribute', 'list', 'double'],
  defaultWidth: 120,
  defaultHeight: 60,
  builder: (c) {
    final inner = deflated(boxRect(c.w, c.h), _doubleBorderGap);
    return ellipseGeometry(
      c.w,
      c.h,
      details: [ShapeDetail(PathData.ellipse(inner), DetailPaint.stroke)],
    );
  },
);

final ShapeDef erDerivedAttribute = CustomShapeDef(
  id: 'er.derivedAttribute',
  name: 'Derived attribute',
  keywords: const ['derived', 'computed', 'calculated', 'attribute', 'dashed'],
  defaultWidth: 120,
  defaultHeight: 60,
  initialProps: Map.unmodifiable({K.dash: Dash.dashed.id}),
  builder: (c) => ellipseGeometry(c.w, c.h),
);

final ShapeDef erRelationship = CustomShapeDef(
  id: 'er.relationship',
  name: 'Relationship',
  keywords: const ['relationship', 'relation', 'association', 'diamond'],
  defaultWidth: 140,
  defaultHeight: 80,
  builder: (c) => diamondGeometry(c.w, c.h),
);

final ShapeDef erWeakRelationship = CustomShapeDef(
  id: 'er.weakRelationship',
  name: 'Weak relationship',
  keywords: const ['weak', 'identifying', 'relationship', 'diamond'],
  defaultWidth: 140,
  defaultHeight: 80,
  builder: (c) {
    final w = c.w, h = c.h;
    final inner = PathData.polygon(diamondPoints(w, h, _doubleBorderGap));
    return diamondGeometry(
      w,
      h,
      details: [ShapeDetail(inner, DetailPaint.stroke)],
    );
  },
);

final ShapeDef erAssociativeEntity = CustomShapeDef(
  id: 'er.associativeEntity',
  name: 'Associative entity',
  keywords: const ['associative', 'junction', 'bridge', 'entity', 'diamond'],
  defaultWidth: 140,
  defaultHeight: 80,
  builder: (c) {
    final w = c.w, h = c.h;
    final diamond = PathData.polygon(diamondPoints(w, h, 0));
    return rectGeometry(
      w,
      h,
      textBox: Rect2.fromLTRB(w / 4, h / 4, w * 3 / 4, h * 3 / 4),
      details: [ShapeDetail(diamond, DetailPaint.stroke)],
    );
  },
);

final ShapeDef erSpecialization = UnitShapeDef(
  id: 'er.specialization',
  name: 'Specialization',
  keywords: const ['specialization', 'isa', 'is a', 'inheritance', 'subtype'],
  defaultWidth: 80,
  defaultHeight: 60,
  outline: 'M0 0 H100 L50 100 Z',
  textBox: const Rect2.fromLTRB(20, 0, 80, 50),
);

final ShapeDef erConstraint = UnitShapeDef(
  id: 'er.constraint',
  name: 'Disjoint or overlap',
  keywords: const ['disjoint', 'overlap', 'constraint', 'circle', 'd', 'o'],
  defaultWidth: 36,
  defaultHeight: 36,
  lockAspect: true,
  outline: circleSvg(50, 50, 50),
);

final List<ShapeDef> erShapes = List.unmodifiable([
  erEntity,
  erWeakEntity,
  erAssociativeEntity,
  erAttribute,
  erKeyAttribute,
  erMultivaluedAttribute,
  erDerivedAttribute,
  erRelationship,
  erWeakRelationship,
  erSpecialization,
  erConstraint,
]);
