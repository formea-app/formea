library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import 'drawio_context.dart';
import 'drawio_html.dart';
import 'drawio_model.dart';
import 'drawio_shapes.dart';
import 'drawio_style.dart';
import 'drawio_vertices.dart';
import 'import_warning.dart';

Map<String, Object?> umlClassProps(
  PageContext ctx,
  RawCell c,
  DrawioStyle s,
  CellBox box,
  NodeId id,
  List<RawCell> rows, {
  required bool hidden,
}) {
  final vis = visualOf(ctx, c, s, 'swimlane');
  final style = vis.textStyle;
  final runs = <TextRun>[
    ...withRunDefaults(
      cellText(ctx, c, s),
      bold: style.bold ? null : false,
      italic: style.italic ? true : null,
      underline: style.underline ? true : null,
      strike: style.strike ? true : null,
    ).runs,
  ];
  final sections = <List<RichText>>[[]];
  final toPage = Affine2.forBox(x: box.x, y: box.y, w: box.w, h: box.h);
  final classBox = CellBox(box.x, box.y, box.w, box.h);
  for (final row in rows) {
    final rs = ctx.styleOf(row);
    final rowBox = classBox.child(
      row.geometry ?? RawGeometry(),
      parentIsVertex: true,
    );
    ctx.placed[row.id] = Placed(
      node: id,
      drawioToPage: Affine2.forBox(
        x: rowBox.x,
        y: rowBox.y,
        w: rowBox.w,
        h: rowBox.h,
      ),
      drawioW: rowBox.w,
      drawioH: rowBox.h,
      ourToPage: toPage,
      ourW: box.w,
      ourH: box.h,
      bindable: true,
    );
    if (drawioShapeName(rs) == 'line') {
      sections.add([]);
      continue;
    }
    final fs = rs.number('fontStyle')?.toInt() ?? 0;
    sections.last.add(
      withRunDefaults(
        cellText(ctx, row, rs),
        bold: fs & 1 != 0 ? true : null,
        italic: fs & 2 != 0 ? true : null,
        underline: fs & 4 != 0 ? true : null,
        strike: fs & 8 != 0 ? true : null,
      ),
    );
  }
  for (final section in sections) {
    runs.add(const TextRun('\n---\n'));
    for (var i = 0; i < section.length; i++) {
      if (i > 0) runs.add(const TextRun('\n'));
      runs.addAll(section[i].runs);
    }
  }
  ctx.placed[c.id] = Placed(
    node: id,
    drawioToPage: toPage,
    drawioW: box.w,
    drawioH: box.h,
    ourToPage: toPage,
    ourW: box.w,
    ourH: box.h,
    bindable: true,
  );
  return ShapeNode.createProps(
    hidden: hidden,
    locked: s.flag('locked'),
    link: ctx.linkOf(c),
    data: ctx.dataOf(c),
    x: box.x,
    y: box.y,
    w: box.w,
    h: box.h,
    opacity: vis.opacity,
    shape: 'uml.class',
    fill: _headerFill(s),
    stroke: vis.stroke,
    shadow: vis.shadow,
    text: RichText(runs),
    textStyle: TextStyleSpec(fontSize: style.fontSize, color: style.color),
    textVAlign: VAlign.top,
    textPadding: vis.padding,
  );
}

Fill _headerFill(DrawioStyle s) {
  final header = parseDrawioColor(s['fillColor']);
  return switch (header.kind) {
    ColorKind.value => SolidFill(header.color!),
    ColorKind.none => Fill.none,
    _ => const SolidFill(ColorValue.white),
  };
}

typedef TableRow = ({RawCell row, List<RawCell> cells});

const int _maxEntityColumns = 3;

List<TableRow>? entityRows(
  PageContext ctx,
  RawCell c,
  DrawioStyle s,
  List<RawCell> Function(String id) childrenOf,
) {
  final kids = childrenOf(c.id);
  if (kids.isEmpty || !ctx.shapes.has('er.entity')) return null;
  if (cellText(ctx, c, s).isEmpty) return null;
  final rows = <TableRow>[];
  for (final row in kids) {
    final cells = childrenOf(row.id);
    if (!row.vertex || cells.isEmpty || cells.length > _maxEntityColumns) {
      return null;
    }
    for (final cell in cells) {
      if (!cell.vertex || childrenOf(cell.id).isNotEmpty) return null;
      final shape = drawioShapeName(ctx.styleOf(cell));
      if (!_textCells.contains(shape)) return null;
    }
    rows.add((row: row, cells: cells));
  }
  return rows;
}

const Set<String> _textCells = {'partialRectangle', 'rectangle', 'text'};

const double _entityPadding = 6;

Map<String, Object?> entityProps(
  PageContext ctx,
  RawCell c,
  DrawioStyle s,
  CellBox box,
  NodeId id,
  List<TableRow> rows, {
  required bool hidden,
}) {
  final vis = visualOf(ctx, c, s, 'swimlane');
  final style = vis.textStyle;
  final size = style.fontSize;
  final line = size * FakeTextMeasurer.lineHeightFactor;
  final rule = size * FakeTextMeasurer.separatorHeightFactor;
  const separator = TextRun('\n---\n');

  final title = withRunDefaults(
    cellText(ctx, c, s),
    bold: style.bold ? null : false,
    italic: style.italic ? true : null,
    underline: style.underline ? true : null,
    strike: style.strike ? true : null,
  );
  final runs = <TextRun>[...title.runs, separator];
  var y = _entityPadding + line * _lines(title) + rule;
  final places = <({double top, double height})>[];
  for (var i = 0; i < rows.length; i++) {
    final text = _rowText(ctx, rows[i].cells);
    final height = line * _lines(text);
    if (text.isEmpty) {
      runs.add(const TextRun(' '));
    } else {
      runs.addAll(text.runs);
    }
    places.add((top: y, height: height));
    y += height;
    if (i == rows.length - 1) break;
    final ruled = ctx.styleOf(rows[i].row)['bottom'] == '1';
    runs.add(ruled ? separator : const TextRun('\n'));
    if (ruled) y += rule;
  }
  final h = roundCoord(y + _entityPadding);
  final toPage = Affine2.forBox(x: box.x, y: box.y, w: box.w, h: h);

  void place(RawCell cell, double top, double height, {bool row = false}) =>
      ctx.placed[cell.id] = Placed(
        node: id,
        drawioToPage: Affine2.forBox(
          x: box.x,
          y: box.y + top,
          w: box.w,
          h: height,
        ),
        drawioW: box.w,
        drawioH: height,
        ourToPage: toPage,
        ourW: box.w,
        ourH: h,
        bindable: true,
        sideways: row,
      );
  place(c, 0, h);
  for (var i = 0; i < rows.length; i++) {
    final (:top, :height) = places[i];
    place(rows[i].row, top, height, row: true);
    for (final cell in rows[i].cells) {
      place(cell, top, height, row: true);
    }
  }
  return ShapeNode.createProps(
    hidden: hidden,
    locked: s.flag('locked'),
    link: ctx.linkOf(c),
    data: ctx.dataOf(c),
    x: box.x,
    y: box.y,
    w: box.w,
    h: h,
    opacity: vis.opacity,
    shape: 'er.entity',
    fill: _headerFill(s),
    stroke: vis.stroke,
    shadow: vis.shadow,
    text: RichText(runs),
    textStyle: TextStyleSpec(fontSize: size, color: style.color),
    textAlign: HAlign.left,
    textVAlign: VAlign.top,
    textPadding: _entityPadding,
  );
}

int _lines(RichText text) =>
    math.max(1, '\n'.allMatches(text.plainText).length + 1);

RichText _rowText(PageContext ctx, List<RawCell> cells) {
  final runs = <TextRun>[];
  for (final cell in cells) {
    final s = ctx.styleOf(cell);
    final text = cellText(ctx, cell, s);
    if (text.plainText.trim().isEmpty) continue;
    if (runs.isNotEmpty) runs.add(const TextRun(' '));
    final fs = s.number('fontStyle')?.toInt() ?? 0;
    runs.addAll(
      withRunDefaults(
        text,
        bold: fs & 1 != 0 ? true : null,
        italic: fs & 2 != 0 ? true : null,
        underline: fs & 4 != 0 ? true : null,
        strike: fs & 8 != 0 ? true : null,
      ).runs,
    );
  }
  return RichText(runs);
}

StrokeSpec? cellStroke(PageContext ctx, RawCell c, DrawioStyle s) {
  final row = ctx.cells[c.parent];
  final table = row == null ? null : ctx.cells[row.parent];
  if (table != null) {
    final ts = ctx.styleOf(table);
    if (drawioShapeName(ts) == 'table') {
      return ts['rowLines'] == '0' && ts['columnLines'] == '0'
          ? StrokeSpec.none
          : visualOf(ctx, table, ts, 'table').stroke;
    }
  }
  final missing = [
    for (final side in const ['top', 'left', 'bottom', 'right'])
      if (s[side] == '0') side,
  ];
  if (missing.length == 4) return StrokeSpec.none;
  if (missing.isNotEmpty) {
    ctx.warn(
      ImportWarningKind.approximatedShape,
      detail: 'partialRectangle',
      cellId: c.id,
    );
  }
  return null;
}
