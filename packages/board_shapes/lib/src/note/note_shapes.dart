library;

import 'package:board_core/board_core.dart';

import '../dsl.dart';

const double stickyTextMax = 36;

final ShapeDef noteSticky = CustomShapeDef(
  id: 'note.sticky',
  name: 'Sticky note',
  keywords: const ['sticky', 'note', 'post-it', 'idea', 'card'],
  defaultWidth: 200,
  defaultHeight: 200,
  styleRole: StyleRole.note,
  initialProps: Map.unmodifiable({
    K.shadow: true,
    K.tFit: TextFit.shrink.id,
    K.tFitMax: stickyTextMax,
  }),
  builder: (c) => rectGeometry(c.w, c.h),
);

final List<ShapeDef> noteShapes = List.unmodifiable([noteSticky]);
