library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../commands/tool_args.dart';
import '../editor_builder.dart';
import '../l10n/generated/board_l10n.dart';
import '../menu/menu_parts.dart';
import '../menu/menu_row.dart';
import '../pickers/ink_color_panel.dart';
import '../pickers/swatch.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../theme/layout.dart';
import '../touch/chrome_scope.dart';
import '../touch/writing_box.dart';
import '../widgets/chrome_button.dart';
import '../widgets/popover.dart';
import '../widgets/surfaces.dart';
import 'pen_row.dart';

void showBrushMenu(BuildContext anchor, EditorController c) => showDockPopover(
  anchor,
  (_) => BoardMenuPanel(child: _PenMenu(controller: c, brushes: true)),
);

void showSavedPens(BuildContext anchor, EditorController c) => showDockPopover(
  anchor,
  (_) => BoardMenuPanel(child: _PenMenu(controller: c, brushes: false)),
);

void showInkSizes(BuildContext anchor, EditorController c) => showDockPopover(
  anchor,
  (_) => PopoverSurface(
    padding: const EdgeInsets.all(BoardSpace.xs),
    child: Builder(
      builder: (context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final s in inkSizes(armedInk(c).brush))
            InkSizeChoice(
              controller: c,
              size: s,
              onChosen: () => closeRouteOf(context),
            ),
        ],
      ),
    ),
  ),
);

List<double> presentSizes(InkBrush brush) => brush == InkBrush.highlighter
    ? const [8, InkMemory.highlighterSize, 22]
    : const [1.5, 3, 8];

void showPresentPens(
  BuildContext anchor,
  EditorController c, {
  required List<Widget> Function(BuildContext context) extras,
}) => showDockPopover(
  anchor,
  (_) => PopoverSurface(
    padding: const EdgeInsets.all(BoardSpace.xs),
    child: Builder(
      builder: (context) {
        final l = BoardL10n.of(context);
        final armed = armedInk(c).brush;
        final sizes = presentSizes(armed);
        final hand = ChromeButton(
          key: const ValueKey('present:hand'),
          tooltip: l.cmd_tool_hand,
          icon: LucideIcons.hand,
          onPressed: () {
            closeRouteOf(context);
            c.setTool('hand');
          },
        );
        final more = extras(context);
        final pens = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final b in const [InkBrush.pen, InkBrush.highlighter])
              ChromeButton(
                key: ValueKey('present:brush:${b.id}'),
                tooltip: brushLabel(l, b),
                icon: brushIcon(b),
                selected: b == armed,
                onPressed: () {
                  closeRouteOf(context);
                  c.setTool('pen', args: {ToolArgs.brush: b.id});
                },
              ),
            const BarDivider(),
            for (final s in sizes)
              InkSizeChoice(
                controller: c,
                size: s,
                among: sizes,
                onChosen: () => closeRouteOf(context),
              ),
            if (more.isEmpty) ...[const BarDivider(), hand],
          ],
        );
        if (more.isEmpty) return pens;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            pens,
            Row(mainAxisSize: MainAxisSize.min, children: [hand, ...more]),
          ],
        );
      },
    ),
  ),
);

Future<void> showInkColors(BuildContext anchor, EditorController c) =>
    showDockPopover(
      anchor,
      (_) => PopoverSurface(
        child: Builder(
          builder: (context) {
            final ink = armedInk(c);
            void take(ColorValue color) {
              closeRouteOf(context);
              c.setTool('pen', args: {ToolArgs.color: color.toHex()});
            }

            return InkColorPanel(
              palette: c.profile.style.inkPalette(ink.brush),
              mixed: c.settings.ink.mixed,
              selected: SwatchColor(ink.color),
              onSelected: take,
              onMixed: (color) {
                rememberMixed(c, color);
                take(color);
              },
            );
          },
        ),
      ),
    );

void rememberMixed(EditorController c, ColorValue color) =>
    c.updateSettings((s) => s.copyWith(ink: s.ink.mixing(color)));

Future<void> showDockPopover(BuildContext anchor, WidgetBuilder content) {
  final at = anchorRectOf(anchor);
  return showBoardPopover<void>(
    context: anchor,
    anchor: at,
    preferAbove: at.center.dy > MediaQuery.sizeOf(anchor).height / 2,
    builder: content,
  );
}

class PenPaletteOnRequest extends StatefulWidget {
  const PenPaletteOnRequest({
    super.key,
    required this.controller,
    required this.child,
  });

  final EditorController controller;

  final Widget child;

  @override
  State<PenPaletteOnRequest> createState() => _PenPaletteOnRequestState();
}

class _PenPaletteOnRequestState extends State<PenPaletteOnRequest> {
  late VoidCallback _unlisten = _listen();
  bool _open = false;

  VoidCallback _listen() => widget.controller.requests.listen((request) {
    if (request is PenPaletteRequest) _answer();
  });

  void _answer() {
    if (!Visibility.of(context)) return;
    if (_open) {
      Navigator.of(context).pop();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _open || ModalRoute.of(context)?.isCurrent == false) {
        return;
      }
      _open = true;
      await showInkColors(context, widget.controller);
      _open = false;
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void didUpdateWidget(PenPaletteOnRequest old) {
    super.didUpdateWidget(old);
    if (old.controller == widget.controller) return;
    _unlisten();
    _unlisten = _listen();
  }

  @override
  void initState() {
    super.initState();
    _unlisten;
  }

  @override
  void dispose() {
    _unlisten();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class InkSizeChoice extends StatelessWidget {
  const InkSizeChoice({
    super.key,
    required this.controller,
    required this.size,
    this.among,
    this.onChosen,
  });

  final EditorController controller;

  final double size;

  final List<double>? among;

  final VoidCallback? onChosen;

  @override
  Widget build(BuildContext context) {
    final ink = armedInk(controller);
    return ChromeButton(
      key: ValueKey('pen:size:$size'),
      tooltip: BoardL10n.of(
        context,
      ).penSizeLabel(inkSizeNumber(context).format(size)),
      selected: nearestInkSize(ink.size, among ?? inkSizes(ink.brush)) == size,
      onPressed: () {
        controller.setTool('pen', args: {ToolArgs.size: size});
        onChosen?.call();
      },
      child: InkSizeGlyph(size: size),
    );
  }
}

class _PenMenu extends StatelessWidget {
  const _PenMenu({required this.controller, required this.brushes});

  final EditorController controller;
  final bool brushes;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 256,
    child: SingleChildScrollView(
      child: EditorBuilder(
        controller: controller,
        flags: EditorChange.settings | EditorChange.tool,
        builder: (context, c, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: menuRowsWithSeparators(_rows(context, c)),
        ),
      ),
    ),
  );

  List<Widget?> _rows(BuildContext context, EditorController c) {
    final l = BoardL10n.of(context);
    final armed = armedInk(c);
    final now = SavedPen(
      brush: armed.brush,
      color: armed.color,
      size: armed.size,
    );
    final saved = c.settings.ink.saved;
    final full = saved.length >= InkMemory.maxSaved;
    return [
      if (brushes) ...[
        for (final b in InkBrush.values)
          MenuRow(
            key: ValueKey('pen:brush:${b.id}'),
            label: brushLabel(l, b),
            icon: brushIcon(b),
            checked: b == armed.brush,
            onTap: () {
              closeRouteOf(context);
              c.setTool('pen', args: {ToolArgs.brush: b.id});
            },
          ),
        null,
      ],
      for (final (i, pen) in saved.indexed)
        _SavedPenRow(
          key: ValueKey('pen:saved:$i'),
          controller: c,
          pen: pen,
          armed: pen == now,
        ),
      if (!saved.contains(now))
        MenuRow(
          key: const ValueKey('pen:save'),
          label: l.savePenLabel,
          detail: full ? l.savedPensFullLabel : null,
          icon: LucideIcons.bookmarkPlus,
          onTap: full
              ? null
              : () =>
                    c.updateSettings((s) => s.copyWith(ink: s.ink.saving(now))),
        ),
      if (BoardDensity.of(context).isTouch) ...[
        null,
        if (BoardChromeScope.layoutOf(context) == BoardLayout.compact &&
            canUseWritingBox(c))
          MenuRow(
            key: const ValueKey('pen:writingBox'),
            label: l.writingBoxLabel,
            detail: l.writingBoxDetail,
            icon: LucideIcons.zoomIn,
            checked: c.settings.writingBox,
            onTap: () {
              closeRouteOf(context);
              toggleWritingBox(c);
            },
          ),
        MenuRow(
          key: const ValueKey('pen:fingerDraws'),
          label: l.drawWithFingerLabel,
          icon: LucideIcons.pointer,
          checked: c.settings.fingerDraws,
          onTap: () => toggleFingerDraws(c),
        ),
        MenuRow(
          key: const ValueKey('pen:restHand'),
          label: l.restHandLabel,
          detail: l.restHandDetail,
          icon: LucideIcons.hand,
          checked: c.settings.restHand,
          onTap: () =>
              c.updateSettings((s) => s.copyWith(restHand: !s.restHand)),
        ),
      ],
    ];
  }
}

class _SavedPenRow extends StatelessWidget {
  const _SavedPenRow({
    super.key,
    required this.controller,
    required this.pen,
    required this.armed,
  });

  final EditorController controller;
  final SavedPen pen;
  final bool armed;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final name = l.savedPenName(
      brushLabel(l, pen.brush),
      inkSizeNumber(context).format(pen.size),
    );
    final spoken = '$name, ${l.colorLabel(pen.color.toHex())}';
    return Row(
      children: [
        Expanded(
          child: MenuRow(
            label: name,
            semanticLabel: spoken,
            leading: SwatchDot(value: SwatchColor(pen.color)),
            checked: armed,
            onTap: () {
              closeRouteOf(context);
              controller.setTool(
                'pen',
                args: {
                  ToolArgs.brush: pen.brush.id,
                  ToolArgs.color: pen.color.toHex(),
                  ToolArgs.size: pen.size,
                },
              );
            },
          ),
        ),
        ChromeButton(
          key: const ValueKey('pen:forget'),
          tooltip: l.removeSavedPenLabel(name),
          icon: LucideIcons.x,
          foreground: BoardTheme.of(context).textMuted,
          onPressed: () => controller.updateSettings(
            (s) => s.copyWith(ink: s.ink.forgetting(pen)),
          ),
        ),
        const SizedBox(width: BoardSpace.xs),
      ],
    );
  }
}
