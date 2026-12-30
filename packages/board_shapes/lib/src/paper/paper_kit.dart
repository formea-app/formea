part of 'paper_template.dart';

const double _mm = 72 / 25.4;

const double _hair = 0.6;

const double _frame = 0.9;

const double _marginWidth = 0.8;

const double _dot = 1.5;

const double _writingRule = 8 * _mm;

const double _boxRadius = 4;

({int count, double start}) _fitSteps(
  double extent,
  double step,
  double minMargin,
) {
  final n = math.max(0, ((extent - 2 * minMargin) / step + 1e-9).floor());
  return (count: n, start: (extent - n * step) / 2);
}

PaperLines? _squareLines(PaperContext c, double step, double minMargin) {
  final f = _fitSteps(c.height, step, minMargin);
  final spacing = step < 8 * _mm ? 2 * step : step;
  return f.count < 2 ? null : (first: f.start + spacing, spacing: spacing);
}

double _headroom(PaperContext c) => (c.height * 0.09).clamp(48.0, 76.0);

double _footroom(PaperContext c) => (c.height * 0.045).clamp(24.0, 40.0);

ShapeDetail _stroked(PathBuilder b, ColorValue color, double width) =>
    ShapeDetail.art(b.toPath(), stroke: ArtColor(color), strokeWidth: width);

ColorValue _faded(ColorValue color, double k) =>
    color.withOpacity(color.opacity * k);

void _hLine(PathBuilder b, double x0, double x1, double y) {
  b
    ..moveTo(x0, y)
    ..lineTo(x1, y);
}

void _vLine(PathBuilder b, double x, double y0, double y1) {
  b
    ..moveTo(x, y0)
    ..lineTo(x, y1);
}

void _grid(
  PathBuilder b,
  double x0,
  double y0,
  int nx,
  int ny,
  double step, [
  bool Function(int index)? keep,
]) {
  final x1 = x0 + nx * step, y1 = y0 + ny * step;
  for (var i = 0; i <= nx; i++) {
    if (keep == null || keep(i)) _vLine(b, x0 + i * step, y0, y1);
  }
  for (var j = 0; j <= ny; j++) {
    if (keep == null || keep(j)) _hLine(b, x0, x1, y0 + j * step);
  }
}

void _dots(PathBuilder b, double x0, double y0, int nx, int ny, double step) {
  for (var j = 0; j <= ny; j++) {
    final y = y0 + j * step;
    for (var i = 0; i <= nx; i++) {
      final x = x0 + i * step;
      b
        ..moveTo(x, y)
        ..lineTo(x, y);
    }
  }
}

void _dotsIn(PathBuilder b, Rect2 r, double step, double inset) {
  final fx = _fitSteps(r.width, step, inset);
  final fy = _fitSteps(r.height, step, inset);
  if (fx.count < 1 || fy.count < 1) return;
  _dots(b, r.left + fx.start, r.top + fy.start, fx.count, fy.count, step);
}

void _topRoundedRect(PathBuilder b, Rect2 r, double radius) {
  final rad = math.min(radius, math.min(r.width, r.height) / 2);
  b
    ..moveTo(r.left, r.bottom)
    ..lineTo(r.left, r.top + rad)
    ..arcTo(rad, rad, 0, false, true, r.left + rad, r.top)
    ..lineTo(r.right - rad, r.top)
    ..arcTo(rad, rad, 0, false, true, r.right, r.top + rad)
    ..lineTo(r.right, r.bottom)
    ..close();
}
