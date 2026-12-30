library;

import 'package:board_ai/board_ai.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

EditorController blank([BoardProfile profile = BoardProfile.diagram]) =>
    EditorController(
      document: Document.blank(profile: profile),
      shapes: StandardShapes.registry(),
    );

MermaidError failure(String source) {
  try {
    readMermaid(source);
  } on MermaidError catch (e) {
    return e;
  }
  fail('expected a MermaidError');
}

final class Drawn {
  Drawn(String source, [BoardProfile profile = BoardProfile.diagram])
    : c = blank(profile),
      read = readMermaid(source) {
    before = c.document.revision;
    it = drawMermaid(c, read);
  }

  final EditorController c;

  final MermaidDiagram read;

  late final int before;

  late final DrawnDiagram it;

  List<int> get notDrawn => [for (final l in read.notDrawn) l.line];

  Iterable<ShapeNode> get shapes =>
      it.ids.map(c.document.node).whereType<ShapeNode>();

  Iterable<ShapeNode> get solid => shapes.where(
    (s) => !const {'net.zone', 'uml.frame', 'uml.lifeline'}.contains(s.shape),
  );

  List<ConnectorNode> get links => [
    for (final id in it.connectors) c.document.node(id)! as ConnectorNode,
  ];

  ShapeNode node(String id) => c.document.node(it.elements[id]!)! as ShapeNode;

  ConnectorNode link(String label) =>
      links.firstWhere((l) => l.text.plainText == label);

  String endOf(ConnectorNode link, {required bool start}) {
    final id = ((start ? link.from : link.to) as BoundEndpoint).node;
    return it.elements.entries.firstWhere((e) => e.value == id).key;
  }

  Vec2 at(ConnectorNode link, {required bool start}) =>
      c.scene.endpointPosition(link.id, start: start);

  Set<String> get texts => {
    for (final s in shapes)
      if (!s.text.isEmpty) s.text.plainText,
    for (final k in links)
      for (final t in [k.text, k.textStart, k.textEnd])
        if (!t.isEmpty) t.plainText,
  };

  void expectClear() {
    final all = solid.toList();
    for (final (i, a) in all.indexed) {
      for (final b in all.skip(i + 1)) {
        expect(
          a.box.inflate(-1).overlaps(b.box.inflate(-1)),
          isFalse,
          reason: '${_name(a)} over ${_name(b)}',
        );
      }
    }
    final plates = <(String, Rect2)>[];
    for (final k in links) {
      final ends = {
        for (final e in [k.from, k.to])
          if (e is BoundEndpoint) e.node,
      };
      final points = [
        for (final line in c.scene.routeOf(k.id).path.flatten()) ...line.points,
      ];
      for (final s in all) {
        final own = ends.contains(s.id);
        if (own && !_square.contains(s.shape)) continue;
        final room = s.box.inflate(own ? -4 : -2);
        for (var i = 1; i < points.length; i++) {
          final hit = segmentHits(points[i - 1], points[i], room);
          expect(hit, isFalse, reason: '"${_label(k)}" through ${_name(s)}');
        }
      }
      for (final label in c.scene.labelsOf(k.id)) {
        final text = label.request.text.plainText;
        final room = label.slot == ConnectorLabelSlot.main ? 0.0 : -4.0;
        for (final s in all) {
          expect(
            label.textRect.inflate(room).overlaps(s.box),
            isFalse,
            reason: '"$text" over ${_name(s)}',
          );
        }
        for (final (other, plate) in plates) {
          expect(
            label.textRect.overlaps(plate),
            isFalse,
            reason: '"$text" over "$other"',
          );
        }
        plates.add((text, label.textRect));
      }
    }
  }

  static const Set<String> _square = {
    'basic.rect',
    'uml.class',
    'uml.interface',
    'er.entity',
  };

  static String _name(ShapeNode s) =>
      '${s.shape} "${s.text.plainText.split('\n').first}"';

  String _label(ConnectorNode k) => k.text.plainText;
}

bool segmentHits(Vec2 a, Vec2 b, Rect2 r) {
  var t0 = 0.0, t1 = 1.0;
  bool clip(double p, double q) {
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
  return clip(-dx, a.x - r.left) &&
      clip(dx, r.right - a.x) &&
      clip(-dy, a.y - r.top) &&
      clip(dy, r.bottom - a.y) &&
      t0 < t1;
}
