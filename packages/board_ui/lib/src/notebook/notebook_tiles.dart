library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../pickers/swatch.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/hit_target.dart';
import '../widgets/locks.dart';
import '../widgets/pressable.dart';

const double notebookPadding = BoardSpace.l;

const double _ringRoom = 6;

class NotebookTileGridDelegate extends SliverGridDelegate {
  const NotebookTileGridDelegate({
    this.maxExtent = 116,
    this.previewRatio = 4 / 3,
    this.labelExtent = notebookTileLabelExtent,
    this.spacing = BoardSpace.s,
    this.runSpacing = BoardSpace.m,
  });

  final double maxExtent;

  final double previewRatio;

  final double labelExtent;

  final double spacing;

  final double runSpacing;

  double tileWidth(double width) {
    final count = math.max(
      1,
      ((width + spacing) / (maxExtent + spacing)).ceil(),
    );
    return math.max(0, (width - spacing * (count - 1)) / count);
  }

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final width = constraints.crossAxisExtent;
    final count = math.max(
      1,
      ((width + spacing) / (maxExtent + spacing)).ceil(),
    );
    final tile = tileWidth(width);
    final height = tile * previewRatio + labelExtent;
    return SliverGridRegularTileLayout(
      crossAxisCount: count,
      mainAxisStride: height + runSpacing,
      crossAxisStride: tile + spacing,
      childMainAxisExtent: height,
      childCrossAxisExtent: tile,
      reverseCrossAxis: axisDirectionIsReversed(constraints.crossAxisDirection),
    );
  }

  @override
  bool shouldRelayout(NotebookTileGridDelegate oldDelegate) =>
      oldDelegate.maxExtent != maxExtent ||
      oldDelegate.previewRatio != previewRatio ||
      oldDelegate.labelExtent != labelExtent ||
      oldDelegate.spacing != spacing ||
      oldDelegate.runSpacing != runSpacing;
}

double sheetPreviewRatio(double width, double height) =>
    width > 0 && height > 0 ? (height / width).clamp(0.62, 1.5) : 4 / 3;

const double notebookTileLabelExtent = 2 * 18 + _labelGap;

const double _labelGap = 2;

TextStyle notebookLabelStyle(BuildContext context) {
  final type = BoardType.of(context);
  return type.isTouch ? type.footnote : type.callout;
}

class NotebookTile extends StatelessWidget {
  const NotebookTile({
    super.key,
    required this.label,
    required this.preview,
    this.selected = false,
    this.locked = false,
    this.keepInView = false,
    this.onTap,
    this.semanticLabel,
  });

  final String label;

  final Widget preview;

  final bool selected;

  final bool locked;

  final bool keepInView;

  final VoidCallback? onTap;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final on = selected;
    final style = notebookLabelStyle(context);
    final tile = BoardPressable(
      onPressed: onTap,
      scale: true,
      semanticLabel: semanticLabel ?? label,
      selected: on,
      shape: BoardShape.of(BoardRadii.of(context).field),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(_ringRoom),
              child: Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CustomPaint(
                      foregroundPainter: on ? _SelectionRing(t.accent) : null,
                      child: preview,
                    ),
                    if (locked)
                      const PositionedDirectional(
                        top: 4,
                        end: 4,
                        child: BoardLockBadge(),
                      ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            height: 2 * (style.fontSize ?? 13) * (style.height ?? 1.4),
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: style.copyWith(
                fontWeight: on ? FontWeight.w600 : FontWeight.w400,
                color: on ? t.accent : t.text,
              ),
            ),
          ),
          const SizedBox(height: _labelGap),
        ],
      ),
    );
    return keepInView ? _InView(when: on, child: tile) : tile;
  }
}

class _InView extends StatefulWidget {
  const _InView({required this.when, required this.child});

  final bool when;
  final Widget child;

  @override
  State<_InView> createState() => _InViewState();
}

class _InViewState extends State<_InView> {
  @override
  void initState() {
    super.initState();
    if (widget.when) _show(opening: true);
  }

  @override
  void didUpdateWidget(_InView old) {
    super.didUpdateWidget(old);
    if (widget.when && !old.when) _show();
  }

  void _show({bool opening = false}) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (opening && View.of(context).viewInsets.bottom > 0) return;
        context.findRenderObject()?.showOnScreen(
          duration: BoardMotion.pressOut,
          curve: Curves.easeOut,
        );
      });

  @override
  Widget build(BuildContext context) => widget.child;
}

class _SelectionRing extends CustomPainter {
  const _SelectionRing(this.color);

  final Color color;

  static const double _gap = 2.5;
  static const double _width = 2.5;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).inflate(_gap + _width / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(7)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _width
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_SelectionRing old) => old.color != color;
}

typedef NotebookSwatch = ({ColorValue color, String label});

class NotebookSwatchRow extends StatelessWidget {
  const NotebookSwatchRow({
    super.key,
    required this.swatches,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
    this.keyPrefix = 'swatch',
  });

  final List<NotebookSwatch> swatches;

  final ColorValue? selected;

  final ValueChanged<ColorValue> onChanged;

  final bool enabled;

  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final row = Wrap(
      children: [
        for (final s in swatches)
          NotebookSwatchButton(
            key: ValueKey('$keyPrefix:${s.color.toHex()}'),
            color: s.color,
            label: s.label,
            selected: s.color == selected,
            onPressed: enabled ? () => onChanged(s.color) : null,
          ),
      ],
    );
    return enabled ? row : Opacity(opacity: 0.4, child: row);
  }
}

class NotebookSwatchButton extends StatelessWidget {
  const NotebookSwatchButton({
    super.key,
    required this.color,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final ColorValue color;

  final String label;

  final bool selected;

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final side = BoardDensity.of(context).minTarget;
    final dot = BoardType.of(context).isTouch ? 26.0 : 20.0;
    return HitTarget(
      minSize: Size.square(side),
      child: BoardPressable(
        onPressed: onPressed,
        tooltip: label,
        semanticLabel: label,
        selected: selected,
        isToggle: true,
        shape: BoardShape.of(BoardRadii.capsule),
        child: SizedBox.square(
          dimension: side,
          child: Center(
            child: CustomPaint(
              foregroundPainter: selected ? _DotRing(t.accent) : null,
              child: SwatchDot(value: SwatchColor(color), diameter: dot),
            ),
          ),
        ),
      ),
    );
  }
}

class _DotRing extends CustomPainter {
  const _DotRing(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      size.center(Offset.zero),
      size.shortestSide / 2 + 3.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_DotRing old) => old.color != color;
}

Widget notebookHeading(String text) =>
    SliverToBoxAdapter(child: NotebookHeading(text));

class NotebookHeading extends StatelessWidget {
  const NotebookHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      notebookPadding,
      BoardSpace.l,
      notebookPadding,
      BoardSpace.xs + 2,
    ),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: BoardType.of(
        context,
      ).footnote.copyWith(color: BoardTheme.of(context).textMuted),
    ),
  );
}

Widget notebookBox(Widget child) => SliverPadding(
  padding: const EdgeInsets.symmetric(horizontal: notebookPadding),
  sliver: SliverToBoxAdapter(child: child),
);

Widget notebookGrid({
  required int count,
  required NullableIndexedWidgetBuilder builder,
  NotebookTileGridDelegate delegate = const NotebookTileGridDelegate(),
}) => SliverPadding(
  padding: const EdgeInsets.fromLTRB(
    notebookPadding - _ringRoom,
    BoardSpace.xs,
    notebookPadding - _ringRoom,
    0,
  ),
  sliver: SliverGrid.builder(
    gridDelegate: delegate,
    itemCount: count,
    itemBuilder: builder,
  ),
);
