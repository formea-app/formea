library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

import 'ai_diagram.dart';
import 'ai_layout.dart';
import 'diagram_writer.dart';
import 'drawn_diagram.dart';
import 'graph_fit.dart';
import 'keep_apart.dart';
import 'link_places.dart';
import 'self_links.dart';

const double _zonePad = 24, _zoneTitle = 28;

const double _titleGap = 16;

const String _zoneShape = 'net.zone';

const double _thickStroke = 3;

const double _maxLayerGap = 260, _labelRoom = 40;

const double _markerRoom = 24;

double _layerGap(EditorController c, AiDiagram diagram) {
  if (!diagram.flow.sideways) return layoutGapY;
  var widest = 0.0;
  for (final (i, e) in diagram.edges.indexed) {
    var width = e.label.isEmpty ? 0.0 : lineWidth(c, e.label);
    if (diagram.ends[i] case final ends?) {
      for (final text in [ends.start, ends.end]) {
        if (text.isNotEmpty) width += labelWidth(c, text) + _markerRoom;
      }
    }
    widest = math.max(widest, width);
  }
  return (widest + _labelRoom).clamp(layoutGapY, _maxLayerGap);
}

LayoutResult _arrange(
  AiDiagram diagram,
  Map<String, int> indexOf,
  List<FittedShape> specs,
  SelfLinks loops,
  double gap, {
  required bool zoned,
}) {
  double side(int i) => loops.room[i]?.side ?? 0;
  double top(int i) => loops.room[i]?.top ?? 0;
  final r = layeredLayout(
    [
      for (final (i, spec) in specs.indexed)
        (
          w: spec.w + 2 * side(i),
          h: spec.reach + 2 * top(i),
          group: diagram.nodes[i].group,
        ),
    ],
    [for (final e in diagram.edges) (indexOf[e.from]!, indexOf[e.to]!)],
    flow: diagram.flow,
    layerGap: gap,
    groupHead: zoned ? _zoneTitle : 0,
  );
  return (
    positions: [
      for (final (i, p) in r.positions.indexed)
        (x: p.x + side(i), y: p.y + top(i)),
    ],
    groups: r.groups,
    width: r.width,
    height: r.height,
    layers: r.layers,
    detours: r.detours,
  );
}

List<Vec2>? _through(
  int i,
  LayoutResult layout,
  LinkPlaces? places,
  SelfLink? loop,
  int from,
) {
  if (loop != null) {
    final p = layout.positions[from];
    return [for (final v in loop.through) v + Vec2(p.x, p.y)];
  }
  final lane = layout.detours[i] ?? places?.points[i];
  return lane == null ? null : [for (final p in lane) Vec2(p.x, p.y)];
}

DrawnDiagram insertAiDiagram(
  EditorController c,
  AiDiagram diagram, {
  String label = 'Create with AI',
}) {
  if (c.textEdit != null) c.commitTextEdit();
  final profile = c.profile.id;
  final indexOf = {
    for (var i = 0; i < diagram.nodes.length; i++) diagram.nodes[i].id: i,
  };
  final slots = spreadsLinks(diagram) ? LinkSlots(c, diagram, indexOf) : null;
  final beside = linksSideBySide(c, diagram, indexOf);
  double roomOn(int i) => slots?.roomOn(i) ?? beside.room[i] ?? 0;
  final specs = [
    for (final (i, n) in diagram.nodes.indexed)
      (n.shape.isList ? fitList : fitShape)(
        c,
        aiShapeFor(n.shape, profile, n.label),
        n.label,
        leastW: diagram.flow.sideways ? 0 : roomOn(i),
        leastH: diagram.flow.sideways ? roomOn(i) : 0,
      ),
  ];
  final loops = SelfLinks(c, diagram, indexOf, specs);
  final groups = {for (final n in diagram.nodes) n.group};
  final withZones =
      (groups.length > 1 || diagram.showsAll) &&
      groups.any((g) => g.isNotEmpty) &&
      c.shapes.resolve(_zoneShape).id == _zoneShape;
  LayoutResult arrange(double gap) =>
      _arrange(diagram, indexOf, specs, loops, gap, zoned: withZones);
  final gap = _layerGap(c, diagram);
  var layout = arrange(gap);
  var places = slots?.place(specs, layout);
  if (places != null && (places.lanes + 1) * linkLanePitch > gap) {
    layout = arrange((places.lanes + 1) * linkLanePitch);
    places = slots!.place(specs, layout);
  }
  final zones = {
    for (final e in layout.groups.entries)
      if (e.key.isNotEmpty) e.key: e.value,
  };
  final title = diagram.showsAll ? diagram.title : '';
  final margin = withZones ? _zonePad : 0.0;
  final totalW = layout.width + 2 * margin;
  final titleH = title.isEmpty
      ? 0.0
      : titleSize(c, title, totalW).height + _titleGap;
  final top = titleH + (withZones ? _zonePad + _zoneTitle : 0.0);
  final totalH = layout.height + top + margin;
  final center = insertionSpot(c, totalW, totalH);
  final corner = Vec2(center.x - totalW / 2, center.y - totalH / 2);
  final origin = corner + Vec2(margin, top);

  final w = DiagramWriter(c);
  final zoneIds = <String, NodeId>{};
  if (withZones) {
    for (final MapEntry(key: name, value: r) in zones.entries) {
      final box = Rect2.fromLTWH(
        origin.x + r.left - _zonePad,
        origin.y + r.top - _zonePad - _zoneTitle,
        r.right - r.left + 2 * _zonePad,
        r.bottom - r.top + 2 * _zonePad + _zoneTitle,
      );
      zoneIds[name] = w.shape(_zoneShape, box, text: name).id;
    }
  }
  final elements = <String, NodeId>{};
  for (final (i, n) in diagram.nodes.indexed) {
    final at = origin + Vec2(layout.positions[i].x, layout.positions[i].y);
    elements[n.id] = w
        .shape(
          specs[i].id,
          Rect2.fromLTWH(at.x, at.y, specs[i].w, specs[i].h),
          parent: zoneIds[n.group],
          text: n.label,
        )
        .id;
  }
  final extras = [if (title.isNotEmpty) w.title(title, corner, totalW)];
  final connectors = <NodeId>[];
  for (final (i, e) in diagram.edges.indexed) {
    final from = indexOf[e.from]!, to = indexOf[e.to]!;
    final detour = layout.detours[i];
    final forward = detour == null && layout.layers[to] > layout.layers[from];
    final under = diagram.flow == LayoutFlow.down && forward
        ? specs[from].under
        : null;
    final aside =
        under != null &&
        (layout.positions[from].x +
                    specs[from].w / 2 -
                    layout.positions[to].x -
                    specs[to].w / 2)
                .abs() >
            specs[to].w / 2;
    Anchor? place(int node, {required bool out}) {
      final offset = places != null
          ? (out ? places.starts : places.ends)[i]
          : forward
          ? beside.offsets[i]
          : null;
      return offset == null
          ? null
          : anchorBeside(c, specs[node], diagram.flow, offset, out: out);
    }

    final loop = loops.links[i];
    final start = loop?.start ?? under ?? place(from, out: true);
    final end =
        loop?.end ??
        (aside ? const FixedAnchor(0.5, 0) : place(to, out: false));
    final style = diagram.styles[i];
    final ends = diagram.ends[i];
    final group = diagram.nodes[from].group;
    BoundEndpoint endpoint(String node, Anchor? anchor) => anchor == null
        ? BoundEndpoint(elements[node]!)
        : BoundEndpoint(elements[node]!, anchor: anchor);
    connectors.add(
      w.connector(
        endpoint(e.from, start),
        endpoint(e.to, end),
        parent: group == diagram.nodes[to].group ? zoneIds[group] : null,
        text: e.label,
        extra: {
          if (style != null) ...{
            if (style.dash != Dash.solid) K.dash: style.dash.id,
            if (style.thick) K.strokeW: _thickStroke,
            K.startMarker: style.start.id,
            K.endMarker: style.end.id,
          },
          if (ends != null) ...{
            if (ends.start.isNotEmpty)
              K.textStart: RichText.plain(ends.start).toJson(),
            if (ends.end.isNotEmpty)
              K.textEnd: RichText.plain(ends.end).toJson(),
          },
          if (_through(i, layout, places, loop, from) case final through?) ...{
            K.route: RouteKind.elbow.id,
            K.points: [
              for (final p in through) [origin.x + p.x, origin.y + p.y],
            ],
          },
        },
      ),
    );
  }
  final step = 'diagram:${elements.values.firstOrNull?.value}';
  c.apply(w.ops, label: label, mergeKey: step);
  keepTextsApart(
    c,
    zones: [...zoneIds.values],
    elements: elements.values,
    connectors: connectors,
    label: label,
    mergeKey: step,
  );
  final drawn = DrawnDiagram(
    zones: [...zoneIds.values],
    elements: elements,
    extras: extras,
    connectors: connectors,
  );
  c.select(drawn.ids);
  return drawn;
}
