library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

import 'ai_diagram.dart';
import 'ai_layout.dart';
import 'graph_fit.dart';

bool spreadsLinks(AiDiagram diagram) =>
    diagram.nodes.any((n) => n.shape.isList);

typedef LinkPlaces = ({
  Map<int, double> starts,
  Map<int, double> ends,
  Map<int, List<({double x, double y})>> points,
  int lanes,
});

({Map<int, double> offsets, Map<int, double> room}) linksSideBySide(
  EditorController c,
  AiDiagram diagram,
  Map<String, int> indexOf,
) {
  final bundles = <(int, int), List<int>>{};
  for (final (i, e) in diagram.edges.indexed) {
    final from = indexOf[e.from]!, to = indexOf[e.to]!;
    if (from != to) (bundles[(from, to)] ??= []).add(i);
  }
  final offsets = <int, double>{}, room = <int, double>{};
  for (final MapEntry(key: (from, to), value: links) in bundles.entries) {
    if (links.length < 2) continue;
    final sizes = [
      for (final i in links)
        diagram.flow.sideways
            ? _sideBySideRow
            : math.max(
                _sideBySideColumn,
                labelWidth(c, diagram.edges[i].label) + _sideBySideGap,
              ),
    ];
    final total = sizes.fold<double>(0, (a, b) => a + b);
    var at = -total / 2;
    for (final (k, i) in links.indexed) {
      offsets[i] = at + sizes[k] / 2;
      at += sizes[k];
    }
    for (final end in [from, to]) {
      room[end] = math.max(room[end] ?? 0, total);
    }
  }
  return (offsets: offsets, room: room);
}

const double _sideBySideColumn = 56, _sideBySideRow = 32, _sideBySideGap = 20;

FixedAnchor anchorBeside(
  EditorController c,
  FittedShape spec,
  LayoutFlow flow,
  double offset, {
  required bool out,
}) {
  final box = Rect2.fromLTWH(0, 0, spec.w, spec.h);
  final node = ShapeNode(
    NodeId.root,
    Props({...c.shapeProps(spec.id, box), K.h: spec.h}),
  );
  final sideways = flow.sideways;
  final far = out == (flow == LayoutFlow.down || flow == LayoutFlow.right);
  final along = (sideways ? spec.h : spec.w) / 2 + offset;
  final length = sideways ? spec.w : spec.h;
  double? best;
  for (final line in c.scene.shapeGeometry(node).outline.flatten()) {
    final n = line.points.length;
    for (var i = line.closed ? 0 : 1; i < n; i++) {
      final a = line.points[(i + n - 1) % n], b = line.points[i];
      final (p, q) = sideways ? (a.y, b.y) : (a.x, b.x);
      final (s, t) = sideways ? (a.x, b.x) : (a.y, b.y);
      if (p == q || (along - p) * (along - q) > 0) continue;
      final at = s + (t - s) * (along - p) / (q - p);
      if (best == null || (far ? at > best : at < best)) best = at;
    }
  }
  final across = (best ?? (far ? length : 0)) / length;
  final v = along / (sideways ? spec.h : spec.w);
  return sideways ? FixedAnchor(across, v) : FixedAnchor(v, across);
}

const double _slotColumn = 44, _slotRow = 34, linkLanePitch = 30;

final class LinkSlots {
  LinkSlots(this.c, this.diagram, this.indexOf) {
    final bundles = <(int, int), int>{};
    for (final e in diagram.edges) {
      final pair = (indexOf[e.from]!, indexOf[e.to]!);
      bundles[pair] = (bundles[pair] ?? 0) + 1;
    }
    for (final (i, e) in diagram.edges.indexed) {
      final from = indexOf[e.from]!, to = indexOf[e.to]!;
      if (from == to) continue;
      _sizes[i] = _size(i, alone: bundles[(from, to)] == 1);
      (_out[from] ??= []).add(i);
      (_in[to] ??= []).add(i);
    }
  }

  final EditorController c;

  final AiDiagram diagram;

  final Map<String, int> indexOf;

  final Map<int, double> _sizes = {};
  final Map<int, List<int>> _out = {}, _in = {};

  bool get _sideways => diagram.flow.sideways;

  double _size(int i, {required bool alone}) {
    if (_sideways) return _slotRow;
    final ends = diagram.ends[i];
    return [
      _slotColumn,
      if (!alone) labelWidth(c, diagram.edges[i].label) + _sideBySideGap,
      if (ends != null)
        for (final text in [ends.start, ends.end]) labelWidth(c, text) + 24,
    ].reduce(math.max);
  }

  List<List<int>> _units(List<int> links, {required bool out}) {
    final shared = <int>[];
    final units = <List<int>>[];
    for (final i in links) {
      final style = diagram.styles[i];
      final marker = out ? style?.start : style?.end;
      if (marker != Marker.triangleOpen) {
        units.add([i]);
        continue;
      }
      if (shared.isEmpty) units.add(shared);
      shared.add(i);
    }
    return units;
  }

  double _length(List<List<int>> units) =>
      units.fold(0, (sum, u) => sum + _sizes[u.first]!);

  double roomOn(int node) => math.max(
    _length(_units(_out[node] ?? const [], out: true)),
    _length(_units(_in[node] ?? const [], out: false)),
  );

  LinkPlaces place(List<FittedShape> specs, LayoutResult layout) {
    double middle(int v) => _sideways
        ? layout.positions[v].y + specs[v].h / 2
        : layout.positions[v].x + specs[v].w / 2;
    int other(int i, {required bool out}) =>
        indexOf[out ? diagram.edges[i].to : diagram.edges[i].from]!;
    bool direct(int i) => !layout.detours.containsKey(i);

    Map<int, double> spread(Map<int, List<int>> sides, {required bool out}) {
      final offsets = <int, double>{};
      for (final links in sides.values) {
        final units = _units([...links.where(direct)], out: out);
        double towards(List<int> unit) =>
            unit
                .map((i) => middle(other(i, out: out)))
                .fold<double>(0, (a, b) => a + b) /
            unit.length;
        units.sort((a, b) {
          final by = towards(a).compareTo(towards(b));
          return by != 0 ? by : a.first.compareTo(b.first);
        });
        var at = -_length(units) / 2;
        for (final unit in units) {
          final size = _sizes[unit.first]!;
          for (final i in unit) {
            offsets[i] = at + size / 2;
          }
          at += size;
        }
      }
      return offsets;
    }

    final starts = spread(_out, out: true), ends = spread(_in, out: false);
    for (final i in starts.keys) {
      final from = other(i, out: false), to = other(i, out: true);
      final off = middle(to) + ends[i]! - middle(from) - starts[i]!;
      if (off == 0 || off.abs() > levelSlide) continue;
      double side(int v) => _sideways ? specs[v].h : specs[v].w;
      bool alone(Map<int, List<int>> sides, int v, double offset) =>
          sides[v]!.where(direct).length == 1 && offset.abs() <= side(v) / 4;
      if (alone(_out, from, starts[i]! + off)) {
        starts[i] = starts[i]! + off;
      } else if (alone(_in, to, ends[i]! - off)) {
        ends[i] = ends[i]! - off;
      }
    }
    final points = <int, List<({double x, double y})>>{};
    var most = 1;
    final gaps = <int, List<_Run>>{};
    for (final i in starts.keys) {
      final from = other(i, out: false), to = other(i, out: true);
      final a = middle(from) + starts[i]!, b = middle(to) + ends[i]!;
      if ((a - b).abs() < 1) continue;
      final runs = gaps[layout.layers[from]] ??= [];
      final shares =
          diagram.styles[i]?.start == Marker.triangleOpen ||
          diagram.styles[i]?.end == Marker.triangleOpen;
      runs.add((link: i, from: a, to: b, shares: shares));
    }
    for (final MapEntry(key: row, value: runs) in gaps.entries) {
      final lanes = _lanes(runs);
      final count = lanes.values.fold(0, math.max) + 1;
      if (count < 2) continue;
      most = math.max(most, count);
      final (near, far) = _gap(row, specs, layout);
      for (final run in runs) {
        final at = near + (far - near) * (lanes[run.link]! + 1) / (count + 1);
        points[run.link] = _sideways
            ? [(x: at, y: run.from), (x: at, y: run.to)]
            : [(x: run.from, y: at), (x: run.to, y: at)];
      }
    }
    return (starts: starts, ends: ends, points: points, lanes: most);
  }

  (double, double) _gap(int row, List<FittedShape> specs, LayoutResult layout) {
    var a = (double.infinity, double.negativeInfinity);
    var b = (double.infinity, double.negativeInfinity);
    for (final (v, layer) in layout.layers.indexed) {
      if (layer != row && layer != row + 1) continue;
      final p = layout.positions[v];
      final lo = _sideways ? p.x : p.y;
      final hi = lo + (_sideways ? specs[v].w : specs[v].h);
      (double, double) around((double, double) r) =>
          (math.min(r.$1, lo), math.max(r.$2, hi));
      if (layer == row) {
        a = around(a);
      } else {
        b = around(b);
      }
    }
    return a.$1 < b.$1 ? (a.$2, b.$1) : (a.$1, b.$2);
  }
}

typedef _Run = ({int link, double from, double to, bool shares});

Map<int, int> _lanes(List<_Run> runs) {
  final order = [...runs]
    ..sort((p, q) {
      final right = p.to > p.from;
      if (right != q.to > q.from) return right ? 1 : -1;
      final by = right ? q.from.compareTo(p.from) : p.from.compareTo(q.from);
      return by != 0 ? by : p.link.compareTo(q.link);
    });
  final lanes = <int, int>{};
  final placed = <_Run>[];
  for (final run in order) {
    var lane = 0;
    for (final before in placed) {
      if (run.shares && before.shares) {
        if (run.from == before.from || run.to == before.to) {
          lane = lanes[before.link]!;
          break;
        }
      }
      final clear =
          math.max(run.from, run.to) + 8 < math.min(before.from, before.to) ||
          math.min(run.from, run.to) - 8 > math.max(before.from, before.to);
      if (!clear) lane = math.max(lane, lanes[before.link]! + 1);
    }
    lanes[run.link] = lane;
    placed.add(run);
  }
  return lanes;
}
