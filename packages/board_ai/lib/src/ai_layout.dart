library;

import 'dart:math' as math;

typedef LayoutBox = ({double w, double h, String group});

typedef LayoutResult = ({
  List<({double x, double y})> positions,
  Map<String, ({double left, double top, double right, double bottom})> groups,
  double width,
  double height,
  List<int> layers,
  Map<int, List<({double x, double y})>> detours,
});

const double layoutGapX = 48;

const double layoutGapY = 88;

const double layoutBandGap = 96;

const double layoutChannelGap = 48, layoutLanePitch = 32;

const double _laneLabelRoom = 40;

enum LayoutFlow {
  down,

  up,

  right,

  left;

  bool get sideways => this == right || this == left;
}

LayoutResult layeredLayout(
  List<LayoutBox> boxes,
  List<(int, int)> edges, {
  LayoutFlow flow = LayoutFlow.down,
  double layerGap = layoutGapY,
  double groupHead = 0,
}) {
  if (flow == LayoutFlow.down) return _layeredDown(boxes, edges, layerGap, 0);
  final turned = flow.sideways;
  final r = _layeredDown(
    turned ? [for (final b in boxes) (w: b.h, h: b.w, group: b.group)] : boxes,
    edges,
    layerGap,
    turned ? groupHead : 0,
  );
  final width = turned ? r.height : r.width;
  final height = turned ? r.width : r.height;
  ({double x, double y}) place(
    ({double x, double y}) p, [
    double w = 0,
    double h = 0,
  ]) {
    var x = turned ? p.y : p.x;
    var y = turned ? p.x : p.y;
    if (flow == LayoutFlow.up) y = height - y - h;
    if (flow == LayoutFlow.left) x = width - x - w;
    return (x: x, y: y);
  }

  return (
    positions: [
      for (final (i, p) in r.positions.indexed)
        place(p, boxes[i].w, boxes[i].h),
    ],
    groups: {
      for (final MapEntry(key: name, value: g) in r.groups.entries)
        name: () {
          final a = place((x: g.left, y: g.top));
          final b = place((x: g.right, y: g.bottom));
          return (
            left: math.min(a.x, b.x),
            top: math.min(a.y, b.y),
            right: math.max(a.x, b.x),
            bottom: math.max(a.y, b.y),
          );
        }(),
    },
    width: width,
    height: height,
    layers: r.layers,
    detours: {
      for (final MapEntry(key: i, value: path) in r.detours.entries)
        i: [for (final p in path) place(p)],
    },
  );
}

LayoutResult _layeredDown(
  List<LayoutBox> boxes,
  List<(int, int)> edges,
  double layerGap,
  double head,
) {
  final n = boxes.length;
  if (n == 0) {
    return (
      positions: const [],
      groups: const {},
      width: 0,
      height: 0,
      layers: const [],
      detours: const {},
    );
  }
  final links = <(int, int)>{
    for (final (a, b) in edges)
      if (a != b && a >= 0 && b >= 0 && a < n && b < n) (a, b),
  };

  final out = List.generate(n, (_) => <int>[]);
  for (final (a, b) in links) {
    out[a].add(b);
  }
  final state = List.filled(n, 0);
  final forward = <(int, int)>{};
  void walk(int v) {
    state[v] = 1;
    for (final w in out[v]) {
      if (state[w] == 1) {
        forward.add((w, v));
      } else {
        forward.add((v, w));
        if (state[w] == 0) walk(w);
      }
    }
    state[v] = 2;
  }

  for (var v = 0; v < n; v++) {
    if (state[v] == 0) walk(v);
  }

  final succ = List.generate(n, (_) => <int>[]);
  final pred = List.generate(n, (_) => <int>[]);
  final indegree = List.filled(n, 0);
  for (final (a, b) in forward) {
    succ[a].add(b);
    pred[b].add(a);
    indegree[b]++;
  }
  final layer = List.filled(n, 0);
  final queue = [
    for (var v = 0; v < n; v++)
      if (indegree[v] == 0) v,
  ];
  for (var i = 0; i < queue.length; i++) {
    final v = queue[i];
    for (final w in succ[v]) {
      layer[w] = math.max(layer[w], layer[v] + 1);
      if (--indegree[w] == 0) queue.add(w);
    }
  }
  final layers = layer.fold<int>(0, math.max) + 1;

  final bandOf = <String, int>{};
  for (final b in boxes) {
    bandOf.putIfAbsent(b.group, () => bandOf.length);
  }
  final bands = bandOf.length;
  final cells = List.generate(
    bands,
    (_) => List.generate(layers, (_) => <int>[]),
  );
  for (var v = 0; v < n; v++) {
    cells[bandOf[boxes[v].group]!][layer[v]].add(v);
  }
  final rank = List.filled(n, 0.0);
  void rankAll() {
    for (final band in cells) {
      for (final row in band) {
        for (var i = 0; i < row.length; i++) {
          rank[row[i]] = i.toDouble();
        }
      }
    }
  }

  rankAll();
  for (var sweep = 0; sweep < 2; sweep++) {
    for (final band in cells) {
      for (var l = 1; l < layers; l++) {
        final row = band[l];
        final key = <int, double>{
          for (final v in row)
            v: pred[v].isEmpty
                ? rank[v]
                : pred[v].map((p) => rank[p]).reduce((a, b) => a + b) /
                      pred[v].length,
        };
        row.sort((a, b) {
          final c = key[a]!.compareTo(key[b]!);
          return c != 0 ? c : a.compareTo(b);
        });
        for (var i = 0; i < row.length; i++) {
          rank[row[i]] = i.toDouble();
        }
      }
    }
  }

  double rowWidth(List<int> row) => row.isEmpty
      ? 0
      : row.map((v) => boxes[v].w).reduce((a, b) => a + b) +
            layoutGapX * (row.length - 1);
  final rowHeight = List.filled(layers, 0.0);
  for (var v = 0; v < n; v++) {
    rowHeight[layer[v]] = math.max(rowHeight[layer[v]], boxes[v].h);
  }
  final rowTop = List.filled(layers, 0.0);
  for (var l = 1; l < layers; l++) {
    rowTop[l] = rowTop[l - 1] + rowHeight[l - 1] + layerGap;
  }
  final left = List.filled(n, 0.0);
  final positions = List.filled(n, (x: 0.0, y: 0.0));
  final groupRects =
      <String, ({double left, double top, double right, double bottom})>{};
  var bandLeft = 0.0;
  for (final MapEntry(key: group, value: b) in bandOf.entries) {
    final band = cells[b];
    final widest = band.map(rowWidth).fold<double>(0, math.max);
    for (final row in band) {
      var x = (widest - rowWidth(row)) / 2;
      for (final v in row) {
        left[v] = x;
        x += boxes[v].w + layoutGapX;
      }
    }
    for (var l = 1; l < layers; l++) {
      final row = band[l];
      if (row.isEmpty) continue;
      final wanted = <double>[];
      for (final v in row) {
        final above = [
          for (final p in pred[v])
            if (boxes[p].group == group) left[p] + boxes[p].w / 2,
        ];
        wanted.add(
          above.isEmpty
              ? left[v] + boxes[v].w / 2
              : above.reduce((a, b) => a + b) / above.length,
        );
      }
      var edge = double.negativeInfinity;
      var miss = 0.0;
      for (final (i, v) in row.indexed) {
        left[v] = math.max(wanted[i] - boxes[v].w / 2, edge);
        edge = left[v] + boxes[v].w + layoutGapX;
        miss += wanted[i] - (left[v] + boxes[v].w / 2);
      }
      for (final v in row) {
        left[v] += miss / row.length;
      }
    }
    var least = double.infinity, most = double.negativeInfinity;
    for (final row in band) {
      for (final v in row) {
        least = math.min(least, left[v]);
        most = math.max(most, left[v] + boxes[v].w);
      }
    }
    for (var l = 0; l < layers; l++) {
      for (final v in band[l]) {
        final box = boxes[v];
        final x = bandLeft + left[v] - least;
        final y = rowTop[l] + (rowHeight[l] - box.h) / 2;
        positions[v] = (x: x, y: y);
        final r = groupRects[group];
        groupRects[group] = r == null
            ? (left: x, top: y, right: x + box.w, bottom: y + box.h)
            : (
                left: math.min(r.left, x),
                top: math.min(r.top, y),
                right: math.max(r.right, x + box.w),
                bottom: math.max(r.bottom, y + box.h),
              );
      }
    }
    bandLeft += (most - least) + layoutBandGap + head;
  }
  var width = bandLeft - layoutBandGap - head;
  final height = rowTop.last + rowHeight.last;

  double cx(int v) => positions[v].x + boxes[v].w / 2;
  double cy(int v) => positions[v].y + boxes[v].h / 2;
  bool inTheWay(int a, int b) {
    final lo = math.min(cx(a), cx(b)) - 12, hi = math.max(cx(a), cx(b)) + 12;
    for (var v = 0; v < n; v++) {
      if (layer[v] <= layer[a] || layer[v] >= layer[b]) continue;
      if (positions[v].x < hi && positions[v].x + boxes[v].w > lo) return true;
    }
    return false;
  }

  final candidates = <({int index, int a, int b})>[];
  for (final (i, (a, b)) in edges.indexed) {
    if (!links.contains((a, b))) continue;
    final back = layer[a] > layer[b];
    if (back || (layer[b] - layer[a] > 1 && inTheWay(a, b))) {
      candidates.add((index: i, a: a, b: b));
    }
  }
  candidates.sort((p, q) {
    final c = (layer[p.a] - layer[p.b]).abs().compareTo(
      (layer[q.a] - layer[q.b]).abs(),
    );
    return c != 0 ? c : p.index.compareTo(q.index);
  });
  final detours = <int, List<({double x, double y})>>{};
  final lanes = {true: <(int, int)>[], false: <(int, int)>[]};
  for (final e in candidates) {
    final a = e.a, b = e.b;
    final back = layer[a] > layer[b];
    final lo = math.min(layer[a], layer[b]), hi = math.max(layer[a], layer[b]);
    var spanLeft = double.infinity, spanRight = double.negativeInfinity;
    for (var v = 0; v < n; v++) {
      if (layer[v] < lo || layer[v] > hi) continue;
      spanLeft = math.min(spanLeft, positions[v].x);
      spanRight = math.max(spanRight, positions[v].x + boxes[v].w);
    }
    bool shut(int v, {required bool right}) {
      for (var u = 0; u < n; u++) {
        if (u == v || layer[u] != layer[v]) continue;
        if (right
            ? positions[u].x > positions[v].x
            : positions[u].x < positions[v].x) {
          return true;
        }
      }
      return false;
    }

    double laneX({required bool right}) {
      final taken = lanes[right]!.where((s) => s.$1 <= hi && s.$2 >= lo).length;
      final out = layoutChannelGap + layoutLanePitch * taken;
      return right ? spanRight + out : spanLeft - out - head;
    }

    double cost({required bool right}) {
      final x = laneX(right: right);
      return (cx(a) - x).abs() +
          (cx(b) - x).abs() +
          (shut(a, right: right) ? 10000 : 0) +
          (shut(b, right: right) ? 10000 : 0);
    }

    final toRight = cost(right: true), toLeft = cost(right: false);
    final right = toRight == toLeft ? back : toRight < toLeft;
    final x = laneX(right: right);
    double gap(int v, {required bool below}) => below
        ? rowTop[layer[v]] + rowHeight[layer[v]] + layerGap / 2
        : rowTop[layer[v]] - layerGap / 2;
    final aShut = shut(a, right: right), bShut = shut(b, right: right);
    final ga = gap(a, below: !back), gb = gap(b, below: back);
    if (aShut && bShut && ga == gb) {
      detours[e.index] = [(x: cx(a), y: ga), (x: cx(b), y: gb)];
      continue;
    }
    lanes[right]!.add((lo, hi));
    detours[e.index] = [
      if (aShut) ...[(x: cx(a), y: ga), (x: x, y: ga)] else (x: x, y: cy(a)),
      if (bShut) ...[(x: x, y: gb), (x: cx(b), y: gb)] else (x: x, y: cy(b)),
    ];
  }
  var least = 0.0;
  for (final path in detours.values) {
    for (final p in path) {
      least = math.min(least, p.x - _laneLabelRoom);
      width = math.max(width, p.x + _laneLabelRoom);
    }
  }
  if (least < 0) {
    for (var v = 0; v < n; v++) {
      positions[v] = (x: positions[v].x - least, y: positions[v].y);
    }
    for (final key in groupRects.keys.toList()) {
      final r = groupRects[key]!;
      groupRects[key] = (
        left: r.left - least,
        top: r.top,
        right: r.right - least,
        bottom: r.bottom,
      );
    }
    for (final key in detours.keys.toList()) {
      detours[key] = [for (final p in detours[key]!) (x: p.x - least, y: p.y)];
    }
    width -= least;
  }
  return (
    positions: positions,
    groups: groupRects,
    width: width,
    height: height,
    layers: layer,
    detours: detours,
  );
}
