library;

import 'dart:math' as math;
import 'dart:typed_data';

final class Coverage {
  Coverage(this.left, this.top, this.width, this.height)
    : _acc = Float32List((width + 2) * height);

  final int left;

  final int top;

  final int width;

  final int height;

  final Float32List _acc;
  int _firstRow = 1 << 30, _lastRow = -1;

  int get firstRow => _firstRow;

  int get lastRow => _lastRow;

  void polygon(List<double> xy) {
    final n = xy.length ~/ 2;
    if (n < 2) return;
    var px = xy[2 * n - 2], py = xy[2 * n - 1];
    for (var i = 0; i < n; i++) {
      final x = xy[2 * i], y = xy[2 * i + 1];
      edge(px, py, x, y);
      px = x;
      py = y;
    }
  }

  void edge(double ax, double ay, double bx, double by) {
    if (ay == by) return;
    if (!(ax.isFinite && ay.isFinite && bx.isFinite && by.isFinite)) return;
    var x0 = ax - left, y0 = ay - top, x1 = bx - left, y1 = by - top;
    var dir = 1.0;
    if (y0 > y1) {
      final tx = x0, ty = y0;
      x0 = x1;
      y0 = y1;
      x1 = tx;
      y1 = ty;
      dir = -1.0;
    }
    if (y1 <= 0 || y0 >= height) return;
    final dxdy = (x1 - x0) / (y1 - y0);
    if (y0 < 0) {
      x0 -= y0 * dxdy;
      y0 = 0;
    }
    if (y1 > height) {
      x1 -= (y1 - height) * dxdy;
      y1 = height.toDouble();
    }
    final w = width.toDouble();
    if (x0 >= 0 && x0 <= w && x1 >= 0 && x1 <= w) {
      _raw(x0, y0, x1, y1, dir);
      return;
    }
    var ya = y0;
    final cuts = <double>[];
    if (dxdy != 0) {
      for (final bound in [0.0, w]) {
        final y = y0 + (bound - x0) / dxdy;
        if (y > y0 && y < y1) cuts.add(y);
      }
      if (cuts.length == 2 && cuts[0] > cuts[1]) {
        final t = cuts[0];
        cuts[0] = cuts[1];
        cuts[1] = t;
      }
    }
    cuts.add(y1);
    for (final yb in cuts) {
      if (yb > ya) {
        _raw(
          (x0 + (ya - y0) * dxdy).clamp(0.0, w),
          ya,
          (x0 + (yb - y0) * dxdy).clamp(0.0, w),
          yb,
          dir,
        );
      }
      ya = yb;
    }
  }

  void _raw(double x0, double y0, double x1, double y1, double dir) {
    final a = _acc;
    final stride = width + 2;
    final dxdy = (x1 - x0) / (y1 - y0);
    var x = x0;
    final first = y0.floor();
    final end = math.min(height, y1.ceil());
    if (first < _firstRow) _firstRow = first;
    if (end - 1 > _lastRow) _lastRow = end - 1;
    for (var y = first; y < end; y++) {
      final row = y * stride;
      final dy = math.min(y + 1.0, y1) - math.max(y.toDouble(), y0);
      if (dy <= 0) continue;
      final xNext = x + dxdy * dy;
      final d = dy * dir;
      final xa = x < xNext ? x : xNext;
      final xb = x < xNext ? xNext : x;
      final xaFloor = xa.floorToDouble();
      final xai = xaFloor.toInt();
      final xbCeil = xb.ceilToDouble();
      final xbi = xbCeil.toInt();
      if (xbi <= xai + 1) {
        final mid = 0.5 * (x + xNext) - xaFloor;
        a[row + xai] += d - d * mid;
        a[row + xai + 1] += d * mid;
      } else {
        final s = 1 / (xb - xa);
        final xaf = xa - xaFloor;
        final a0 = 0.5 * s * (1 - xaf) * (1 - xaf);
        final xbf = xb - xbCeil + 1;
        final am = 0.5 * s * xbf * xbf;
        a[row + xai] += d * a0;
        if (xbi == xai + 2) {
          a[row + xai + 1] += d * (1 - a0 - am);
        } else {
          final a1 = s * (1.5 - xaf);
          a[row + xai + 1] += d * (a1 - a0);
          for (var xi = xai + 2; xi < xbi - 1; xi++) {
            a[row + xi] += d * s;
          }
          final a2 = a1 + (xbi - xai - 3) * s;
          a[row + xbi - 1] += d * (1 - a2 - am);
        }
        a[row + xbi] += d * am;
      }
      x = xNext;
    }
  }

  void row(int y, Float32List out, {bool evenOdd = false}) {
    final a = _acc;
    final base = y * (width + 2);
    var sum = 0.0;
    for (var x = 0; x < width; x++) {
      sum += a[base + x];
      var v = sum < 0 ? -sum : sum;
      if (evenOdd) {
        v = v % 2;
        if (v > 1) v = 2 - v;
      } else if (v > 1) {
        v = 1;
      }
      out[x] = v;
    }
  }
}
