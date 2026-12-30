library;

import 'package:board_core/board_core.dart';

import '../dsl.dart';
import 'bpmn_marks.dart';

const double _r = 18;

const double _labelWidth = 90;

const double _labelBand = 30;

final Map<String, Object?> _labelProps = Map.unmodifiable({
  ...IconShapeDef.iconLabelProps,
  K.fontSize: 12,
});

List<UnitDetail> _ring(_Kind kind) => [
  UnitDetail.body(circleSvg(_r, _r, _r)),
  if (kind == _Kind.intermediate) UnitDetail.stroke(circleSvg(_r, _r, _r - 3)),
  if (kind == _Kind.end) UnitDetail.solid(ringSvg(_r, _r, _r, _r - 2.6)),
];

enum _Kind { start, intermediate, end }

ShapeDef _event(
  String id,
  String name,
  List<String> keywords,
  _Kind kind, [
  List<UnitDetail> mark = const [],
]) => SymbolShapeDef(
  id: id,
  name: name,
  keywords: ['event', 'bpmn', ...keywords],
  art: [..._ring(kind), ...mark],
  outlineSvg: circleSvg(_r, _r, _r),
  labelHeight: _labelBand,
  defaultWidth: _labelWidth,
  initialProps: _labelProps,
);

final ShapeDef bpmnStartEvent = _event('bpmn.startEvent', 'Start event', const [
  'start',
  'begin',
  'none',
], _Kind.start);

final ShapeDef bpmnStartMessage = _event(
  'bpmn.startMessage',
  'Message start event',
  const ['start', 'message', 'email', 'envelope', 'receive'],
  _Kind.start,
  envelopeMark(_r, _r, solid: false),
);

final ShapeDef bpmnStartTimer = _event(
  'bpmn.startTimer',
  'Timer start event',
  const ['start', 'timer', 'time', 'clock', 'schedule', 'date'],
  _Kind.start,
  clockMark(_r, _r),
);

final ShapeDef bpmnStartError = _event(
  'bpmn.startError',
  'Error start event',
  const ['start', 'error', 'exception', 'fault', 'subprocess'],
  _Kind.start,
  [errorMark(_r, _r, solid: false)],
);

final ShapeDef bpmnIntermediateEvent = _event(
  'bpmn.intermediateEvent',
  'Intermediate event',
  const ['intermediate', 'milestone', 'none'],
  _Kind.intermediate,
);

final ShapeDef bpmnIntermediateMessageCatch = _event(
  'bpmn.intermediateMessageCatch',
  'Message catch event',
  const ['intermediate', 'message', 'catch', 'receive', 'wait', 'envelope'],
  _Kind.intermediate,
  envelopeMark(_r, _r, solid: false),
);

final ShapeDef bpmnIntermediateMessageThrow = _event(
  'bpmn.intermediateMessageThrow',
  'Message throw event',
  const ['intermediate', 'message', 'throw', 'send', 'envelope'],
  _Kind.intermediate,
  envelopeMark(_r, _r, solid: true),
);

final ShapeDef bpmnIntermediateTimer = _event(
  'bpmn.intermediateTimer',
  'Timer event',
  const ['intermediate', 'timer', 'time', 'clock', 'wait', 'delay'],
  _Kind.intermediate,
  clockMark(_r, _r),
);

final ShapeDef bpmnIntermediateError = _event(
  'bpmn.intermediateError',
  'Error boundary event',
  const ['intermediate', 'error', 'boundary', 'catch', 'exception'],
  _Kind.intermediate,
  [errorMark(_r, _r, solid: false)],
);

final ShapeDef bpmnEndEvent = _event('bpmn.endEvent', 'End event', const [
  'end',
  'finish',
  'stop',
  'none',
], _Kind.end);

final ShapeDef bpmnEndMessage = _event(
  'bpmn.endMessage',
  'Message end event',
  const ['end', 'message', 'send', 'envelope'],
  _Kind.end,
  envelopeMark(_r, _r, solid: true),
);

final ShapeDef bpmnEndError = _event(
  'bpmn.endError',
  'Error end event',
  const ['end', 'error', 'throw', 'exception', 'fault'],
  _Kind.end,
  [errorMark(_r, _r, solid: true)],
);

const double _g = 25;

ShapeDef _gateway(
  String id,
  String name,
  List<String> keywords,
  List<UnitDetail> mark,
) {
  final diamond = polygonSvg([_g, 0, 2 * _g, _g, _g, 2 * _g, 0, _g]);
  return SymbolShapeDef(
    id: id,
    name: name,
    keywords: ['gateway', 'bpmn', 'diamond', ...keywords],
    art: [UnitDetail.body(diamond), ...mark],
    outlineSvg: diamond,
    labelHeight: _labelBand,
    defaultWidth: _labelWidth,
    styleRole: StyleRole.surface,
    initialProps: _labelProps,
  );
}

final ShapeDef bpmnExclusiveGateway = _gateway(
  'bpmn.exclusiveGateway',
  'Exclusive gateway',
  const ['exclusive', 'xor', 'decision', 'choice', 'branch', 'or'],
  [UnitDetail.solid(barCrossSvg(_g, _g, 10.5, 2, 45))],
);

final ShapeDef bpmnParallelGateway = _gateway(
  'bpmn.parallelGateway',
  'Parallel gateway',
  const ['parallel', 'and', 'fork', 'join', 'concurrent', 'split'],
  [UnitDetail.solid(barCrossSvg(_g, _g, 12, 2, 0))],
);

final ShapeDef bpmnInclusiveGateway = _gateway(
  'bpmn.inclusiveGateway',
  'Inclusive gateway',
  const ['inclusive', 'or', 'one or more', 'multiple'],
  [UnitDetail.solid(ringSvg(_g, _g, 11.5, 8.5))],
);

final ShapeDef bpmnEventGateway = _gateway(
  'bpmn.eventGateway',
  'Event-based gateway',
  const ['event', 'event-based', 'race', 'wait', 'first'],
  [
    UnitDetail.stroke(circleSvg(_g, _g, 12.5)),
    UnitDetail.stroke(circleSvg(_g, _g, 10)),
    UnitDetail.stroke(regularPolygonSvg(_g, _g + 0.6, 6.2, 5)),
  ],
);
