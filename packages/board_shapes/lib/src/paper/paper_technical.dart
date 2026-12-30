part of 'paper_template.dart';

final double _sqrt3 = math.sqrt(3);

final class _Engineering extends PaperTemplate {
  const _Engineering();

  @override
  String get id => 'engineering';

  @override
  String get group => 'technical';

  @override
  List<ShapeDetail> build(PaperContext c) {
    const cm = 10 * _mm;
    final fx = _fitSteps(c.width, cm, 8 * _mm);
    final fy = _fitSteps(c.height, cm, 8 * _mm);
    if (fx.count < 1 || fy.count < 1) return const [];
    final fine = PathBuilder(), half = PathBuilder(), whole = PathBuilder();
    final nx = fx.count * 10, ny = fy.count * 10;
    _grid(fine, fx.start, fy.start, nx, ny, _mm, (i) => i % 5 != 0);
    _grid(half, fx.start, fy.start, nx, ny, _mm, (i) => i % 10 == 5);
    _grid(whole, fx.start, fy.start, nx, ny, _mm, (i) => i % 10 == 0);
    return [
      _stroked(fine, _faded(c.line, 0.6), 0.3),
      _stroked(half, c.line, 0.5),
      _stroked(whole, c.strongLine, 0.7),
    ];
  }
}

final class _Isometric extends PaperTemplate {
  const _Isometric();

  @override
  String get id => 'isometric';

  @override
  String get group => 'technical';

  @override
  List<ShapeDetail> build(PaperContext c) {
    const side = 6 * _mm, half = side / 2, minMargin = 8 * _mm;
    final col = side * _sqrt3 / 2;
    var n = ((c.width - 2 * minMargin) / col + 1e-9).floor();
    if (n.isOdd) n--;
    final m = (((c.height - 2 * minMargin) / half - 1) / 2 + 1e-9).floor();
    if (n < 2 || m < 1) return const [];
    final x0 = (c.width - n * col) / 2;
    final y0 = (c.height - (2 * m + 1) * half) / 2;
    final b = PathBuilder();
    void seg(int u0, int v0, int u1, int v1) => b
      ..moveTo(x0 + u0 * col, y0 + v0 * half)
      ..lineTo(x0 + u1 * col, y0 + v1 * half);

    for (var u = 0; u <= n; u++) {
      final t = u.isOdd ? 1 : 0;
      seg(u, t, u, 2 * m + t);
    }
    for (var k = -n; k <= 2 * m; k += 2) {
      final u0 = math.max(0, -k), u1 = math.min(n, 2 * m - k + 1);
      if (u1 > u0) seg(u0, u0 + k, u1, u1 + k);
    }
    for (var k = 2; k <= n + 2 * m; k += 2) {
      final u0 = math.max(0, k - 2 * m - 1), u1 = math.min(n, k);
      if (u1 > u0) seg(u0, k - u0, u1, k - u1);
    }
    return [_stroked(b, c.line, 0.5)];
  }
}

final class _Hex extends PaperTemplate {
  const _Hex();

  @override
  String get id => 'hex';

  @override
  String get group => 'technical';

  @override
  List<ShapeDetail> build(PaperContext c) {
    const s = 5.5 * _mm, minMargin = 8 * _mm;
    final hw = s * _sqrt3;
    final n = ((c.width - 2 * minMargin) / hw + 1e-9).floor();
    final rows =
        ((c.height - 2 * minMargin - 2 * s) / (1.5 * s) + 1e-9).floor() + 1;
    if (n < 2 || rows < 1) return const [];
    final x0 = (c.width - n * hw) / 2;
    final y0 = (c.height - (2 * s + (rows - 1) * 1.5 * s)) / 2;
    final b = PathBuilder();

    for (var r = 0; r < rows; r++) {
      final cy = y0 + s + r * 1.5 * s;
      final count = r.isEven ? n : n - 1;
      final left = x0 + (r.isEven ? 0 : hw / 2);
      final right = left + count * hw;
      b.moveTo(left, cy - s / 2);
      for (var i = 0; i < count; i++) {
        final cx = left + hw / 2 + i * hw;
        b
          ..lineTo(cx, cy - s)
          ..lineTo(cx + hw / 2, cy - s / 2);
      }
      for (var i = 0; i <= count; i++) {
        _vLine(b, left + i * hw, cy - s / 2, cy + s / 2);
      }
      if (r == rows - 1) {
        b.moveTo(left, cy + s / 2);
        for (var i = 0; i < count; i++) {
          final cx = left + hw / 2 + i * hw;
          b
            ..lineTo(cx, cy + s)
            ..lineTo(cx + hw / 2, cy + s / 2);
        }
      } else if (r.isEven) {
        b
          ..moveTo(left, cy + s / 2)
          ..lineTo(left + hw / 2, cy + s)
          ..moveTo(right - hw / 2, cy + s)
          ..lineTo(right, cy + s / 2);
      }
    }
    return [_stroked(b, c.line, 0.5)];
  }
}
