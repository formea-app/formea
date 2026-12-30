part of 'paper_template.dart';

final class _Cornell extends PaperTemplate {
  const _Cornell();

  @override
  String get id => 'cornell';

  @override
  String get group => 'writing';

  @override
  PaperLines? linesOf(PaperContext c) =>
      (first: _headroom(c) + _writingRule, spacing: _writingRule);

  @override
  List<ShapeDetail> build(PaperContext c) {
    const s = _writingRule;
    final head = _headroom(c);
    final foot = _footroom(c);
    final band = (c.height * 0.2).clamp(4 * s, 7 * s);
    final summary = head + ((c.height - band - head) / s).ceil() * s;
    final cue = (c.width * 0.3).clamp(92.0, 190.0);

    final rules = PathBuilder(), strong = PathBuilder(), margin = PathBuilder();
    for (var k = 1; ; k++) {
      final y = head + k * s;
      if (y > c.height - foot + 1e-6) break;
      if ((y - summary).abs() < 1e-6) continue;
      _hLine(rules, 0, c.width, y);
    }
    _hLine(strong, 0, c.width, head);
    _hLine(strong, 0, c.width, summary);
    _vLine(margin, cue, head, summary);
    return [
      _stroked(rules, c.line, _hair),
      _stroked(margin, c.margin, _marginWidth),
      _stroked(strong, c.strongLine, _frame),
    ];
  }
}

final class _Legal extends PaperTemplate {
  const _Legal();

  @override
  String get id => 'legal';

  @override
  String get group => 'writing';

  static double _head(PaperContext c) => (c.height * 0.12).clamp(60.0, 104.0);

  @override
  PaperLines? linesOf(PaperContext c) =>
      (first: _head(c) + _writingRule, spacing: _writingRule);

  @override
  List<ShapeDetail> build(PaperContext c) {
    const s = _writingRule;
    final head = _head(c);
    final x = (c.width * 0.15).clamp(44.0, 92.0);
    final rules = PathBuilder(), margin = PathBuilder();
    rules.addPath(
      paperRules(c, spacing: s, top: head + s, bottomMargin: _footroom(c)),
    );
    _hLine(margin, 0, c.width, head);
    _vLine(margin, x, 0, c.height);
    _vLine(margin, x + 3, 0, c.height);
    return [
      _stroked(rules, c.line, _hair),
      _stroked(margin, c.margin, _marginWidth),
    ];
  }
}

final class _ColumnOne extends PaperTemplate {
  const _ColumnOne();

  @override
  String get id => 'column.one';

  @override
  String get group => 'writing';

  @override
  PaperLines? linesOf(PaperContext c) =>
      (first: _headroom(c), spacing: _writingRule);

  @override
  List<ShapeDetail> build(PaperContext c) {
    final margin = PathBuilder();
    _vLine(margin, (c.width * 0.13).clamp(40.0, 80.0), 0, c.height);
    return [
      ShapeDetail.art(
        paperRules(
          c,
          spacing: _writingRule,
          top: _headroom(c),
          bottomMargin: _footroom(c),
        ),
        stroke: ArtColor(c.line),
        strokeWidth: _hair,
      ),
      _stroked(margin, c.margin, _marginWidth),
    ];
  }
}

final class _ColumnTwo extends PaperTemplate {
  const _ColumnTwo();

  @override
  String get id => 'column.two';

  @override
  String get group => 'writing';

  @override
  PaperLines? linesOf(PaperContext c) =>
      (first: _headroom(c) + _writingRule, spacing: _writingRule);

  @override
  List<ShapeDetail> build(PaperContext c) {
    const s = _writingRule;
    final head = _headroom(c);
    final side = (c.width * 0.065).clamp(20.0, 42.0);
    final gutter = (c.width * 0.06).clamp(18.0, 36.0);
    final mid = c.width / 2;
    final rules = PathBuilder(), strong = PathBuilder();
    var last = head;
    for (var k = 1; ; k++) {
      final y = head + k * s;
      if (y > c.height - _footroom(c) + 1e-6) break;
      _hLine(rules, side, mid - gutter / 2, y);
      _hLine(rules, mid + gutter / 2, c.width - side, y);
      last = y;
    }
    _vLine(rules, mid, head + s / 2, last);
    _hLine(strong, side, c.width - side, head);
    return [
      _stroked(rules, c.line, _hair),
      _stroked(strong, c.strongLine, _frame),
    ];
  }
}
