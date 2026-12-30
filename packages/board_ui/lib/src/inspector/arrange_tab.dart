library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/board_l10n.dart';
import '../pickers/number_field.dart';
import 'inspector_parts.dart';

BoxedNode? typedBoxOf(EditorController c) {
  if (c.selection.length != 1) return null;
  final id = c.selection.ids.first;
  final n = c.document.node(id);
  if (n is! BoxedNode || c.document.isLocked(id)) {
    return null;
  }
  return n;
}

class ArrangeTab extends StatelessWidget {
  const ArrangeTab({super.key, required this.controller});

  final EditorController controller;

  static Vec2? _origin(EditorController c) {
    final box = typedBoxOf(c);
    if (box != null) return Vec2(box.x, box.y);
    final b = c.scene.boundsOfAll(c.movableSelection);
    return b == null ? null : Vec2(b.left, b.top);
  }

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final c = controller;
    final origin = _origin(c);
    final box = typedBoxOf(c);
    void moveTo({double? x, double? y, String? key}) {
      final now = _origin(c);
      if (now == null) return;
      final delta = Vec2((x ?? now.x) - now.x, (y ?? now.y) - now.y);
      if (delta.x == 0 && delta.y == 0) return;
      c.moveSelectionBy(delta, mergeKey: key);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (origin != null)
          InspectorSection(
            title: l.positionLabel,
            child: FieldPair(
              first: NumberField(
                key: const ValueKey('arrange:x'),
                label: l.fieldX,
                value: origin.x,
                onChanged: (v, key) => moveTo(x: v, key: key),
              ),
              second: NumberField(
                key: const ValueKey('arrange:y'),
                label: l.fieldY,
                value: origin.y,
                onChanged: (v, key) => moveTo(y: v, key: key),
              ),
            ),
          ),
        if (box != null) ...[
          InspectorSection(
            title: l.sizeLabel,
            child: FieldPair(
              first: NumberField(
                key: const ValueKey('arrange:w'),
                label: l.fieldWidth,
                value: box.w,
                min: 1,
                onChanged: (v, key) =>
                    c.styleSelection({K.w: v}, label: 'Resize', mergeKey: key),
              ),
              second: NumberField(
                key: const ValueKey('arrange:h'),
                label: l.fieldHeight,
                value: box.h,
                min: 1,
                onChanged: (v, key) =>
                    c.styleSelection({K.h: v}, label: 'Resize', mergeKey: key),
              ),
            ),
          ),
          InspectorSection(
            title: l.rotationLabel,
            child: NumberField(
              key: const ValueKey('arrange:rot'),
              label: l.rotationLabel,
              value: box.rotation,
              min: -360,
              max: 360,
              decimals: 0,
              suffix: '°',
              onChanged: (v, key) =>
                  c.styleSelection({K.rot: v}, label: 'Rotate', mergeKey: key),
            ),
          ),
        ],
        InspectorSection(
          title: l.alignLabel,
          child: CommandWrap(
            controller: c,
            ids: const [
              'arrange.alignLeft',
              'arrange.alignCenter',
              'arrange.alignRight',
              'arrange.alignTop',
              'arrange.alignMiddle',
              'arrange.alignBottom',
            ],
          ),
        ),
        InspectorSection(
          title: l.distributeLabel,
          child: CommandWrap(
            controller: c,
            ids: const ['arrange.distributeH', 'arrange.distributeV'],
          ),
        ),
        InspectorSection(
          title: l.orderLabel,
          child: CommandWrap(
            controller: c,
            ids: const [
              'arrange.bringToFront',
              'arrange.bringForward',
              'arrange.sendBackward',
              'arrange.sendToBack',
            ],
          ),
        ),
        InspectorSection(
          title: l.transformLabel,
          child: CommandWrap(
            controller: c,
            ids: const [
              'arrange.flipH',
              'arrange.flipV',
              'arrange.rotateCCW',
              'arrange.rotateCW',
            ],
          ),
        ),
        InspectorSection(
          title: l.groupingLabel,
          child: CommandWrap(
            controller: c,
            ids: const ['arrange.group', 'arrange.ungroup', 'arrange.lock'],
          ),
        ),
      ],
    );
  }
}
