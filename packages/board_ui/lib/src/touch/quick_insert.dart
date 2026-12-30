library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';

import '../dock/shape_browser.dart';
import '../l10n/generated/board_l10n.dart';
import '../library/shape_search.dart';
import '../library/shape_tile.dart';
import '../menu/menu_parts.dart';
import '../theme/board_theme.dart';
import '../widgets/board_search_field.dart';
import '../widgets/buttons.dart';
import '../widgets/sheet.dart';
import 'chrome_scope.dart';

List<String> frequentShapeIds(
  EditorController c, {
  int count = 8,
  Endpoint? beside,
}) {
  final circuit = _circuitLibrary(c, beside);
  final uses = <String, int>{};
  for (final n in c.document.allNodes) {
    if (n is ShapeNode &&
        c.shapes.has(n.shape) &&
        (circuit == null || c.shapes.resolve(n.shape).library == circuit)) {
      uses.update(n.shape, (v) => v + 1, ifAbsent: () => 1);
    }
  }
  final used = uses.keys.toList()..sort((a, b) => uses[b]!.compareTo(uses[a]!));
  final out = <String>[...used.take(count)];
  for (final libId in circuit == null ? c.profile.libraries : [circuit]) {
    for (final lib in c.shapes.libraries) {
      if (lib.id != libId) continue;
      for (final def in lib.shapes) {
        if (out.length >= count) return out;
        if (!out.contains(def.id)) out.add(def.id);
      }
    }
  }
  return out;
}

String? _circuitLibrary(EditorController c, Endpoint? beside) {
  if (beside is! BoundEndpoint) return null;
  final n = c.document.node(beside.node);
  if (n is! ShapeNode) return null;
  final def = c.shapes.resolve(n.shape);
  return def.isWired ? def.library : null;
}

const int quickInsertMaxResults = 16;

class QuickInsertPicker extends StatefulWidget {
  const QuickInsertPicker({
    super.key,
    required this.controller,
    required this.onPicked,
    required this.onAllShapes,
    this.beside,
    this.width = 4 * (BoardMetrics.thumbnail + 8) + 16,
  });

  final EditorController controller;

  final Endpoint? beside;

  final ValueChanged<String> onPicked;

  final VoidCallback onAllShapes;

  final double width;

  @override
  State<QuickInsertPicker> createState() => _QuickInsertPickerState();
}

class _QuickInsertPickerState extends State<QuickInsertPicker> {
  final TextEditingController _query = TextEditingController();
  ShapeSearchIndex? _index;
  BoardL10n? _indexedL10n;

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  ShapeSearchIndex _indexFor(BoardL10n l) {
    if (_index == null || !identical(_indexedL10n, l)) {
      _index = ShapeSearchIndex(widget.controller.shapes.libraries, l);
      _indexedL10n = l;
    }
    return _index!;
  }

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final t = BoardTheme.of(context);
    final c = widget.controller;
    final query = _query.text.trim();
    final defs = query.isEmpty
        ? [
            for (final id in frequentShapeIds(c, beside: widget.beside))
              c.shapes.resolve(id),
          ]
        : [
            for (final hit in _indexFor(
              l,
            ).search(query).take(quickInsertMaxResults))
              hit.def,
          ];
    final grid = defs.isEmpty
        ? Padding(
            padding: const EdgeInsets.all(BoardSpace.m),
            child: Text(
              l.noShapesFound(query),
              textAlign: TextAlign.center,
              style: BoardType.of(context).subhead.copyWith(color: t.textMuted),
            ),
          )
        : Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final def in defs)
                ShapeTile(
                  key: ValueKey('quick:${def.id}'),
                  controller: c,
                  def: def,
                  onPicked: (d) => widget.onPicked(d.id),
                ),
            ],
          );
    return SizedBox(
      width: widget.width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(BoardSpace.s),
            child: BoardSearchField(
              key: const ValueKey('quick:search'),
              controller: _query,
              placeholder: l.searchShapesHint,
              showCancel: false,
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: BoardSpace.s),
              child: grid,
            ),
          ),
          const SizedBox(height: BoardSpace.s),
          const MenuHairline(),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: BoardButton(
              key: const ValueKey('quick:all'),
              label: l.allShapes,
              style: BoardButtonStyle.plain,
              size: BoardButtonSize.medium,
              onPressed: widget.onAllShapes,
            ),
          ),
        ],
      ),
    );
  }
}

const String _allShapes = '\u0000all';

Future<String?> showQuickInsertPicker(
  BuildContext context,
  EditorController controller, {
  required Rect anchor,
  Endpoint? beside,
}) async {
  final chosen = await showAdaptiveSurface<String>(
    context: context,
    anchor: anchor,
    preferAbove: true,
    sheetSize: BoardSheetSize.content,
    builder: (pickerContext, inSheet) => QuickInsertPicker(
      controller: controller,
      beside: beside,
      width: inSheet ? double.infinity : 4 * (BoardMetrics.thumbnail + 8) + 16,
      onPicked: (id) => Navigator.of(pickerContext).pop(id),
      onAllShapes: () => Navigator.of(pickerContext).pop(_allShapes),
    ),
  );
  if (chosen != _allShapes) return chosen;
  if (!context.mounted) return null;
  final picked = Completer<String?>();
  await showShapeBrowser(
    context,
    controller,
    onPicked: (def) {
      if (!picked.isCompleted) picked.complete(def.id);
    },
  );
  if (!picked.isCompleted) picked.complete(null);
  return picked.future;
}

Future<void> pickAndInsertShape(
  BuildContext context,
  EditorController controller, {
  required Rect anchor,
  Vec2? at,
}) async {
  final id = await showQuickInsertPicker(context, controller, anchor: anchor);
  if (id == null) return;
  if (at == null) {
    controller.run('insert.shape', id);
  } else {
    controller.insertShape(id, center: at);
  }
}
