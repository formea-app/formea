library;

import 'dart:math' as math;

import '../document/document.dart';
import '../geometry/affine2.dart';
import '../geometry/vec2.dart';
import '../model/node.dart';
import '../scene/connector_labels.dart';
import '../scene/scene_geometry.dart';
import '../text/text_measurer.dart';
import '../util/ids.dart';
import '../values/rich_text.dart';
import 'text_search.dart';

final class PlacedText {
  const PlacedText({required this.node, required this.text, this.slot});

  final NodeId node;

  final ConnectorLabelSlot? slot;

  final String text;
}

List<PlacedText> textsOnPage(Document document, NodeId page) {
  final shapes = <ShapeNode>[];
  final labels = <PlacedText>[];
  for (final n in document.descendantsOf(page)) {
    switch (n) {
      case ShapeNode() when !n.text.isEmpty && !document.isHidden(n.id):
        shapes.add(n);
      case ConnectorNode() when !document.isHidden(n.id):
        for (final (slot, text) in [
          (ConnectorLabelSlot.start, n.textStart),
          (ConnectorLabelSlot.main, n.text),
          (ConnectorLabelSlot.end, n.textEnd),
        ]) {
          if (text.isEmpty) continue;
          labels.add(PlacedText(node: n.id, slot: slot, text: text.plainText));
        }
      default:
    }
  }
  shapes.sort((a, b) {
    final y = a.y.compareTo(b.y);
    if (y != 0) return y;
    final x = a.x.compareTo(b.x);
    return x != 0 ? x : a.id.value.compareTo(b.id.value);
  });
  return [
    for (final s in shapes) PlacedText(node: s.id, text: s.text.plainText),
    ...labels,
  ];
}

List<List<List<Vec2>>> matchQuads(
  SceneGeometry scene,
  PlacedText place,
  String query,
) {
  final node = scene.document.node(place.node);
  final TextLayoutResult result;
  final Vec2 origin;
  final Affine2 toPage;
  switch (node) {
    case ShapeNode():
      final layout = scene.textLayout(node);
      final box = scene.boxOf(node.id);
      if (layout == null || box == null) return const [];
      result = layout.result;
      origin = layout.origin;
      toPage = layout.frame.then(box.toPage);
    case ConnectorNode():
      ConnectorLabel? label;
      for (final l in scene.labelsOf(node.id)) {
        if (l.slot == place.slot) label = l;
      }
      if (label == null) return const [];
      result = label.result;
      origin = label.origin;
      toPage = Affine2.identity;
    default:
      return const [];
  }
  return [
    for (final spans in _spansOf(result, query, scene.textMeasurer))
      [
        for (final (line, left, right) in spans)
          [
            for (final (x, y) in [
              (left, line.top),
              (right, line.top),
              (right, line.top + line.height),
              (left, line.top + line.height),
            ])
              toPage.apply(Vec2(origin.x + x, origin.y + y)),
          ],
      ],
  ];
}

List<List<(LaidOutLine, double, double)>> _spansOf(
  TextLayoutResult result,
  String query,
  TextMeasurer measurer,
) {
  final text = StringBuffer();
  final starts = <int>[];
  for (final line in result.lines) {
    if (starts.isNotEmpty) text.write('\n');
    starts.add(text.length);
    for (final r in line.runs) {
      text.write(r.text);
    }
  }
  final all = text.toString();
  final found = findInText(all, query);
  return [
    for (final match in found.isEmpty ? [(start: 0, end: all.length)] : found)
      _linesOf(result, starts, match, measurer),
  ].where((spans) => spans.isNotEmpty).toList();
}

List<(LaidOutLine, double, double)> _linesOf(
  TextLayoutResult result,
  List<int> starts,
  TextMatch match,
  TextMeasurer measurer,
) {
  final out = <(LaidOutLine, double, double)>[];
  for (var i = 0; i < result.lines.length; i++) {
    if (starts[i] >= match.end) break;
    if (i + 1 < starts.length && starts[i + 1] <= match.start) continue;
    final line = result.lines[i];
    var at = starts[i];
    var left = double.infinity, right = double.negativeInfinity;
    for (final r in line.runs) {
      final from = math.max(match.start - at, 0);
      final to = math.min(match.end - at, r.text.length);
      if (from < to) {
        left = math.min(left, r.x + _advance(r, from, measurer));
        right = math.max(right, r.x + _advance(r, to, measurer));
      }
      at += r.text.length;
    }
    if (left < right) out.add((line, left, right));
  }
  return out;
}

double _advance(LaidOutRun r, int index, TextMeasurer measurer) {
  if (index <= 0) return 0;
  if (index >= r.text.length) return r.width;
  double width(String s) => measurer
      .layout(TextLayoutRequest(text: RichText.plain('$s|'), style: r.style))
      .width;
  final whole = width(r.text) - width('');
  if (whole <= 0) return r.width * index / r.text.length;
  final part = (width(r.text.substring(0, index)) - width('')) / whole;
  return r.width * part.clamp(0.0, 1.0);
}
