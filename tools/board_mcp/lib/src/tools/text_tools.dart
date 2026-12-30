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

List<ToolSpec> textTools(ToolContext ctx) => [
  ToolSpec(
    name: 'add_text',
    title: 'Add typed text',
    description:
        'Writes typed text on a page: one block ("text", with a "style") '
        'or several in one step ("blocks": a title, headings and '
        'paragraphs, written one under the other). On a notebook page it '
        'goes inside the margins, below what the page already holds '
        '(handwriting included), so successive calls write down the page; '
        'when "fitsPage" comes back false the page is full: call add_page '
        'and continue there. Give x, y (and w) to place it yourself, for '
        'instance in the free space beside handwriting that view_page '
        'shows. This is the way to improve a handwritten page: a typed '
        'title, a clean copy or a summary next to what the person wrote, '
        'which stays as it is.',
    properties: {
      'path': pathProperty,
      'page': pageProperty,
      'text': {...textProperty, 'minLength': 1},
      'style': _styleProperty,
      'blocks': {
        'type': 'array',
        'minItems': 1,
        'maxItems': Limits.maxTextBlocks,
        'description': 'Several blocks, top to bottom, instead of "text".',
        'items': {
          'type': 'object',
          'properties': {
            'text': {...textProperty, 'minLength': 1},
            'style': _styleProperty,
          },
          'required': ['text'],
        },
      },
      'x': numberProperty,
      'y': numberProperty,
      'w': numberProperty,
    },
    required: const ['path'],
    run: (a) => _text(ctx, a),
  ),
];

const Map<String, Object?> _styleProperty = {
  'type': 'string',
  'enum': ['body', 'subheading', 'heading', 'title'],
  'description': 'Default "body".',
};

const double _sheetMargin = 48, _textGap = 16;

const double _blockGap = 10;

Map<String, Object?> _style(String? name) => switch (name ?? 'body') {
  'body' => const <String, Object?>{},
  'subheading' => const {K.fontSize: 16.0, K.bold: true},
  'heading' => const {K.fontSize: 20.0, K.bold: true},
  'title' => const {K.fontSize: 28.0, K.bold: true},
  final other => throw ToolFailure(
    'There is no style "$other". Use "body", "subheading", "heading" or '
    '"title".',
  ),
};

({String text, Map<String, Object?> style}) _block(Args a, String where) {
  final text = a.string('text', max: Limits.maxTextLength, trim: false) ?? '';
  if (text.trim().isEmpty) throw ToolFailure('$where"text" is required.');
  return (text: text, style: _style(a.string('style', max: 20)));
}

Map<String, Object?> _text(ToolContext ctx, Args a) {
  final path = a.requiredString('path', max: Limits.maxPathLength);
  final many = a.has('blocks');
  if (many && (a.has('text') || a.has('style'))) {
    throw const ToolFailure(
      'Give "text" (with "style") or "blocks", not both.',
    );
  }
  final blocks = many
      ? [
          for (final (i, b)
              in a.objects('blocks', max: Limits.maxTextBlocks).indexed)
            _block(b, 'Block ${i + 1}: '),
        ]
      : [_block(a, '')];
  final x = a.number('x'), y = a.number('y'), w = a.size('w');
  if ((x == null) != (y == null)) {
    throw const ToolFailure('Give both "x" and "y", or neither.');
  }
  return ctx.mutate(path, 'add_text', (s) {
    final page = s.usePage(a.page());
    final c = s.editor;
    final paper = page.paperRect;
    final width = w ?? (paper == null ? 320.0 : paper.width - 2 * _sheetMargin);
    final batch = NodeBatch(c);
    final made = [
      for (final b in blocks)
        c.shapeProps(
          'basic.text',
          Rect2.fromLTWH(0, 0, width, 40),
          parent: batch.layer,
          order: batch.order(),
          extra: {K.text: RichText.plain(b.text).toJson(), ...b.style},
        ),
    ];
    final heights = [
      for (final props in made)
        switch (props[K.h]) {
          final num h => h.toDouble(),
          _ => 40.0,
        },
    ];
    final total =
        heights.fold<double>(0, (sum, h) => sum + h) +
        _blockGap * (heights.length - 1);
    final Vec2 at;
    if (x != null && y != null) {
      at = Vec2(x, y);
    } else if (paper != null) {
      final content = s.scene.boundsOfAll([
        for (final n in s.document.descendantsOf(page.id))
          if (n is! LayerNode && !s.document.isHidden(n.id)) n.id,
      ]);
      final top = paper.top + _sheetMargin;
      at = Vec2(
        paper.left + _sheetMargin,
        content == null ? top : math.max(top, content.bottom + _textGap),
      );
    } else {
      final centre = insertionSpot(c, width, total);
      at = Vec2(centre.x - width / 2, centre.y - total / 2);
    }
    final written = <Map<String, Object?>>[];
    var top = at.y;
    for (final (i, props) in made.indexed) {
      props[K.x] = at.x;
      props[K.y] = top;
      final id = batch.id();
      batch.ops.add(CreateOp(id, NodeKind.shape, Props(props)));
      written.add({
        'id': id.value,
        ...rectJson(Rect2.fromLTWH(at.x, top, width, heights[i])),
      });
      top += heights[i] + _blockGap;
    }
    c.apply(batch.ops, label: 'Add text');
    final box = Rect2.fromLTWH(at.x, at.y, width, total);
    return {
      'page': s.numberOf(c.pageId),
      if (many) 'blocks': written else 'id': written.single['id'],
      ...rectJson(box),
      if (paper != null)
        'fitsPage': box.bottom <= paper.bottom - _sheetMargin / 2,
    };
  });
}
