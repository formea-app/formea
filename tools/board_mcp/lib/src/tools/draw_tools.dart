library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

import '../args.dart';
import '../failure.dart';
import '../limits.dart';
import '../session.dart';
import 'batch.dart';
import 'read_tools.dart';
import 'tool.dart';

const Map<String, Object?> textProperty = {
  'type': 'string',
  'maxLength': Limits.maxTextLength,
};

const Map<String, Object?> numberProperty = {'type': 'number'};

const Map<String, Object?> _colourProperty = {
  'type': 'string',
  'description': 'A colour as "#rrggbb".',
};

const Map<String, Object?> _endProperty = {
  'description':
      'A node id (the connector attaches to it and follows it), or a free '
      'point {"x": .., "y": ..} in page units.',
  'anyOf': [
    {'type': 'string', 'maxLength': 64},
    {
      'type': 'object',
      'properties': {'x': numberProperty, 'y': numberProperty},
      'required': ['x', 'y'],
    },
  ],
};

List<ToolSpec> drawTools(ToolContext ctx) => [
  ToolSpec(
    name: 'add_shapes',
    title: 'Add shapes and notes',
    description:
        'Adds shapes, sticky notes or text boxes to a page, each with '
        'optional text. "shape" is a library id: "basic.rect", '
        '"basic.roundRect", "basic.ellipse", "basic.diamond", '
        '"note.sticky" (a sticky note), "basic.text" (text without a '
        'frame); list_shapes has the rest. Give x and y (top-left corner, '
        'page units) to place a shape yourself, or leave both out and the '
        'shapes are arranged in a free spot. Returns the new ids, in order.',
    properties: {
      'path': pathProperty,
      'page': pageProperty,
      'shapes': const {
        'type': 'array',
        'minItems': 1,
        'maxItems': Limits.maxItemsPerCall,
        'items': {
          'type': 'object',
          'properties': {
            'shape': {
              'type': 'string',
              'maxLength': 80,
              'description': 'Default "basic.rect".',
            },
            'text': textProperty,
            'x': numberProperty,
            'y': numberProperty,
            'w': numberProperty,
            'h': numberProperty,
            'fill': {
              'type': 'string',
              'description': 'Fill colour as "#rrggbb", or "none".',
            },
            'stroke': _colourProperty,
            'textColor': _colourProperty,
          },
        },
      },
    },
    required: const ['path', 'shapes'],
    run: (a) => _shapes(ctx, a),
  ),
  ToolSpec(
    name: 'add_connectors',
    title: 'Add connectors',
    description:
        'Draws arrows between nodes of one page, each with an optional '
        'label. An end is the id of a shape (from read_document, add_shapes '
        'or add_diagram) or a free point.',
    properties: {
      'path': pathProperty,
      'page': pageProperty,
      'connectors': const {
        'type': 'array',
        'minItems': 1,
        'maxItems': Limits.maxItemsPerCall,
        'items': {
          'type': 'object',
          'properties': {
            'from': _endProperty,
            'to': _endProperty,
            'text': textProperty,
          },
          'required': ['from', 'to'],
        },
      },
    },
    required: const ['path', 'connectors'],
    run: (a) => _connectors(ctx, a),
  ),
];

Map<String, Object?> _style(Args a) => {
  K.fill: ?a.colour('fill', allowNone: true),
  K.stroke: ?a.colour('stroke'),
  K.tColor: ?a.colour('textColor'),
};

Map<String, Object?> _shapes(ToolContext ctx, Args a) {
  final path = a.requiredString('path', max: Limits.maxPathLength);
  final items = a.objects('shapes');
  final specs = [
    for (final item in items)
      (
        shape: item.string('shape', max: 80) ?? 'basic.rect',
        text: item.string('text', max: Limits.maxTextLength, trim: false),
        x: item.number('x'),
        y: item.number('y'),
        w: item.size('w'),
        h: item.size('h'),
        style: _style(item),
      ),
  ];
  for (final (i, s) in specs.indexed) {
    if ((s.x == null) != (s.y == null)) {
      throw ToolFailure('Shape ${i + 1}: give both "x" and "y", or neither.');
    }
  }
  return ctx.mutate(path, 'add_shapes', (s) {
    s.usePage(a.page());
    final c = s.editor;
    final sizes = [
      for (final spec in specs)
        () {
          final def = c.shapes.has(spec.shape)
              ? c.shapes.resolve(spec.shape)
              : c.shapes.fallback;
          return (
            id: def.id,
            w: spec.w ?? def.defaultWidth,
            h: spec.h ?? def.defaultHeight,
          );
        }(),
    ];
    final free = [
      for (final (i, spec) in specs.indexed)
        if (spec.x == null) i,
    ];
    final spots = <int, Vec2>{};
    if (free.isNotEmpty) {
      const gap = 40.0;
      final columns = math.sqrt(free.length).ceil();
      final cellW = free.map((i) => sizes[i].w).reduce(math.max) + gap;
      final cellH = free.map((i) => sizes[i].h).reduce(math.max) + gap;
      final rows = (free.length / columns).ceil();
      final blockW = columns * cellW - gap, blockH = rows * cellH - gap;
      final centre = insertionSpot(c, blockW, blockH);
      for (final (n, i) in free.indexed) {
        spots[i] = Vec2(
          centre.x - blockW / 2 + (n % columns) * cellW,
          centre.y - blockH / 2 + (n ~/ columns) * cellH,
        );
      }
    }
    final batch = NodeBatch(c);
    final ids = <NodeId>[];
    for (final (i, spec) in specs.indexed) {
      final at = spots[i] ?? Vec2(spec.x!, spec.y!);
      final id = batch.id();
      ids.add(id);
      batch.ops.add(
        CreateOp(
          id,
          NodeKind.shape,
          Props(
            c.shapeProps(
              sizes[i].id,
              Rect2.fromLTWH(at.x, at.y, sizes[i].w, sizes[i].h),
              parent: batch.layer,
              order: batch.order(),
              extra: {
                if (spec.text case final t? when t.isNotEmpty)
                  K.text: RichText.plain(t).toJson(),
                ...spec.style,
              },
            ),
          ),
        ),
      );
    }
    c.apply(batch.ops, label: 'Add shapes');
    return {
      'page': s.numberOf(c.pageId),
      'ids': [for (final id in ids) id.value],
      'substituted': {
        for (final (i, spec) in specs.indexed)
          if (sizes[i].id != spec.shape) spec.shape: sizes[i].id,
      },
      if (s.scene.boundsOfAll(ids) case final b?) 'bounds': rectJson(b),
    }..removeWhere((k, v) => v is Map && v.isEmpty);
  });
}

Endpoint _end(DocSession s, Object? raw, int index, String key) {
  String at() => 'Connector ${index + 1}, "$key"';
  switch (raw) {
    case final String id when NodeId.isValid(id):
      final node = s.document.node(NodeId(id));
      if (node == null || s.document.pageOf(node.id)?.id != s.editor.pageId) {
        throw ToolFailure(
          '${at()}: there is no node "$id" on this page. Use an id from '
          'read_document.',
        );
      }
      if (node is! ShapeNode && node is! ImageNode) {
        throw ToolFailure('${at()}: a connector attaches to shapes only.');
      }
      return BoundEndpoint(node.id);
    case final Map<String, Object?> point:
      final p = Args(point);
      final x = p.number('x'), y = p.number('y');
      if (x == null || y == null) {
        throw ToolFailure('${at()}: a point needs "x" and "y".');
      }
      return FreeEndpoint(Vec2(x, y));
    default:
      throw ToolFailure('${at()} must be a node id or a point.');
  }
}

Map<String, Object?> _connectors(ToolContext ctx, Args a) {
  final path = a.requiredString('path', max: Limits.maxPathLength);
  final items = a.objects('connectors');
  final texts = [
    for (final item in items)
      item.string('text', max: Limits.maxTextLength, trim: false) ?? '',
  ];
  return ctx.mutate(path, 'add_connectors', (s) {
    Object? page = a.page();
    if (page == null) {
      for (final item in items) {
        for (final key in const ['from', 'to']) {
          if (item.raw(key) case final String id when NodeId.isValid(id)) {
            page ??= s.document.pageOf(NodeId(id))?.id.value;
          }
        }
      }
    }
    s.usePage(page);
    final c = s.editor;
    final batch = NodeBatch(c);
    final ids = <NodeId>[];
    for (final (i, item) in items.indexed) {
      final from = _end(s, item.raw('from'), i, 'from');
      final to = _end(s, item.raw('to'), i, 'to');
      final id = batch.id();
      ids.add(id);
      batch.ops.add(
        CreateOp(
          id,
          NodeKind.connector,
          Props({
            ...c.connectorProps(
              from,
              to,
              parent: batch.layer,
              extra: {
                if (texts[i].isNotEmpty)
                  K.text: RichText.plain(texts[i]).toJson(),
              },
            ),
            K.order: batch.order(),
          }),
        ),
      );
    }
    c.apply(batch.ops, label: 'Add connectors');
    return {
      'page': s.numberOf(c.pageId),
      'ids': [for (final id in ids) id.value],
    };
  });
}
