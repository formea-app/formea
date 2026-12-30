library;

import 'package:board_core/board_core.dart';

import '../args.dart';
import '../limits.dart';
import '../outline.dart';
import '../session.dart';
import 'read_tools.dart';
import 'tool.dart';

const int maxFindings = 40;

const int maxCheckedNodes = 1500;

const double _touch = 2;

const int _quote = 60;

List<ToolSpec> checkTools(ToolContext ctx) => [
  ToolSpec(
    name: 'check_layout',
    title: 'Check a page\'s layout',
    description:
        'Checks one page and reports what makes it hard to read: shapes '
        'that overlap, text that does not fit in its shape, connectors '
        'that run through a shape that is not one of their ends, and '
        'connector labels that lie over a shape. Use it after adding or '
        'moving things, instead of looking at a picture, then fix what it '
        'lists with update_nodes. "ok" is true when it found nothing. '
        'Changes nothing.',
    properties: {'path': pathProperty, 'page': pageProperty},
    required: const ['path'],
    readOnly: true,
    run: (a) => _check(ctx, a),
  ),
];

typedef _Box = ({Node node, Rect2 box});

Rect2 _pageBox(BoxedNode n) =>
    n.toPage.applyToRect(Rect2.fromLTWH(0, 0, n.w, n.h));

Map<String, Object?> _ref(Node n) {
  final text = switch (n) {
    ShapeNode() => n.text.plainText,
    ConnectorNode() => n.text.plainText,
    _ => '',
  };
  return {
    'id': n.id.value,
    if (text.isNotEmpty) 'text': clip(text, _quote).text,
  };
}

bool _holds(Rect2 outer, Rect2 inner) =>
    outer.inflate(1).containsRect(inner) &&
    inner.width * inner.height < 0.9 * outer.width * outer.height;

bool _segmentHits(Vec2 a, Vec2 b, Rect2 r) {
  var t0 = 0.0, t1 = 1.0;
  bool clipTo(double p, double q) {
    if (p == 0) return q >= 0;
    final t = q / p;
    if (p < 0) {
      if (t > t1) return false;
      if (t > t0) t0 = t;
    } else {
      if (t < t0) return false;
      if (t < t1) t1 = t;
    }
    return true;
  }

  final dx = b.x - a.x, dy = b.y - a.y;
  return clipTo(-dx, a.x - r.left) &&
      clipTo(dx, r.right - a.x) &&
      clipTo(-dy, a.y - r.top) &&
      clipTo(dy, r.bottom - a.y) &&
      t0 < t1;
}

Map<String, Object?> _check(ToolContext ctx, Args a) {
  final path = a.requiredString('path', max: Limits.maxPathLength);
  final session = ctx.open(path);
  try {
    final page = session.usePage(a.page());
    return _report(session, page);
  } finally {
    session.dispose();
  }
}

Map<String, Object?> _report(DocSession session, PageNode page) {
  final doc = session.document;
  final scene = session.scene;
  final boxes = <_Box>[];
  final connectors = <ConnectorNode>[];
  var skipped = 0;
  for (final n in contentOf(doc, page.id)) {
    if (boxes.length + connectors.length >= maxCheckedNodes) {
      skipped++;
      continue;
    }
    switch (n) {
      case ShapeNode():
        boxes.add((node: n, box: _pageBox(n)));
      case ImageNode():
        boxes.add((node: n, box: _pageBox(n)));
      case ConnectorNode():
        connectors.add(n);
      default:
    }
  }

  var overlapCount = 0, overflowCount = 0, crossingCount = 0, labelCount = 0;
  final overlaps = <Map<String, Object?>>[];
  final overflows = <Map<String, Object?>>[];
  final crossings = <Map<String, Object?>>[];
  final labels = <Map<String, Object?>>[];

  for (var i = 0; i < boxes.length; i++) {
    for (var j = i + 1; j < boxes.length; j++) {
      final p = boxes[i].box, q = boxes[j].box;
      final both = p.intersection(q);
      if (both == null || both.width <= _touch || both.height <= _touch) {
        continue;
      }
      if (_holds(p, q) || _holds(q, p)) continue;
      overlapCount++;
      if (overlaps.length < maxFindings) {
        overlaps.add({
          'a': _ref(boxes[i].node),
          'b': _ref(boxes[j].node),
          'overlap': rectJson(both),
        });
      }
    }
  }

  for (final (:node, :box) in boxes) {
    if (node is! ShapeNode || node.text.plainText.isEmpty) continue;
    final layout = scene.textLayout(node);
    if (layout == null) continue;
    final room = layout.box, text = layout.contentRect;
    if (room.height < 1 || layout.localBox.top >= box.height - 1) continue;
    if (text.width <= room.width + 1 && text.height <= room.height + 1) {
      continue;
    }
    overflowCount++;
    if (overflows.length < maxFindings) {
      overflows.add({
        ..._ref(node),
        'size': {'w': tidy(box.width), 'h': tidy(box.height)},
        'textNeeds': {'w': tidy(text.width), 'h': tidy(text.height)},
        'textRoom': {'w': tidy(room.width), 'h': tidy(room.height)},
      });
    }
  }

  for (final k in connectors) {
    final route = scene.routeOf(k.id);
    final ends = {
      if (k.from case BoundEndpoint(:final node)) node,
      if (k.to case BoundEndpoint(:final node)) node,
    };
    final lines = route.path.flatten();
    final plates = [for (final l in scene.labelsOf(k.id)) l.plate];
    for (final (:node, :box) in boxes) {
      if (ends.contains(node.id)) continue;
      if (box.contains(route.start) || box.contains(route.end)) continue;
      final inside = box.inflate(-_touch);
      var through = false;
      if (inside.width > 0 && inside.height > 0) {
        for (final line in lines) {
          for (var i = 1; i < line.points.length && !through; i++) {
            through = _segmentHits(line.points[i - 1], line.points[i], inside);
          }
        }
      }
      if (through) {
        crossingCount++;
        if (crossings.length < maxFindings) {
          crossings.add({'connector': _ref(k), 'through': _ref(node)});
        }
      }
      for (final plate in plates) {
        final both = plate.intersection(box);
        if (both == null || both.width <= _touch || both.height <= _touch) {
          continue;
        }
        labelCount++;
        if (labels.length < maxFindings) {
          labels.add({'connector': _ref(k), 'over': _ref(node)});
        }
      }
    }
  }

  final total = overlapCount + overflowCount + crossingCount + labelCount;
  return {
    if (total > 0) 'notice': dataNotice,
    'page': session.numberOf(page.id),
    'ok': total == 0,
    'checked': {'shapes': boxes.length, 'connectors': connectors.length},
    if (skipped > 0) 'notChecked': skipped,
    'counts': {
      'overlappingShapes': overlapCount,
      'textThatDoesNotFit': overflowCount,
      'connectorsThroughShapes': crossingCount,
      'labelsOverShapes': labelCount,
    },
    if (overlaps.isNotEmpty) 'overlappingShapes': overlaps,
    if (overflows.isNotEmpty) 'textThatDoesNotFit': overflows,
    if (crossings.isNotEmpty) 'connectorsThroughShapes': crossings,
    if (labels.isNotEmpty) 'labelsOverShapes': labels,
  };
}
