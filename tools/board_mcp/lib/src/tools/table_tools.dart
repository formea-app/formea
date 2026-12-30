library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

import '../args.dart';
import '../failure.dart';
import '../limits.dart';
import 'batch.dart';
import 'draw_tools.dart';
import 'read_tools.dart';
import 'tool.dart';

const int maxTableRows = 40, maxTableColumns = 12, maxCellText = 400;

const double _minColumn = 72, _maxColumn = 280, _minRow = 36;

const double _cellPadX = 12, _cellPadY = 8;

const String _headerFill = '#eef1f5';

const List<String> stickyColours = [
  'yellow',
  'orange',
  'pink',
  'purple',
  'blue',
  'green',
  'gray',
];

const double _noteGap = 24;

List<ToolSpec> tableTools(ToolContext ctx) => [
  ToolSpec(
    name: 'add_table',
    title: 'Add a table',
    description:
        'Adds a table to a page: "rows" is a list of rows, each a list of '
        'cell texts. Every cell is a real shape; columns and rows are sized '
        'to their text and the cells are grouped, so the table moves as one '
        'and stays aligned. The first row is drawn as a header unless '
        '"header" is false. Give x and y (top-left corner, page units) to '
        'place it, or leave both out and it goes in a free spot. At most '
        '$maxTableRows rows, $maxTableColumns columns and '
        '${Limits.maxItemsPerCall} cells. Returns the id of every cell, '
        'row by row.',
    properties: {
      'path': pathProperty,
      'page': pageProperty,
      'rows': const {
        'type': 'array',
        'minItems': 1,
        'maxItems': maxTableRows,
        'items': {
          'type': 'array',
          'maxItems': maxTableColumns,
          'items': {'type': 'string', 'maxLength': maxCellText},
        },
      },
      'header': const {
        'type': 'boolean',
        'description': 'Whether the first row is a header. Default true.',
      },
      'x': numberProperty,
      'y': numberProperty,
    },
    required: const ['path', 'rows'],
    run: (a) => _table(ctx, a),
  ),
  ToolSpec(
    name: 'add_sticky_notes',
    title: 'Add sticky notes',
    description:
        'Adds many sticky notes at once, arranged in a tidy grid: ideas '
        'from a brainstorm, tasks, a retrospective. Each note is its text '
        'and, optionally, a colour (${stickyColours.join(', ')}); notes of '
        'one colour read as one group. Give "columns" to choose the width '
        'of the grid, and x and y (top-left corner, page units) to place '
        'it, or leave them out and it goes in a free spot. Returns the new '
        'ids, in order.',
    properties: {
      'path': pathProperty,
      'page': pageProperty,
      'notes': const {
        'type': 'array',
        'minItems': 1,
        'maxItems': Limits.maxItemsPerCall,
        'items': {
          'type': 'object',
          'properties': {
            'text': textProperty,
            'color': {
              'type': 'string',
              'maxLength': 16,
              'description': 'One of the colour names. Default "yellow".',
            },
          },
          'required': ['text'],
        },
      },
      'columns': const {
        'type': 'integer',
        'minimum': 1,
        'maximum': 12,
        'description': 'Notes per row. Default: a roughly square grid.',
      },
      'x': numberProperty,
      'y': numberProperty,
    },
    required: const ['path', 'notes'],
    run: (a) => _notes(ctx, a),
  ),
];

Vec2? _corner(Args a) {
  final x = a.number('x'), y = a.number('y');
  if ((x == null) != (y == null)) {
    throw const ToolFailure('Give both "x" and "y", or neither.');
  }
  return x == null ? null : Vec2(x, y!);
}

Map<String, Object?> _table(ToolContext ctx, Args a) {
  final path = a.requiredString('path', max: Limits.maxPathLength);
  final raw = a.list('rows', max: maxTableRows);
  if (raw.isEmpty) {
    throw const ToolFailure('"rows" must have at least one row.');
  }
  final rows = <List<String>>[];
  for (final (r, row) in raw.indexed) {
    if (row is! List<Object?>) {
      throw ToolFailure('Row ${r + 1} of "rows" must be a list of texts.');
    }
    if (row.length > maxTableColumns) {
      throw ToolFailure(
        'Row ${r + 1} has ${row.length} cells; a table has at most '
        '$maxTableColumns columns.',
      );
    }
    rows.add([
      for (final (i, cell) in row.indexed)
        switch (cell) {
          null => '',
          final String s when s.length <= maxCellText => s.trim(),
          final String _ => throw ToolFailure(
            'Row ${r + 1}, cell ${i + 1} is longer than $maxCellText '
            'characters.',
          ),
          final num n => '$n',
          final bool b => '$b',
          _ => throw ToolFailure('Row ${r + 1}, cell ${i + 1} must be a text.'),
        },
    ]);
  }
  final columns = rows.map((r) => r.length).fold<int>(0, math.max);
  if (columns == 0) {
    throw const ToolFailure('"rows" has no cell.');
  }
  if (rows.length * columns > Limits.maxItemsPerCall) {
    throw ToolFailure(
      'The table has ${rows.length * columns} cells; at most '
      '${Limits.maxItemsPerCall} fit in one call.',
    );
  }
  for (final row in rows) {
    row.addAll(List.filled(columns - row.length, ''));
  }
  final header = a.flag('header', fallback: true);
  final corner = _corner(a);

  return ctx.mutate(path, 'add_table', (s) {
    s.usePage(a.page());
    final c = s.editor;
    final measurer = c.scene.textMeasurer;
    TextLayoutResult measure(String text, bool bold, double maxWidth) =>
        measurer.layout(
          TextLayoutRequest(
            text: RichText.plain(text),
            style: TextStyleSpec(
              fontSize: TextStyleSpec.shapeFontSize,
              bold: bold,
            ),
            maxWidth: maxWidth,
          ),
        );
    bool isHeader(int r) => header && r == 0;
    final widths = [
      for (var col = 0; col < columns; col++)
        (rows.indexed
                    .map(
                      (e) => e.$2[col].isEmpty
                          ? 0.0
                          : measure(
                              e.$2[col],
                              isHeader(e.$1),
                              double.infinity,
                            ).width,
                    )
                    .fold<double>(0, math.max) +
                2 * _cellPadX +
                2)
            .clamp(_minColumn, _maxColumn)
            .ceilToDouble(),
    ];
    final heights = [
      for (final (r, row) in rows.indexed)
        (row.indexed
                    .map(
                      (e) => e.$2.isEmpty
                          ? 0.0
                          : measure(
                              e.$2,
                              isHeader(r),
                              widths[e.$1] - 2 * _cellPadX,
                            ).height,
                    )
                    .fold<double>(0, math.max) +
                2 * _cellPadY)
            .clamp(_minRow, double.infinity)
            .ceilToDouble(),
    ];
    final totalW = widths.reduce((x, y) => x + y);
    final totalH = heights.reduce((x, y) => x + y);
    final origin =
        corner ??
        () {
          final centre = insertionSpot(c, totalW, totalH);
          return Vec2(centre.x - totalW / 2, centre.y - totalH / 2);
        }();

    final batch = NodeBatch(c);
    final table = batch.id();
    batch.ops.add(
      CreateOp(
        table,
        NodeKind.group,
        Props(
          GroupNode.createProps(
            parent: batch.layer,
            order: batch.order(),
            name: 'Table',
          ),
        ),
      ),
    );
    final orders = FractionalIndex.nBetween(null, null, rows.length * columns);
    final cells = <List<NodeId>>[];
    var y = origin.y;
    for (final (r, row) in rows.indexed) {
      final ids = <NodeId>[];
      var x = origin.x;
      for (final (col, text) in row.indexed) {
        final id = batch.id();
        ids.add(id);
        batch.ops.add(
          CreateOp(
            id,
            NodeKind.shape,
            Props(
              c.shapeProps(
                'basic.rect',
                Rect2.fromLTWH(x, y, widths[col], heights[r]),
                parent: table,
                order: orders[r * columns + col],
                extra: {
                  if (text.isNotEmpty) K.text: RichText.plain(text).toJson(),
                  K.tPad: _cellPadY,
                  if (isHeader(r)) ...{K.bold: true, K.fill: _headerFill},
                },
              ),
            ),
          ),
        );
        x += widths[col];
      }
      cells.add(ids);
      y += heights[r];
    }
    c.apply(batch.ops, label: 'Add table');
    return {
      'page': s.numberOf(c.pageId),
      'table': table.value,
      'rows': rows.length,
      'columns': columns,
      'cells': [
        for (final row in cells) [for (final id in row) id.value],
      ],
      'bounds': rectJson(Rect2.fromLTWH(origin.x, origin.y, totalW, totalH)),
    };
  });
}

Map<String, Object?> _notes(ToolContext ctx, Args a) {
  final path = a.requiredString('path', max: Limits.maxPathLength);
  final items = a.objects('notes');
  final notes = [
    for (final (i, item) in items.indexed)
      (
        text: item.string('text', max: Limits.maxTextLength, trim: false) ?? '',
        colour: () {
          final name = item.string('color', max: 16)?.toLowerCase();
          if (name == null) return 0;
          final at = stickyColours.indexOf(name == 'grey' ? 'gray' : name);
          if (at < 0) {
            throw ToolFailure(
              'Note ${i + 1}: "color" must be one of '
              '${stickyColours.join(', ')}.',
            );
          }
          return at;
        }(),
      ),
  ];
  final columns =
      a.integer('columns', min: 1, max: 12) ??
      math.min(6, math.sqrt(notes.length).ceil());
  final corner = _corner(a);
  final longest = notes.map((n) => n.text.length).fold<int>(0, math.max);
  final side = longest > 320
      ? 280.0
      : longest > 140
      ? 220.0
      : 160.0;

  return ctx.mutate(path, 'add_sticky_notes', (s) {
    s.usePage(a.page());
    final c = s.editor;
    final rows = (notes.length / columns).ceil();
    final used = math.min(columns, notes.length);
    final blockW = used * side + (used - 1) * _noteGap;
    final blockH = rows * side + (rows - 1) * _noteGap;
    final origin =
        corner ??
        () {
          final centre = insertionSpot(c, blockW, blockH);
          return Vec2(centre.x - blockW / 2, centre.y - blockH / 2);
        }();
    final palette = c.profile.style.stickyPalette;
    final batch = NodeBatch(c);
    final ids = <NodeId>[];
    for (final (i, note) in notes.indexed) {
      final id = batch.id();
      ids.add(id);
      batch.ops.add(
        CreateOp(
          id,
          NodeKind.shape,
          Props(
            c.shapeProps(
              'note.sticky',
              Rect2.fromLTWH(
                origin.x + (i % columns) * (side + _noteGap),
                origin.y + (i ~/ columns) * (side + _noteGap),
                side,
                side,
              ),
              parent: batch.layer,
              order: batch.order(),
              extra: {
                if (note.text.isNotEmpty)
                  K.text: RichText.plain(note.text).toJson(),
                if (note.colour < palette.length)
                  K.fill: palette[note.colour].toHex(),
              },
            ),
          ),
        ),
      );
    }
    c.apply(batch.ops, label: 'Add sticky notes');
    return {
      'page': s.numberOf(c.pageId),
      'ids': [for (final id in ids) id.value],
      'columns': used,
      'rows': rows,
      'bounds': rectJson(Rect2.fromLTWH(origin.x, origin.y, blockW, blockH)),
    };
  });
}
