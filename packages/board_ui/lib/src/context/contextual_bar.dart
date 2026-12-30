library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../commands/command_button.dart';
import '../commands/command_ui.dart';
import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../pickers/number_field.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../touch/more_sheet.dart';
import '../widgets/chrome_button.dart';
import '../widgets/glass.dart';
import '../widgets/popover.dart';
import '../widgets/surfaces.dart';
import 'add_icons_button.dart';
import 'bar_fit.dart';
import 'bar_place.dart';
import 'ink_buttons.dart';
import 'selection_style.dart';
import 'style_buttons.dart';

const List<String> touchEditIds = [
  'edit.cut',
  'edit.copy',
  'edit.duplicate',
  'edit.delete',
];

const Duration contextualBarSettle = Duration(milliseconds: 200);

class ContextualBarLayer extends StatefulWidget {
  const ContextualBarLayer({
    super.key,
    required this.controller,
    this.compact = false,
    this.isTight = false,
    this.sheetOpen,
    this.margin = EdgeInsets.zero,
    this.corner = Size.zero,
  });

  final EditorController controller;

  final EdgeInsets margin;

  final Size corner;

  final ValueListenable<bool>? sheetOpen;

  final bool compact;

  final bool isTight;

  @override
  State<ContextualBarLayer> createState() => _ContextualBarLayerState();
}

class _ContextualBarLayerState extends State<ContextualBarLayer> {
  void Function()? _unlisten;
  bool _busy = false;
  bool _settling = false;
  bool _touch = false;
  Timer? _settle;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(ContextualBarLayer old) {
    super.didUpdateWidget(old);
    if (!identical(old.controller, widget.controller)) {
      _unlisten?.call();
      _listen();
    }
  }

  @override
  void dispose() {
    _unlisten?.call();
    _settle?.cancel();
    super.dispose();
  }

  void _listen() {
    _busy = widget.controller.isBusy;
    _unlisten = widget.controller.changes.listen((_) {
      final busy = widget.controller.isBusy;
      if (busy == _busy) return;
      _busy = busy;
      _settle?.cancel();
      _settling = !busy && _touch;
      if (_settling) {
        _settle = Timer(contextualBarSettle, () {
          if (!mounted) return;
          setState(() => _settling = false);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _touch = BoardDensity.of(context).isTouch;
    final sheetOpen = widget.sheetOpen;
    if (sheetOpen == null) return _bar();
    return ValueListenableBuilder<bool>(
      valueListenable: sheetOpen,
      builder: (context, open, _) => open ? const SizedBox.shrink() : _bar(),
    );
  }

  Widget _bar() {
    return EditorBuilder(
      controller: widget.controller,
      flags:
          EditorChange.selection |
          EditorChange.document |
          EditorChange.camera |
          EditorChange.tool |
          EditorChange.textEdit |
          EditorChange.pointerKind,
      builder: (context, c, _) {
        if (c.selection.isEmpty || c.isBusy) return const SizedBox.shrink();
        if (_touch && _settling) return const SizedBox.shrink();
        if (c.toolId != 'select' && c.textEdit == null) {
          return const SizedBox.shrink();
        }
        if (c.textEdit != null &&
            (widget.isTight || (_touch && widget.compact))) {
          return const SizedBox.shrink();
        }
        final bounds = c.scene.boundsOfAll(c.selection.ids);
        if (bounds == null) return const SizedBox.shrink();
        final a = c.camera.toScreen(Vec2(bounds.left, bounds.top));
        final b = c.camera.toScreen(Vec2(bounds.right, bounds.bottom));
        var anchor = Rect.fromPoints(Offset(a.x, a.y), Offset(b.x, b.y));
        final handles = _handles(c, touch: _touch);
        if (_touch) {
          for (final h in handles) {
            anchor = anchor.expandToInclude(h);
          }
        }
        final finger = c.lastPointerPage;
        final avoid = _touch && finger != null
            ? c.camera.toScreen(finger)
            : null;
        final margin = widget.margin;
        final origin = Offset(margin.left, margin.top);
        return Padding(
          padding: margin,
          child: LayoutBuilder(
            builder: (context, box) => box.maxHeight < _barRoom(context)
                ? const SizedBox.shrink()
                : CustomSingleChildLayout(
                    delegate: BarPlaceDelegate(
                      anchor: anchor.shift(-origin),
                      nodes: [
                        for (final r in [...barObstacles(c), ...handles])
                          r.shift(-origin),
                      ],
                      corner: widget.corner,
                      finger: avoid == null
                          ? null
                          : Offset(avoid.x, avoid.y) - origin,
                    ),
                    child: ContextualBar(
                      controller: c,
                      compact: widget.compact,
                    ),
                  ),
          ),
        );
      },
    );
  }
}

double _barRoom(BuildContext context) =>
    BoardDensity.of(context).minTarget + 2 * BoardSpace.xs + 2 * barMargin;

const double _mouseHandlePx = 12;

List<Rect> _handles(EditorController c, {required bool touch}) {
  final o = c.overlay;
  return [
    for (final p in [
      for (final h in o.handles) h.position,
      for (final q in o.quickArrows) q.position,
    ])
      () {
        final s = c.camera.toScreen(p);
        return Rect.fromCircle(
          center: Offset(s.x, s.y),
          radius: touch ? touchHandleHitPx / 2 : _mouseHandlePx,
        );
      }(),
  ];
}

class ContextualBar extends StatelessWidget {
  const ContextualBar({
    super.key,
    required this.controller,
    this.compact = false,
  });

  final EditorController controller;

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final touch = BoardDensity.of(context).isTouch;
    final target = BoardDensity.of(context).minTarget;
    return EditorBuilder(
      controller: controller,
      flags: EditorChange.selection | EditorChange.document,
      builder: (context, c, _) {
        final l = BoardL10n.of(context);
        final s = SelectionStyle.of(c);
        final format = touch && compact
            ? [compactFormatControls(c, s)]
            : <List<Widget>>[
                if (s.fill || s.stroke)
                  [
                    if (s.fill) FillButton(controller: c),
                    if (s.stroke) StrokeButton(controller: c),
                  ],
                if (s.text) textStyleControls(c, l),
                if (s.connector)
                  [
                    RouteButton(controller: c),
                    MarkerButton(controller: c, atStart: true),
                    MarkerButton(controller: c, atStart: false),
                  ],
                if (s.ink)
                  [InkColorButton(controller: c), InkSizeButton(controller: c)],
              ];
        var order = 0;
        final items = [
          if (touch)
            for (final (i, id) in touchEditIds.indexed)
              BarItem(
                child: CommandButton(controller: c, id: id),
                width: target,
                group: 0,
                rank: _touchEditRanks[i],
                command: id,
              ),
          for (final (i, group) in format.indexed)
            for (final control in group)
              BarItem(
                child: control,
                width: control is SizedBox ? control.width! : target,
                group: i + 1,
                rank: touch
                    ? switch (order++) {
                        0 => 1,
                        1 => 5,
                        final n => 4 + n,
                      }
                    : order++,
              ),
        ];
        return GlassPanel(
          radius: BoardRadii.capsule,
          padding: const EdgeInsets.all(BoardSpace.xs),
          child: FocusTraversalGroup(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AddIconsButton(controller: c, compact: touch && compact),
                Flexible(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final fit = fitBar(
                        items,
                        width: box.maxWidth,
                        more: target,
                      );
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final (i, item) in fit.shown.indexed) ...[
                            if (i > 0 && fit.shown[i - 1].group != item.group)
                              const BarDivider(),
                            SizedBox(width: item.width, child: item.child),
                          ],
                          if (fit.shown.isNotEmpty) const BarDivider(),
                          if (touch || fit.hidden.isNotEmpty)
                            TouchMoreButton(
                              controller: c,
                              edit: [
                                for (final item in fit.hidden) ?item.command,
                                if (!touch) ...const [
                                  'edit.duplicate',
                                  'edit.delete',
                                ],
                              ],
                            )
                          else
                            MoreButton(controller: c),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

const List<int> _touchEditRanks = [4, 3, 2, 0];

List<Widget> compactFormatControls(EditorController c, SelectionStyle s) {
  if (s.ink) {
    return [InkColorButton(controller: c), InkSizeButton(controller: c)];
  }
  if (s.connector) {
    return [StrokeButton(controller: c), RouteButton(controller: c)];
  }
  if (s.sticky) {
    return [FillButton(controller: c), TextColorButton(controller: c)];
  }
  if (s.fill) {
    return [
      if (s.text) TextColorButton(controller: c),
      FillButton(controller: c),
      if (!s.text) StrokeButton(controller: c),
    ];
  }
  return [
    if (s.text) TextColorButton(controller: c),
    if (s.stroke) StrokeButton(controller: c),
  ];
}

List<Widget> textStyleControls(
  EditorController c,
  BoardL10n l, {
  bool underline = true,
  double? slot,
}) {
  Widget toggle(String id) => ChromeButton(
    tooltip: CommandUi.tooltip(c, id, l),
    icon: CommandUi.icon(id),
    selected: c.commands[id]?.isChecked?.call(c) ?? false,
    isToggle: true,
    slotWidth: slot,
    onPressed: c.canRun(id) ? () => c.run(id) : null,
  );
  return [
    TextColorButton(controller: c, slotWidth: slot),
    toggle('format.bold'),
    toggle('format.italic'),
    if (underline) toggle('format.underline'),
    SizedBox(
      width: fontSizeFieldWidth,
      child: NumberField(
        label: l.fontSizeLabel,
        icon: LucideIcons.caseSensitive,
        value: sharedFontSize(c),
        min: 4,
        max: 400,
        decimals: 0,
        onChanged: (v, key) => c.styleSelection(
          {K.fontSize: v},
          label: 'Font size',
          mergeKey: key,
        ),
      ),
    ),
    TextAlignButton(controller: c, slotWidth: slot),
  ];
}

const double fontSizeFieldWidth = 64;

class TouchMoreButton extends StatelessWidget {
  const TouchMoreButton({
    super.key,
    required this.controller,
    this.edit = const [],
  });

  final EditorController controller;

  final List<String> edit;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    return Builder(
      builder: (b) => ChromeButton(
        key: const ValueKey('bar:more'),
        tooltip: l.moreLabel,
        icon: LucideIcons.ellipsis,
        onPressed: () =>
            showMoreSheet(b, controller, anchor: anchorRectOf(b), edit: edit),
      ),
    );
  }
}
