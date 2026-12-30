library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

import 'ai_diagram.dart';
import 'ai_layout.dart';
import 'graph_fit.dart';
import 'link_places.dart';

typedef SelfLink = ({FixedAnchor start, FixedAnchor end, List<Vec2> through});

const double _down = 48, _in = 24, _over = 24, _step = 22;

const double _clear = 20;

final class SelfLinks {
  SelfLinks(
    EditorController c,
    AiDiagram diagram,
    Map<String, int> indexOf,
    List<FittedShape> specs,
  ) {
    for (final (i, e) in diagram.edges.indexed) {
      if (e.from != e.to) continue;
      final node = indexOf[e.from]!;
      final spec = specs[node];
      final before = _count[node] = (_count[node] ?? -1) + 1;
      final label = labelWidth(c, e.label) / 2;
      final taken = room[node] ?? (side: 0.0, top: 0.0);
      final top = _over + _step * before;
      final down = _start(spec.h) / (before + 1);
      final back = math.min(spec.w / 2, _in * (before + 1));
      final ends = diagram.ends[i];
      const pad = ConnectorLabel.platePadding;
      final first = labelWidth(c, ends?.start ?? '');
      final last = labelWidth(c, ends?.end ?? '');
      final reach = math.max(
        first == 0
            ? 0.0
            : math.max(ConnectorLabel.endInset, first / 2 + pad + 1) +
                  first / 2 +
                  pad,
        last == 0 ? 0.0 : last + 2 * pad + 1 - back,
      );
      final out =
          taken.side +
          math.max(28, label + math.max(8, label == 0 ? 0 : reach + pad + 1));
      final corner = spec.w + out;
      links[i] = (
        start: anchorBeside(
          c,
          spec,
          LayoutFlow.right,
          down - spec.h / 2,
          out: true,
        ),
        end: anchorBeside(
          c,
          spec,
          LayoutFlow.down,
          spec.w / 2 - back,
          out: false,
        ),
        through: [
          Vec2(corner, down),
          Vec2(corner, -top),
          Vec2(spec.w - back, -top),
        ],
      );
      room[node] = (side: out + label + 4, top: top + 12);
    }
  }

  final Map<int, int> _count = {};

  final Map<int, SelfLink> links = {};

  final Map<int, ({double side, double top})> room = {};
}

double _start(double h) {
  final down = math.min(h * 0.75, _down);
  if ((down - h / 2).abs() >= _clear) return down;
  return h / 2 + _clear < h - 6 ? h / 2 + _clear : h * 0.75;
}
