library;

import 'dart:convert';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

import '../args.dart';
import '../failure.dart';
import '../limits.dart';
import '../session.dart';
import 'read_tools.dart';
import 'tool.dart';

const String protectedFlag = 'allowHandwritingAndPictures';

const Map<String, Object?> _protectedProperty = {
  'type': 'boolean',
  'description':
      'Handwriting ("ink") and pictures ("image") are protected: a call '
      'that touches one fails unless this is true. Set it only when the '
      'person asked, in their own words, to move or remove that '
      'handwriting or picture. Default false.',
};

List<ToolSpec> editTools(ToolContext ctx) => [
  ToolSpec(
    name: 'update_nodes',
    title: 'Change nodes',
    description:
        'Changes existing nodes by id: the text of a shape, note, text '
        'block or connector label; the position (x, y: top-left corner) and '
        'size (w, h) of a shape or image; the colours of a shape or '
        'connector. Only the fields given change. Moving a shape keeps its '
        'connectors attached, and moving a container (a zone, a boundary, a '
        'lane, a frame) without resizing it carries what is in it, except '
        'the nodes this call places itself. All the changes of one call are one step. '
        'Handwriting and pictures are left alone unless "$protectedFlag" is '
        'true: to improve a handwritten page, add typed text beside it or '
        'on a new page (add_text, add_page) and leave what the person '
        'wrote where it is.',
    properties: {
      'path': pathProperty,
      protectedFlag: _protectedProperty,
      'updates': const {
        'type': 'array',
        'minItems': 1,
        'maxItems': Limits.maxItemsPerCall,
        'items': {
          'type': 'object',
          'properties': {
            'id': {'type': 'string', 'maxLength': 64},
            'text': {'type': 'string', 'maxLength': Limits.maxTextLength},
            'x': {'type': 'number'},
            'y': {'type': 'number'},
            'w': {'type': 'number'},
            'h': {'type': 'number'},
            'fill': {
              'type': 'string',
              'description': 'Fill colour as "#rrggbb", or "none".',
            },
            'stroke': {'type': 'string', 'description': '"#rrggbb".'},
            'textColor': {'type': 'string', 'description': '"#rrggbb".'},
          },
          'required': ['id'],
        },
      },
    },
    required: const ['path', 'updates'],
    run: (a) => _update(ctx, a),
  ),
  ToolSpec(
    name: 'delete_nodes',
    title: 'Delete nodes',
    description:
        'Deletes nodes of a document by id (a group or a container goes with '
        'everything in it: see "group" and "in" in read_document). '
        'Connectors attached to a deleted shape stay, with that end '
        'left where it was. One step; undo brings everything back. '
        'Handwriting and pictures (alone or inside a group) are not deleted '
        'unless "$protectedFlag" is true.',
    properties: {
      'path': pathProperty,
      protectedFlag: _protectedProperty,
      'ids': const {
        'type': 'array',
        'minItems': 1,
        'maxItems': Limits.maxItemsPerCall,
        'items': {'type': 'string', 'maxLength': 64},
      },
    },
    required: const ['path', 'ids'],
    destructive: true,
    run: (a) => _delete(ctx, a),
  ),
  ToolSpec(
    name: 'undo',
    title: 'Undo the last change',
    description:
        'Reverts the last change this server made, to the given document '
        'or, without "path", to whichever document it changed last. Call '
        'it again to go further back (the last '
        '${ctx.limits.maxHistoryPerDocument} changes of each document are '
        'kept). Undoing the creation of a document removes it. It refuses '
        'when the document was changed elsewhere in the meantime; '
        'list_versions and restore_version go back then, and to any older '
        'version.',
    properties: {'path': pathProperty},
    destructive: true,
    run: (a) => _undo(ctx, a),
  ),
];

Node _editable(
  DocSession s,
  Object? raw,
  String where, {
  required bool allowProtected,
}) {
  if (raw is! String || !NodeId.isValid(raw)) {
    throw ToolFailure('$where: "id" must be a node id from read_document.');
  }
  final doc = s.document;
  final node = doc.node(NodeId(raw));
  if (node == null || doc.pageOf(node.id) == null) {
    throw ToolFailure('$where: there is no node "$raw" in this document.');
  }
  if (node is DocNode || node is PageNode || node is LayerNode) {
    throw ToolFailure(
      '$where: "$raw" is a ${node.kind}, not something drawn on a page.',
    );
  }
  if (doc.isLocked(node.id)) {
    throw ToolFailure(
      '$where: "$raw" is locked. Leave it as it is, or ask the person to '
      'unlock it.',
    );
  }
  if (!allowProtected) {
    final held = [
      node,
      ...doc.descendantsOf(node.id),
    ].where((n) => n is InkNode || n is ImageNode).firstOrNull;
    if (held != null) throw _protected(where, node, held);
  }
  return node;
}

ToolFailure _protected(String where, Node node, Node held) => ToolFailure(
  '$where: "${node.id.value}" ${identical(held, node) ? 'is' : 'holds'} '
  '${held is InkNode ? 'handwriting' : 'a picture'} a person put there, and '
  'it is protected. Leave it where it is: add typed text beside it or on a '
  'new page instead. Only if the person asked for exactly this, repeat the '
  'call with "$protectedFlag": true.',
);

bool _same(Object? a, Object? b) =>
    a is num && b is num ? a == b : jsonEncode(a) == jsonEncode(b);

Map<String, Object?> _update(ToolContext ctx, Args a) {
  final path = a.requiredString('path', max: Limits.maxPathLength);
  final allowProtected = a.flag(protectedFlag);
  final items = a.objects('updates');
  final changes = [
    for (final item in items)
      (
        id: item.raw('id'),
        text: item.string('text', max: Limits.maxTextLength, trim: false),
        x: item.number('x'),
        y: item.number('y'),
        w: item.size('w'),
        h: item.size('h'),
        fill: item.colour('fill', allowNone: true),
        stroke: item.colour('stroke'),
        textColor: item.colour('textColor'),
      ),
  ];
  return ctx.mutate(path, 'update_nodes', (s) {
    final doc = s.document;
    final ops = <Op>[];
    final seen = <NodeId>{};
    final named = {
      for (final c in changes)
        if (c.id case final String id when NodeId.isValid(id)) NodeId(id),
    };
    final moved = <NodeId>[];
    for (final (i, change) in changes.indexed) {
      final where = 'Update ${i + 1}';
      final node = _editable(
        s,
        change.id,
        where,
        allowProtected: allowProtected,
      );
      if (!seen.add(node.id)) {
        throw ToolFailure('$where: "${node.id.value}" is listed twice.');
      }
      final moves = change.x != null || change.y != null;
      final sizes = change.w != null || change.h != null;
      final restyles =
          change.text != null ||
          change.stroke != null ||
          change.textColor != null;
      if (!moves && !sizes && !restyles && change.fill == null) {
        throw ToolFailure('$where: nothing to change was given.');
      }
      final patch = <String, Object?>{
        if (change.text case final t?) K.text: RichText.plain(t).toJson(),
        K.stroke: ?change.stroke,
        K.tColor: ?change.textColor,
      };
      switch (node) {
        case ShapeNode() || ImageNode():
          if (node is ImageNode && restyles) {
            throw ToolFailure('$where: an image has no text or colours.');
          }
          if (change.fill case final f?) {
            if (node is! ShapeNode) {
              throw ToolFailure('$where: an image has no fill.');
            }
            patch[K.fill] = f;
          }
          patch.removeWhere((k, v) => _same(node.props[k], v));
          final box = node as BoxedNode;
          if (change.x case final x? when x != box.x) patch[K.x] = x;
          if (change.y case final y? when y != box.y) patch[K.y] = y;
          if (change.w case final w? when w != box.w) patch[K.w] = w;
          if (change.h case final h? when h != box.h) patch[K.h] = h;
          if (moves) moved.add(node.id);
          if (moves && !sizes && node is ShapeNode) {
            final plan = TransformPlan.capture(doc, s.scene, [
              node.id,
            ], except: named);
            final held = plan.boxed.values
                .where((n) => n is InkNode || n is ImageNode)
                .firstOrNull;
            if (held != null && !allowProtected) {
              throw _protected(where, node, held);
            }
            final d = Vec2(
              (change.x ?? box.x) - box.x,
              (change.y ?? box.y) - box.y,
            );
            ops.addAll([
              for (final op in plan.translate(d))
                if (op is UpdateOp && !named.contains(op.id)) op,
            ]);
            moved.addAll(plan.roots.skip(1));
          }
          if (node is ShapeNode && patch.isNotEmpty) {
            patch.addAll(
              growPatch(s.scene, ShapeNode(node.id, node.props.merged(patch))),
            );
          }
        case ConnectorNode():
          if (moves || sizes || change.fill != null) {
            throw ToolFailure(
              '$where: a connector has no position, size or fill of its '
              'own. Move the shapes it joins.',
            );
          }
          patch.removeWhere((k, v) => _same(node.props[k], v));
        case GroupNode() || InkNode():
          if (restyles || sizes || change.fill != null) {
            throw ToolFailure(
              node is GroupNode
                  ? '$where: a group can only be moved. Change its members.'
                  : '$where: handwriting can only be moved.',
            );
          }
          if (moves) {
            final frame = node is InkNode
                ? s.scene.boundsOf(node.id)
                : s.scene.frameOf(node.id);
            moved.add(node.id);
            ops.addAll(
              TransformPlan.capture(doc, s.scene, [
                node.id,
              ], except: named).translate(
                Vec2(
                  (change.x ?? frame.left) - frame.left,
                  (change.y ?? frame.top) - frame.top,
                ),
              ),
            );
          }
        default:
          throw ToolFailure(
            '$where: a ${node.kind} cannot be changed here. It can be '
            'deleted with delete_nodes.',
          );
      }
      if (patch.isNotEmpty) ops.add(UpdateOp(node.id, patch));
    }
    s.editor.applyMove(ops, moved, label: 'Edit');
    return {'updated': seen.length};
  });
}

Map<String, Object?> _delete(ToolContext ctx, Args a) {
  final path = a.requiredString('path', max: Limits.maxPathLength);
  final raw = a.list('ids');
  if (raw.isEmpty) throw const ToolFailure('"ids" must name a node.');
  final allowProtected = a.flag(protectedFlag);
  return ctx.mutate(path, 'delete_nodes', (s) {
    final ids = <NodeId>{
      for (final (i, id) in raw.indexed)
        _editable(s, id, 'Id ${i + 1}', allowProtected: allowProtected).id,
    };
    final before = s.document.allNodes.length;
    s.editor.apply(deleteOps(s.document, s.scene, ids), label: 'Delete');
    return {'deleted': before - s.document.allNodes.length};
  });
}

Map<String, Object?> _undo(ToolContext ctx, Args a) {
  final path = a.string('path', max: Limits.maxPathLength);
  final done = ctx.workspace.locked(() => ctx.log.undo(path: path));
  return {
    'path': done.path,
    'undid': done.tool,
    'madeAt': done.at,
    'result': done.removed
        ? 'The document was removed; it had been created by that change.'
        : 'The document is back to how it was before that change.',
    'undoSteps': done.remaining,
  };
}
