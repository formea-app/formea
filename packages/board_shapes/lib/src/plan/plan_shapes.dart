library;

import 'package:board_core/board_core.dart';

import 'plan_furniture.dart';
import 'plan_structure.dart';

export 'plan_furniture.dart';
export 'plan_structure.dart';

final List<ShapeDef> planShapes = List.unmodifiable(<ShapeDef>[
  planWall,
  planColumn,
  planDoor,
  planDoubleDoor,
  planSlidingDoor,
  planWindow,
  planStairs,
  planTable,
  planChair,
  planBed,
  planSofa,
  planToilet,
  planSink,
  planBathtub,
  planCounter,
  planDimension,
]);
