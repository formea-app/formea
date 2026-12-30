library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

import 'diagram_writer.dart';
import 'drawn_diagram.dart';
import 'sequence_diagram.dart';
import 'sequence_layout.dart';

DrawnDiagram insertSequence(
  EditorController c,
  SequenceDiagram diagram, {
  String label = 'Insert diagram',
}) {
  if (c.textEdit != null) c.commitTextEdit();
  final plan = SequenceLayout(c, diagram);
  final bounds = plan.bounds;
  final titleH = diagram.title.isEmpty
      ? 0.0
      : titleSize(c, diagram.title, bounds.width).height + _titleGap;
  final height = bounds.height + titleH;
  final spot = insertionSpot(c, bounds.width, height);
  final corner = Vec2(spot.x - bounds.width / 2, spot.y - height / 2);
  final by = corner + Vec2(-bounds.left, titleH - bounds.top);
  Rect2 at(Rect2 r) => r.translate(by);

  final w = DiagramWriter(c);
  final extras = <NodeId>[
    if (diagram.title.isNotEmpty) w.title(diagram.title, corner, bounds.width),
  ];
  final boxes = [
    for (final b in plan.boxes)
      w.shape('net.zone', at(b.rect), text: b.name.trim()).id,
  ];
  final lines = <ShapeNode>[];
  final bars = <List<ShapeNode>>[];
  for (final column in plan.columns) {
    final line = w.shape(
      'uml.lifeline',
      at(column.rect),
      parent: column.box < 0 ? null : boxes[column.box],
      text: column.participant.label,
      extra: {
        if (plan.headHeight != SequenceLayout.leastHead)
          K.params: {'head': plan.headHeight},
      },
    );
    lines.add(line);
    bars.add([
      for (final b in column.bars)
        w.shape('uml.activation', at(b.rect), parent: line.id),
    ]);
    for (final b in bars.last) {
      extras.add(b.id);
    }
    if (column.participant.person) {
      final figure = at(plan.figureOf(column));
      extras.add(w.shape('uml.actor', figure, parent: line.id).id);
    }
  }
  final frames = <NodeId>[];
  final notes = <String, NodeId>{};
  for (final item in plan.items) {
    final parent = item.frame < 0 ? null : frames[item.frame];
    switch (item) {
      case PlacedFrame(:final rect, :final kind, :final dividers):
        final id = w
            .shape('uml.frame', at(rect), parent: parent, text: kind)
            .id;
        frames.add(id);
        for (final y in dividers) {
          extras.add(
            w.connector(
              FreeEndpoint(Vec2(rect.left, y) + by),
              FreeEndpoint(Vec2(rect.right, y) + by),
              parent: id,
              extra: _divider,
            ),
          );
        }
        for (final g in item.guards) {
          extras.add(
            w.shape('basic.text', at(g.rect), parent: id, text: g.text).id,
          );
        }
      case PlacedNote(:final rect, :final text):
        notes['[note]${notes.length}'] = w
            .shape('uml.note', at(rect), parent: parent, text: text)
            .id;
    }
  }

  BoundEndpoint end(int i, double y, {required double towards}) {
    final column = plan.columns[i];
    ShapeNode? on;
    for (final (k, b) in column.bars.indexed) {
      if (y > b.rect.top - 1 && y < b.rect.bottom + 1) on = bars[i][k];
    }
    if (on == null && y < column.rect.top + plan.headHeight) {
      final left = towards < column.x;
      return BoundEndpoint(
        lines[i].id,
        anchor: FixedAnchor(
          left ? 0 : 1,
          (y - column.rect.top) / column.rect.height,
        ),
        fallback: Vec2(left ? column.rect.left : column.rect.right, y) + by,
      );
    }
    return messageEnd(
      c.scene,
      on ?? lines[i],
      y + by.y,
      towards: towards + by.x,
    );
  }

  final messages = [
    for (final m in plan.messages)
      w.connector(
        end(m.from, m.y, towards: m.loop > 0 ? _right : plan.columns[m.to].x),
        end(
          m.to,
          m.endY,
          towards: m.loop > 0 ? _right : plan.columns[m.from].x,
        ),
        text: m.message.text,
        extra: {
          K.route: RouteKind.straight.id,
          if (m.message.dashed) K.dash: Dash.dashed.id,
          K.startMarker: m.message.start.id,
          K.endMarker: m.message.end.id,
          if (m.loop > 0)
            K.points: [
              for (final y in [m.y, m.endY])
                [plan.columns[m.from].x + m.loop + by.x, y + by.y],
            ],
        },
      ),
  ];

  c.apply(w.ops, label: label);
  final drawn = DrawnDiagram(
    zones: [...boxes, ...frames],
    elements: {
      for (final (i, column) in plan.columns.indexed)
        column.participant.id: lines[i].id,
      ...notes,
    },
    extras: extras,
    connectors: messages,
  );
  c.select(drawn.ids);
  return drawn;
}

const double _right = double.maxFinite;

const double _titleGap = 16;

final Map<String, Object?> _divider = Map.unmodifiable({
  K.route: RouteKind.straight.id,
  K.dash: Dash.dashed.id,
  K.startMarker: Marker.none.id,
  K.endMarker: Marker.none.id,
});
