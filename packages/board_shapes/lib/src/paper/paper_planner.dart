part of 'paper_template.dart';

double _plannerMargin(PaperContext c) =>
    (math.min(c.width, c.height) * 0.055).clamp(18.0, 34.0);

double _plannerGap(PaperContext c) =>
    (math.min(c.width, c.height) * 0.025).clamp(9.0, 16.0);

bool _isWide(PaperContext c) => c.width > c.height * 1.1;

Rect2 _plannerHeader(PaperContext c, PathBuilder strong) {
  final m = _plannerMargin(c);
  final band = (c.height * 0.075).clamp(38.0, 58.0);
  final ruleY = m + band - 4;
  final right = c.width - m;
  final dateW = ((right - m) * 0.26).clamp(72.0, 150.0);
  final dateH = (band * 0.6).clamp(22.0, 32.0);
  final gap = (band * 0.3).clamp(10.0, 16.0);
  _hLine(strong, m, right - dateW - gap, ruleY);
  strong.addRoundedRect(
    Rect2.fromLTRB(right - dateW, ruleY - dateH, right, ruleY),
    _boxRadius,
  );
  return Rect2.fromLTRB(
    m,
    ruleY + (m * 0.6).clamp(12.0, 18.0),
    right,
    c.height - m,
  );
}

Rect2 _box(PathBuilder strong, PathBuilder rules, Rect2 r) {
  strong.addRoundedRect(r, _boxRadius);
  final strip = (r.height * 0.16).clamp(18.0, 24.0);
  _hLine(rules, r.left, r.right, r.top + strip);
  return Rect2.fromLTRB(r.left, r.top + strip, r.right, r.bottom);
}

void _rows(PathBuilder rules, Rect2 body, double pitch) {
  final n = math.max(1, (body.height / pitch).floor());
  final p = body.height / n;
  for (var k = 1; k < n; k++) {
    _hLine(rules, body.left, body.right, body.top + k * p);
  }
}

void _checklist(
  PathBuilder rules,
  PathBuilder boxes,
  Rect2 body, {
  required bool framed,
}) {
  const pitch = 10 * _mm;
  final n = math.max(1, (body.height / pitch).floor());
  final p = body.height / n;
  final side = (p * 0.42).clamp(8.0, 12.0);
  final inset = framed ? (p * 0.3).clamp(6.0, 9.0) : 0.0;
  for (var k = 1; k <= n; k++) {
    final y = body.top + k * p;
    final box = Rect2.fromLTWH(
      body.left + inset,
      y - p * 0.22 - side,
      side,
      side,
    );
    boxes.addRoundedRect(box, side * 0.22);
    if (!framed || k < n) _hLine(rules, box.right + side * 0.6, body.right, y);
  }
}

final class _Todo extends PaperTemplate {
  const _Todo();

  @override
  String get id => 'todo';

  @override
  String get group => 'planner';

  @override
  List<ShapeDetail> build(PaperContext c) {
    final strong = PathBuilder(), rules = PathBuilder();
    final r = _plannerHeader(c, strong);
    if (_isWide(c)) {
      final gutter = _plannerGap(c) * 2;
      final w = (r.width - gutter) / 2;
      _checklist(
        rules,
        strong,
        Rect2.fromLTWH(r.left, r.top, w, r.height),
        framed: false,
      );
      _checklist(
        rules,
        strong,
        Rect2.fromLTRB(r.right - w, r.top, r.right, r.bottom),
        framed: false,
      );
    } else {
      _checklist(rules, strong, r, framed: false);
    }
    return [
      _stroked(rules, c.line, _hair),
      _stroked(strong, c.strongLine, _frame),
    ];
  }
}

final class _Day extends PaperTemplate {
  const _Day();

  @override
  String get id => 'day';

  @override
  String get group => 'planner';

  @override
  List<ShapeDetail> build(PaperContext c) {
    final strong = PathBuilder(), rules = PathBuilder(), dots = PathBuilder();
    final r = _plannerHeader(c, strong);
    final gap = _plannerGap(c);
    final Rect2 timeline, tasks, notes;
    if (_isWide(c)) {
      final tw = (r.width - 2 * gap) * 0.4;
      final cw = (r.width - 2 * gap - tw) / 2;
      timeline = Rect2.fromLTWH(r.left, r.top, tw, r.height);
      tasks = Rect2.fromLTWH(r.left + tw + gap, r.top, cw, r.height);
      notes = Rect2.fromLTRB(r.right - cw, r.top, r.right, r.bottom);
    } else {
      final tw = (r.width - gap) * 0.56;
      final th = (r.height - gap) * 0.56;
      timeline = Rect2.fromLTWH(r.left, r.top, tw, r.height);
      tasks = Rect2.fromLTRB(r.left + tw + gap, r.top, r.right, r.top + th);
      notes = Rect2.fromLTRB(tasks.left, tasks.bottom + gap, r.right, r.bottom);
    }

    final body = _box(strong, rules, timeline);
    final hours = math.max(6, math.min(16, (body.height / 22).floor()));
    final row = body.height / hours;
    final gx = timeline.left + (timeline.width * 0.17).clamp(24.0, 40.0);
    final tick = math.min(8.0, (timeline.right - gx) * 0.08);
    _vLine(rules, gx, body.top, body.bottom);
    for (var k = 0; k < hours; k++) {
      if (k > 0) {
        _hLine(rules, timeline.left, timeline.right, body.top + k * row);
      }
      _hLine(rules, gx, gx + tick, body.top + (k + 0.5) * row);
    }

    _checklist(rules, strong, _box(strong, rules, tasks), framed: true);
    _dotsIn(dots, _box(strong, rules, notes), 5 * _mm, 6);
    return [
      _stroked(rules, c.line, _hair),
      _stroked(dots, c.strongLine, _dot),
      _stroked(strong, c.strongLine, _frame),
    ];
  }
}

final class _Week extends PaperTemplate {
  const _Week();

  @override
  String get id => 'week';

  @override
  String get group => 'planner';

  @override
  List<ShapeDetail> build(PaperContext c) {
    final strong = PathBuilder(), rules = PathBuilder(), dots = PathBuilder();
    final r = _plannerHeader(c, strong);
    final gap = _plannerGap(c);
    final cols = _isWide(c) ? 4 : 2;
    final rows = 8 ~/ cols;
    final bw = (r.width - (cols - 1) * gap) / cols;
    final bh = (r.height - (rows - 1) * gap) / rows;
    for (var i = 0; i < 8; i++) {
      final box = Rect2.fromLTWH(
        r.left + (i % cols) * (bw + gap),
        r.top + (i ~/ cols) * (bh + gap),
        bw,
        bh,
      );
      final body = _box(strong, rules, box);
      if (i < 7) {
        _rows(rules, body, 7 * _mm);
      } else {
        _dotsIn(dots, body, 5 * _mm, 6);
      }
    }
    return [
      _stroked(rules, c.line, _hair),
      _stroked(dots, c.strongLine, _dot),
      _stroked(strong, c.strongLine, _frame),
    ];
  }
}

final class _Month extends PaperTemplate {
  const _Month();

  @override
  String get id => 'month';

  @override
  String get group => 'planner';

  @override
  List<ShapeDetail> build(PaperContext c) {
    final strong = PathBuilder(), rules = PathBuilder(), tint = PathBuilder();
    final r = _plannerHeader(c, strong);
    final gap = _plannerGap(c);
    final Rect2 grid, rail;
    if (_isWide(c)) {
      final rw = (r.width * 0.22).clamp(110.0, 200.0);
      grid = Rect2.fromLTRB(r.left, r.top, r.right - rw - gap, r.bottom);
      rail = Rect2.fromLTRB(r.right - rw, r.top, r.right, r.bottom);
    } else {
      final rh = (r.height * 0.17).clamp(64.0, 150.0);
      grid = Rect2.fromLTRB(r.left, r.top, r.right, r.bottom - rh - gap);
      rail = Rect2.fromLTRB(r.left, r.bottom - rh, r.right, r.bottom);
    }

    final strip = (grid.height * 0.04).clamp(14.0, 20.0);
    final cw = grid.width / 7;
    final ch = (grid.height - strip) / 6;
    _topRoundedRect(
      tint,
      Rect2.fromLTRB(grid.left, grid.top, grid.right, grid.top + strip),
      _boxRadius,
    );
    for (var i = 1; i < 7; i++) {
      _vLine(rules, grid.left + i * cw, grid.top, grid.bottom);
    }
    for (var j = 0; j < 6; j++) {
      _hLine(rules, grid.left, grid.right, grid.top + strip + j * ch);
    }
    strong.addRoundedRect(grid, _boxRadius);
    _rows(rules, _box(strong, rules, rail), 7 * _mm);
    return [
      ShapeDetail.art(tint.toPath(), fill: ArtColor(_faded(c.line, 0.45))),
      _stroked(rules, c.line, _hair),
      _stroked(strong, c.strongLine, _frame),
    ];
  }
}
