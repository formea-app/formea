library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../commands/tool_args.dart';
import '../l10n/generated/board_l10n.dart';
import '../pickers/swatch.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/chrome_button.dart';
import '../widgets/surfaces.dart';
import 'pen_popovers.dart';

const List<double> penSizes = [1.5, 3, 5, 8, 12];

const List<double> highlighterSizes = [5, 8, InkMemory.highlighterSize, 16, 22];

List<double> inkSizes(InkBrush brush) =>
    brush == InkBrush.highlighter ? highlighterSizes : penSizes;

double nearestInkSize(double size, List<double> sizes) =>
    sizes.reduce((a, b) => (b - size).abs() < (a - size).abs() ? b : a);

enum PenRowForm { full, medium, compact }

@immutable
final class PenRowLayout {
  const PenRowLayout._(this.form, this.colors, this.slot);

  factory PenRowLayout.of(
    double width, {
    required double target,
    required int palette,
  }) {
    final ends = InkBrush.values.length + 1 + palette + 1;
    final left = width - 2 * BarDivider.extent;
    if ((ends + penSizes.length) * target <= left) {
      return PenRowLayout._(PenRowForm.full, palette, target);
    }
    final slot = left / (ends + 1);
    if (slot >= target - _give) {
      return PenRowLayout._(PenRowForm.medium, palette, math.min(slot, target));
    }
    final slots = math.max(
      (width / target).floor(),
      math.min(8, (width / dockMinSlot).floor()),
    );
    final colors = (slots - 3).clamp(1, palette);
    return PenRowLayout._(
      PenRowForm.compact,
      colors,
      math.min(target, width / (3 + colors)),
    );
  }

  static const double _give = 4;

  final PenRowForm form;

  final int colors;

  final double slot;
}

const double dockMinSlot = 36;

class PenRow extends StatelessWidget {
  const PenRow({super.key, required this.controller});

  final EditorController controller;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final c = controller;
      final ink = armedInk(c);
      final palette = c.profile.style.inkPalette(ink.brush);
      final density = BoardDensity.of(context);
      final layout = PenRowLayout.of(
        box.maxWidth,
        target: density.minTarget,
        palette: palette.length,
      );
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: layout.form == PenRowForm.compact
            ? _compact(context, ink, palette, layout)
            : _wide(context, ink, palette, layout),
      );
    },
  );

  void _arm(String key, Object value) =>
      controller.setTool('pen', args: {key: value});

  List<Widget> _wide(
    BuildContext context,
    ArmedInk ink,
    List<ColorValue> palette,
    PenRowLayout layout,
  ) {
    final l = BoardL10n.of(context);
    return [
      for (final b in InkBrush.values)
        ChromeButton(
          key: ValueKey('pen:brush:${b.id}'),
          tooltip: brushLabel(l, b),
          icon: brushIcon(b),
          slotWidth: layout.slot,
          selected: b == ink.brush,
          onPressed: () => _arm(ToolArgs.brush, b.id),
        ),
      Builder(
        builder: (b) => ChromeButton(
          key: const ValueKey('pen:saved'),
          tooltip: l.savedPensLabel,
          slotWidth: layout.slot,
          onPressed: () => showSavedPens(b, controller),
          child: const OpensChoices(child: Icon(LucideIcons.bookmark)),
        ),
      ),
      const BarDivider(),
      if (layout.form == PenRowForm.full)
        for (final s in inkSizes(ink.brush))
          InkSizeChoice(controller: controller, size: s)
      else
        _sizeButton(context, ink, layout.slot),
      const BarDivider(),
      for (final p in palette) _color(l, p, ink.color, layout.slot),
      _allColors(
        l,
        layout.slot,
        shows: palette.contains(ink.color) ? null : ink.color,
      ),
    ];
  }

  List<Widget> _compact(
    BuildContext context,
    ArmedInk ink,
    List<ColorValue> palette,
    PenRowLayout layout,
  ) {
    final l = BoardL10n.of(context);
    final shown = palette.take(layout.colors).toList();
    if (shown.isNotEmpty && !shown.contains(ink.color)) {
      shown.last = ink.color;
    }
    return [
      Builder(
        builder: (b) => ChromeButton(
          key: const ValueKey('pen:brush'),
          tooltip: brushLabel(l, ink.brush),
          slotWidth: layout.slot,
          selected: true,
          onPressed: () => showBrushMenu(b, controller),
          child: OpensChoices(child: Icon(brushIcon(ink.brush))),
        ),
      ),
      _sizeButton(context, ink, layout.slot),
      for (final p in shown) _color(l, p, ink.color, layout.slot),
      _allColors(l, layout.slot),
    ];
  }

  Widget _allColors(BoardL10n l, double slot, {ColorValue? shows}) => Builder(
    builder: (b) => ChromeButton(
      key: const ValueKey('pen:colors'),
      tooltip: l.allInkColorsLabel,
      slotWidth: slot,
      selected: shows != null,
      onPressed: () => showInkColors(b, controller),
      child: shows == null
          ? const Icon(LucideIcons.palette)
          : OpensChoices(child: SwatchDot(value: SwatchColor(shows))),
    ),
  );

  Widget _sizeButton(BuildContext context, ArmedInk ink, double slot) =>
      Builder(
        builder: (b) => ChromeButton(
          key: const ValueKey('pen:size'),
          tooltip: BoardL10n.of(
            context,
          ).penSizeLabel(inkSizeNumber(context).format(ink.size)),
          slotWidth: slot,
          onPressed: () => showInkSizes(b, controller),
          child: OpensChoices(child: InkSizeGlyph(size: ink.size)),
        ),
      );

  Widget _color(BoardL10n l, ColorValue p, ColorValue current, double slot) =>
      ChromeButton(
        key: ValueKey('pen:color:${p.toHex()}'),
        tooltip: l.colorLabel(p.toHex()),
        round: true,
        slotWidth: slot,
        selected: p == current,
        onPressed: () => _arm(ToolArgs.color, p.toHex()),
        child: SwatchDot(value: SwatchColor(p)),
      );
}

typedef ArmedInk = ({InkBrush brush, ColorValue color, double size});

ArmedInk armedInk(EditorController c) =>
    c.settings.ink.resolve(c.profile.inkDefaults, asked: c.toolArgs);

void toggleFingerDraws(EditorController c) =>
    c.updateSettings((s) => s.copyWith(fingerDraws: !s.fingerDraws));

NumberFormat inkSizeNumber(BuildContext context) =>
    NumberFormat('0.#', Localizations.localeOf(context).toLanguageTag());

IconData brushIcon(InkBrush b) => switch (b) {
  InkBrush.pen => LucideIcons.penLine,
  InkBrush.marker => LucideIcons.brush,
  InkBrush.highlighter => LucideIcons.highlighter,
  InkBrush.pencil => LucideIcons.pencil,
};

String brushLabel(BoardL10n l, InkBrush b) => switch (b) {
  InkBrush.pen => l.brushPen,
  InkBrush.marker => l.brushMarker,
  InkBrush.highlighter => l.brushHighlighter,
  InkBrush.pencil => l.brushPencil,
};

class OpensChoices extends StatelessWidget {
  const OpensChoices({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(height: BoardMetrics.of(context).glyph, child: child),
      const Icon(LucideIcons.chevronDown, size: 10),
    ],
  );
}

class InkSizeGlyph extends StatelessWidget {
  const InkSizeGlyph({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(20, 20),
    painter: _StrokePainter(
      (1.2 + size * 0.55).clamp(1.5, 13.5),
      IconTheme.of(context).color ?? BoardTheme.of(context).text,
    ),
  );
}

class _StrokePainter extends CustomPainter {
  const _StrokePainter(this.width, this.color);

  final double width;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final inset = width / 2;
    canvas.drawLine(
      Offset(inset, y),
      Offset(size.width - inset, y),
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_StrokePainter old) =>
      old.width != width || old.color != color;
}
