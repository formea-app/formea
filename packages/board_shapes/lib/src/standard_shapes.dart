library;

import 'package:board_core/board_core.dart';

import 'basic/basic_shapes.dart';
import 'bpmn/bpmn_shapes.dart';
import 'c4/c4_shapes.dart';
import 'elec/elec_shapes.dart';
import 'er/er_shapes.dart';
import 'flow/flow_shapes.dart';
import 'logic/logic_shapes.dart';
import 'net/net_icons.dart';
import 'note/note_shapes.dart';
import 'pid/pid_shapes.dart';
import 'plan/plan_shapes.dart';
import 'registry.dart';
import 'stencil/missing_icon.dart';
import 'ui/ui_shapes.dart';
import 'uml/uml_shapes.dart';

abstract final class StandardShapes {
  static final ShapeLibrary basic = ShapeLibrary(
    id: 'basic',
    name: 'Basic shapes',
    group: 'General',
    shapes: basicShapes,
  );

  static final ShapeLibrary note = ShapeLibrary(
    id: 'note',
    name: 'Sticky notes',
    group: 'General',
    shapes: noteShapes,
  );

  static final ShapeLibrary flow = ShapeLibrary(
    id: 'flow',
    name: 'Flowchart',
    group: 'Software',
    shapes: flowShapes,
  );

  static final ShapeLibrary uml = ShapeLibrary(
    id: 'uml',
    name: 'UML',
    group: 'Software',
    shapes: umlShapes,
  );

  static final ShapeLibrary er = ShapeLibrary(
    id: 'er',
    name: 'Entity relationship',
    group: 'Software',
    shapes: erShapes,
  );

  static final ShapeLibrary net = ShapeLibrary(
    id: 'net',
    name: 'Network and infrastructure',
    group: 'Network',
    shapes: netShapes,
  );

  static final ShapeLibrary c4 = ShapeLibrary(
    id: 'c4',
    name: 'C4 model',
    group: 'Software',
    shapes: c4Shapes,
  );

  static final ShapeLibrary bpmn = ShapeLibrary(
    id: 'bpmn',
    name: 'BPMN',
    group: 'Business',
    shapes: bpmnShapes,
  );

  static final ShapeLibrary ui = ShapeLibrary(
    id: 'ui',
    name: 'Wireframes',
    group: 'Design',
    shapes: uiShapes,
  );

  static final ShapeLibrary elec = ShapeLibrary(
    id: 'elec',
    name: 'Electrical',
    group: 'Engineering',
    shapes: elecShapes,
  );

  static final ShapeLibrary logic = ShapeLibrary(
    id: 'logic',
    name: 'Logic gates',
    group: 'Engineering',
    shapes: logicShapes,
  );

  static final ShapeLibrary pid = ShapeLibrary(
    id: 'pid',
    name: 'Process (P&ID)',
    group: 'Engineering',
    shapes: pidShapes,
  );

  static final ShapeLibrary plan = ShapeLibrary(
    id: 'plan',
    name: 'Floor plan',
    group: 'Engineering',
    shapes: planShapes,
  );

  static final List<ShapeLibrary> libraries = List.unmodifiable([
    basic,
    note,
    flow,
    uml,
    er,
    net,
    c4,
    bpmn,
    ui,
    elec,
    logic,
    pid,
    plan,
  ]);

  static ShapeDef get fallback => basicRect;

  static MapShapeRegistry registry() => MapShapeRegistry(
    libraries: libraries,
    fallback: basicRect,
    standIn: missingIcon,
  );
}
