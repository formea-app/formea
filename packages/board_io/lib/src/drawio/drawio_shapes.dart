library;

import 'package:board_core/board_core.dart';

import 'drawio_style.dart';

final class ShapeMapping {
  const ShapeMapping(
    this.id, {
    this.approximate = false,
    this.turn = 0,
    this.upsideDown = false,
  });

  final String id;

  final bool approximate;

  final int turn;

  final bool upsideDown;
}

String drawioShapeName(DrawioStyle style) {
  final shape = style['shape'];
  if (shape == 'mxgraph.mockup.markup.line') return 'line';
  if (shape != null && shape.isNotEmpty) return shape;
  for (final n in style.names) {
    if (_shapes.containsKey(n) || structuralShapeNames.contains(n)) return n;
  }
  return 'rectangle';
}

const Set<String> structuralShapeNames = {
  'group',
  'swimlane',
  'line',
  'image',
  'text',
  'edgeLabel',
  'label',
  'icon',
  'tableRow',
};

ShapeMapping? mapDrawioShape(String name, {required bool rounded}) {
  if (_boxes.contains(name)) {
    return ShapeMapping(rounded ? 'basic.roundRect' : 'basic.rect');
  }
  return _shapes[name];
}

const Set<String> _boxes = {'rectangle', 'rect', 'label', 'icon', 'ext'};

const Map<String, ShapeMapping> _shapes = {
  'text': ShapeMapping('basic.text'),
  'swimlane': ShapeMapping('net.zone'),
  'edgeLabel': ShapeMapping('basic.text'),
  'table': ShapeMapping('basic.rect'),
  'partialRectangle': ShapeMapping('basic.rect'),
  'mxgraph.aws4.group': ShapeMapping('net.zone'),
  'mxgraph.aws4.groupCenter': ShapeMapping('net.zone'),
  'ellipse': ShapeMapping('basic.ellipse'),
  'doubleEllipse': ShapeMapping('basic.ellipse', approximate: true),
  'rhombus': ShapeMapping('basic.diamond'),
  'triangle': ShapeMapping('basic.triangle', turn: 90),
  'hexagon': ShapeMapping('basic.hexagon'),
  'parallelogram': ShapeMapping('basic.parallelogram'),
  'trapezoid': ShapeMapping('basic.trapezoid'),
  'cylinder': ShapeMapping('basic.cylinder'),
  'cylinder2': ShapeMapping('basic.cylinder'),
  'cylinder3': ShapeMapping('basic.cylinder'),
  'datastore': ShapeMapping('flow.database'),
  'cloud': ShapeMapping('basic.cloud'),
  'step': ShapeMapping('basic.chevron'),
  'process': ShapeMapping('flow.predefinedProcess'),
  'process2': ShapeMapping('flow.predefinedProcess'),
  'document': ShapeMapping('flow.document'),
  'note': ShapeMapping('uml.note'),
  'note2': ShapeMapping('uml.note'),
  'card': ShapeMapping('flow.card'),
  'callout': ShapeMapping('basic.callout'),
  'umlActor': ShapeMapping('uml.actor'),
  'umlLifeline': ShapeMapping('uml.lifeline'),
  'mxgraph.basic.cloud_callout': ShapeMapping('basic.cloud', approximate: true),
  'mxgraph.basic.rounded_rectangular_callout': ShapeMapping(
    'basic.callout',
    approximate: true,
  ),
  'mxgraph.basic.rectCallout': ShapeMapping('basic.callout', approximate: true),
  'mxgraph.basic.roundRectCallout': ShapeMapping(
    'basic.callout',
    approximate: true,
  ),
  'mxgraph.cisco.storage.cloud': ShapeMapping('basic.cloud'),
  'mxgraph.cisco19.cloud': ShapeMapping('basic.cloud'),
  'umlFrame': ShapeMapping('uml.frame'),
  'umlBoundary': ShapeMapping('uml.boundary'),
  'umlControl': ShapeMapping('uml.control'),
  'umlEntity': ShapeMapping('uml.entity'),
  'providedRequiredInterface': ShapeMapping(
    'uml.providedInterface',
    approximate: true,
  ),
  'lollipop': ShapeMapping('uml.providedInterface'),
  'requires': ShapeMapping('uml.requiredInterface'),
  'component': ShapeMapping('uml.component'),
  'module': ShapeMapping('uml.component', approximate: true),
  'folder': ShapeMapping('uml.package'),
  'cube': ShapeMapping('basic.cube'),
  'actor': ShapeMapping('net.user'),
  'dataStorage': ShapeMapping('flow.storedData'),
  'internalStorage': ShapeMapping('flow.internalStorage'),
  'delay': ShapeMapping('flow.delay'),
  'display': ShapeMapping('flow.display'),
  'manualInput': ShapeMapping('flow.manualInput'),
  'offPageConnector': ShapeMapping('flow.offPage'),
  'orEllipse': ShapeMapping('flow.or'),
  'sumEllipse': ShapeMapping('flow.summing'),
  'tape': ShapeMapping('flow.document', approximate: true),
  'xor': ShapeMapping('flow.summing', approximate: true),
  'or': ShapeMapping('flow.or', approximate: true),
  'startState': ShapeMapping('uml.initial'),
  'endState': ShapeMapping('uml.final'),
  'umlState': ShapeMapping('uml.state'),
  'mxgraph.sysml.package': ShapeMapping('uml.package'),
  'waypoint': ShapeMapping('basic.ellipse'),
  'mxgraph.arrows2.arrow': ShapeMapping('basic.arrow', approximate: true),
  'mxgraph.basic.rect': ShapeMapping('basic.rect'),
  'mxgraph.gcp2.doubleRect': ShapeMapping('basic.rect'),
  'singleArrow': ShapeMapping('basic.arrow'),
  'doubleArrow': ShapeMapping('basic.doubleArrow'),
  'cross': ShapeMapping('basic.cross'),
  'curlyBracket': ShapeMapping('basic.braceLeft'),
  'mxgraph.basic.star': ShapeMapping('basic.star'),
  'mxgraph.basic.pentagon': ShapeMapping('basic.pentagon'),
  'mxgraph.basic.octagon2': ShapeMapping('basic.octagon'),
  'mxgraph.flowchart.process': ShapeMapping('flow.process'),
  'mxgraph.flowchart.decision': ShapeMapping('flow.decision'),
  'mxgraph.flowchart.terminator': ShapeMapping('flow.terminator'),
  'mxgraph.flowchart.data': ShapeMapping('flow.data'),
  'mxgraph.flowchart.document': ShapeMapping('flow.document'),
  'mxgraph.flowchart.multi-document': ShapeMapping('flow.multiDocument'),
  'mxgraph.flowchart.predefined_process': ShapeMapping(
    'flow.predefinedProcess',
  ),
  'mxgraph.flowchart.manual_input': ShapeMapping('flow.manualInput'),
  'mxgraph.flowchart.preparation': ShapeMapping('flow.preparation'),
  'mxgraph.flowchart.database': ShapeMapping('flow.database'),
  'mxgraph.flowchart.stored_data': ShapeMapping('flow.storedData'),
  'mxgraph.flowchart.internal_storage': ShapeMapping('flow.internalStorage'),
  'mxgraph.flowchart.display': ShapeMapping('flow.display'),
  'mxgraph.flowchart.delay': ShapeMapping('flow.delay'),
  'mxgraph.flowchart.manual_operation': ShapeMapping('flow.manualOperation'),
  'mxgraph.flowchart.on-page_reference': ShapeMapping('flow.connector'),
  'mxgraph.flowchart.off-page_reference': ShapeMapping('flow.offPage'),
  'mxgraph.flowchart.merge_or_storage': ShapeMapping('flow.merge'),
  'mxgraph.flowchart.or': ShapeMapping('flow.or'),
  'mxgraph.flowchart.summing_function': ShapeMapping('flow.summing'),
  'mxgraph.flowchart.card': ShapeMapping('flow.card'),
  'mxgraph.flowchart.annotation_1': ShapeMapping('flow.annotation'),
  'mxgraph.flowchart.annotation_2': ShapeMapping(
    'flow.annotation',
    approximate: true,
  ),
  'mxgraph.flowchart.start_1': ShapeMapping('basic.ellipse'),
  'mxgraph.flowchart.start_2': ShapeMapping('flow.connector'),
  'mxgraph.flowchart.extract_or_measurement': ShapeMapping('basic.triangle'),
  'mxgraph.flowchart.transfer': ShapeMapping('basic.arrow', approximate: true),
  'mxgraph.flowchart.loop_limit': ShapeMapping(
    'basic.octagon',
    approximate: true,
  ),
  'mxgraph.flowchart.paper_tape': ShapeMapping(
    'flow.document',
    approximate: true,
  ),
};

int directionAngle(String? direction) => switch (direction) {
  'south' => 90,
  'west' => 180,
  'north' => 270,
  _ => 0,
};

typedef MarkerMapping = ({Marker marker, bool exact});

MarkerMapping mapDrawioArrow(String name, {required bool filled}) =>
    switch (name) {
      '' || 'none' => (marker: Marker.none, exact: true),
      'classic' || 'classicThin' => (
        marker: filled ? Marker.arrow : Marker.triangleOpen,
        exact: filled,
      ),
      'block' || 'blockThin' => (
        marker: filled ? Marker.triangle : Marker.triangleOpen,
        exact: true,
      ),
      'open' ||
      'openThin' ||
      'openAsync' => (marker: Marker.arrowOpen, exact: true),
      'async' => (marker: Marker.arrowOpen, exact: false),
      'oval' => (
        marker: filled ? Marker.circle : Marker.circleOpen,
        exact: true,
      ),
      'circle' => (marker: Marker.circleOpen, exact: true),
      'circlePlus' => (marker: Marker.circleOpen, exact: false),
      'diamond' || 'diamondThin' => (
        marker: filled ? Marker.diamond : Marker.diamondOpen,
        exact: true,
      ),
      'dash' => (marker: Marker.slash, exact: true),
      'cross' => (marker: Marker.bar, exact: false),
      'ERone' => (marker: Marker.bar, exact: true),
      'ERmandOne' => (marker: Marker.crowOne, exact: true),
      'ERmany' => (marker: Marker.crowMany, exact: true),
      'ERoneToMany' => (marker: Marker.crowOneOrMany, exact: true),
      'ERzeroToOne' => (marker: Marker.crowZeroOrOne, exact: true),
      'ERzeroToMany' => (marker: Marker.crowZeroOrMany, exact: true),
      'halfCircle' => (marker: Marker.arrowOpen, exact: false),
      'box' => (marker: Marker.bar, exact: false),
      'doubleBlock' => (
        marker: filled ? Marker.triangle : Marker.triangleOpen,
        exact: false,
      ),
      _ => (marker: Marker.arrow, exact: false),
    };

RouteKind mapDrawioRoute(DrawioStyle style) {
  if (style.flag('curved')) return RouteKind.curve;
  return switch (style['edgeStyle']) {
    'orthogonalEdgeStyle' ||
    'elbowEdgeStyle' ||
    'entityRelationEdgeStyle' ||
    'segmentEdgeStyle' ||
    'isometricEdgeStyle' ||
    'sideToSideEdgeStyle' ||
    'topToBottomEdgeStyle' => RouteKind.elbow,
    _ => RouteKind.straight,
  };
}

Dash mapDrawioDash(DrawioStyle style) {
  if (!style.flag('dashed')) return Dash.solid;
  final pattern = [
    for (final p in (style['dashPattern'] ?? '').split(RegExp(r'[\s,]+')))
      ?double.tryParse(p),
  ];
  if (pattern.isEmpty) return Dash.dashed;
  final dashes = [for (var i = 0; i < pattern.length; i += 2) pattern[i]];
  if (pattern.length >= 4 && dashes.toSet().length > 1) return Dash.dashDot;
  if (dashes.every((d) => d <= 2)) return Dash.dotted;
  return Dash.dashed;
}
