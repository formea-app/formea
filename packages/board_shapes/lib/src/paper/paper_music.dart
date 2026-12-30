part of 'paper_template.dart';

enum _StaffKind { staff, tab, staffTab }

const double _staffSpace = 7;

const double _tabSpace = 8.5;

const double _innerGap = 3 * _staffSpace;

final class _Staves extends PaperTemplate {
  const _Staves(this.id, this.kind);

  @override
  final String id;

  final _StaffKind kind;

  @override
  String get group => 'music';

  @override
  List<ShapeDetail> build(PaperContext c) {
    const staffH = 4 * _staffSpace, tabH = 5 * _tabSpace;
    final (height, air) = switch (kind) {
      _StaffKind.staff => (staffH, staffH * 1.5),
      _StaffKind.tab => (tabH, tabH * 0.85),
      _StaffKind.staffTab => (staffH + _innerGap + tabH, 42.0),
    };
    final side = (c.width * 0.075).clamp(24.0, 54.0);
    final minTop = (c.height * 0.06).clamp(28.0, 56.0);
    final pitch = height + air;
    final count = ((c.height - 2 * minTop + air) / pitch + 1e-9).floor();
    if (count < 1) return const [];
    final top = (c.height - (count * pitch - air)) / 2;
    final x0 = side, x1 = c.width - side;
    final lines = PathBuilder(), bars = PathBuilder();
    for (var i = 0; i < count; i++) {
      final y = top + i * pitch;
      switch (kind) {
        case _StaffKind.staff:
          _staff(lines, bars, x0, x1, y, 5, _staffSpace);
        case _StaffKind.tab:
          _staff(lines, bars, x0, x1, y, 6, _tabSpace);
        case _StaffKind.staffTab:
          _staff(lines, bars, x0, x1, y, 5, _staffSpace);
          _staff(lines, bars, x0, x1, y + staffH + _innerGap, 6, _tabSpace);
          _vLine(bars, x0, y, y + height);
      }
    }
    return [
      _stroked(lines, c.strongLine, 0.6),
      _stroked(bars, c.strongLine, _frame),
    ];
  }
}

void _staff(
  PathBuilder lines,
  PathBuilder bars,
  double x0,
  double x1,
  double y,
  int count,
  double space,
) {
  for (var i = 0; i < count; i++) {
    _hLine(lines, x0, x1, y + i * space);
  }
  final bottom = y + (count - 1) * space;
  _vLine(bars, x0, y, bottom);
  _vLine(bars, x1, y, bottom);
}
