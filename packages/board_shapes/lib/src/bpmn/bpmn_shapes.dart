library;

import 'package:board_core/board_core.dart';

import 'bpmn_activities.dart';
import 'bpmn_events.dart';

export 'bpmn_activities.dart';
export 'bpmn_events.dart';

final List<ShapeDef> bpmnShapes = List.unmodifiable(<ShapeDef>[
  bpmnStartEvent,
  bpmnStartMessage,
  bpmnStartTimer,
  bpmnStartError,
  bpmnIntermediateEvent,
  bpmnIntermediateMessageCatch,
  bpmnIntermediateMessageThrow,
  bpmnIntermediateTimer,
  bpmnIntermediateError,
  bpmnEndEvent,
  bpmnEndMessage,
  bpmnEndError,
  bpmnTask,
  bpmnUserTask,
  bpmnServiceTask,
  bpmnSubProcess,
  bpmnExclusiveGateway,
  bpmnParallelGateway,
  bpmnInclusiveGateway,
  bpmnEventGateway,
  bpmnDataObject,
  bpmnDataStore,
  bpmnPool,
  bpmnLane,
  bpmnAnnotation,
]);
