part of 'paper_template.dart';

final class _Blank extends PaperTemplate {
  const _Blank();

  @override
  String get id => PaperTemplates.blank;

  @override
  String get group => 'basic';

  @override
  List<ShapeDetail> build(PaperContext context) => const [];
}

final class _Dots extends PaperTemplate {
  const _Dots();

  @override
  String get id => 'dots';

  @override
  String get group => 'basic';

  @override
  PaperLines? linesOf(PaperContext c) => _squareLines(c, 5 * _mm, 8 * _mm);

  @override
  List<ShapeDetail> build(PaperContext c) {
    const step = 5 * _mm;
    final fx = _fitSteps(c.width, step, 8 * _mm);
    final fy = _fitSteps(c.height, step, 8 * _mm);
    if (fx.count < 1 || fy.count < 1) return const [];
    final b = PathBuilder();
    _dots(b, fx.start, fy.start, fx.count, fy.count, step);
    return [_stroked(b, c.strongLine, _dot)];
  }
}

final class _Grid extends PaperTemplate {
  const _Grid(this.id, this.step, this.minMargin);

  @override
  final String id;

  final double step;

  final double minMargin;

  @override
  String get group => 'basic';

  @override
  PaperLines? linesOf(PaperContext c) => _squareLines(c, step, minMargin);

  @override
  List<ShapeDetail> build(PaperContext c) {
    final fx = _fitSteps(c.width, step, minMargin);
    final fy = _fitSteps(c.height, step, minMargin);
    if (fx.count < 1 || fy.count < 1) return const [];
    final b = PathBuilder();
    _grid(b, fx.start, fy.start, fx.count, fy.count, step);
    return [_stroked(b, c.line, step < 8 * _mm ? 0.5 : _hair)];
  }
}

final class _Ruled extends PaperTemplate {
  const _Ruled(this.id, this.spacing);

  @override
  final String id;

  final double spacing;

  @override
  String get group => 'basic';

  @override
  PaperLines? linesOf(PaperContext c) =>
      (first: _headroom(c), spacing: spacing);

  @override
  List<ShapeDetail> build(PaperContext c) => [
    ShapeDetail.art(
      paperRules(
        c,
        spacing: spacing,
        top: _headroom(c),
        bottomMargin: _footroom(c),
      ),
      stroke: ArtColor(c.line),
      strokeWidth: _hair,
    ),
  ];
}
