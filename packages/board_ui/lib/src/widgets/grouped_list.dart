library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/board_theme.dart';
import 'pressable.dart';

class GroupedSection extends StatelessWidget {
  const GroupedSection({
    super.key,
    required this.children,
    this.header,
    this.footer,
  });

  final List<Widget> children;

  final String? header;

  final String? footer;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final radius = BoardRadii.of(context).card;
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      final child = children[i];
      rows.add(child);
      if (i < children.length - 1) {
        rows.add(
          _Separator(
            indent: child is GroupedRow
                ? child.textIndent(context)
                : GroupedRow.padding(context),
          ),
        );
      }
    }
    final head = header;
    final foot = footer;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (head != null) GroupedHeader(head),
        ClipRSuperellipse(
          borderRadius: BorderRadius.all(Radius.circular(radius)),
          child: ColoredBox(
            color: RaisedSurface.isAbove(context)
                ? Color.alphaBlend(t.fill, t.raised)
                : t.chrome,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            ),
          ),
        ),
        if (foot != null) GroupedFooter(foot),
      ],
    );
  }
}

class RaisedSurface extends InheritedWidget {
  const RaisedSurface({super.key, required super.child});

  static bool isAbove(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RaisedSurface>() != null;

  @override
  bool updateShouldNotify(RaisedSurface oldWidget) => false;
}

class _Separator extends StatelessWidget {
  const _Separator({required this.indent});

  final double indent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(start: indent),
    child: Container(
      height: BoardShape.hairline(context),
      color: BoardTheme.of(context).border,
    ),
  );
}

class GroupedHeader extends StatelessWidget {
  const GroupedHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final type = BoardType.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        GroupedRow.padding(context),
        BoardSpace.l,
        GroupedRow.padding(context),
        BoardSpace.xs + 2,
      ),
      child: Text(
        text,
        style: type.footnote.copyWith(color: BoardTheme.of(context).textMuted),
      ),
    );
  }
}

class GroupedFooter extends StatelessWidget {
  const GroupedFooter(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final type = BoardType.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        GroupedRow.padding(context),
        BoardSpace.xs + 2,
        GroupedRow.padding(context),
        0,
      ),
      child: Text(
        text,
        style: type.footnote.copyWith(color: BoardTheme.of(context).textMuted),
      ),
    );
  }
}

class GroupedRow extends StatelessWidget {
  const GroupedRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.value,
    this.trailing,
    this.chevron,
    this.onTap,
    this.destructive = false,
  });

  final String title;

  final String? subtitle;

  final IconData? icon;

  final Color? iconColor;

  final String? value;

  final Widget? trailing;

  final bool? chevron;

  final VoidCallback? onTap;

  final bool destructive;

  static double padding(BuildContext context) =>
      BoardType.of(context).isTouch ? 16 : 12;

  static double _tile(BuildContext context) =>
      BoardType.of(context).isTouch ? 30 : 20;

  double textIndent(BuildContext context) =>
      padding(context) + (icon == null ? 0 : _tile(context) + 12);

  @override
  Widget build(BuildContext context) {
    final metrics = BoardMetrics.of(context);
    final pad = padding(context);
    final row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: metrics.row),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(pad, 6, pad, 6),
        child: LayoutBuilder(
          builder: (context, box) => _row(context, box.maxWidth),
        ),
      ),
    );
    if (onTap == null) return Semantics(container: true, child: row);
    return BoardPressable(
      onPressed: onTap,
      effect: PressEffect.fill,
      hover: true,
      shape: BoardShape.of(0),
      child: row,
    );
  }

  double _valueRoom(
    BuildContext context,
    double rowWidth, {
    required TextStyle titleStyle,
    required double glyphRoom,
    required double chevronRoom,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: title, style: titleStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final titleWidth = painter.width.ceilToDouble();
    painter.dispose();
    final rest =
        rowWidth - glyphRoom - chevronRoom - BoardSpace.s - titleWidth - 1;
    return math.max(rest, rowWidth * _minValueShare);
  }

  static const double _minValueShare = 0.3;

  Widget _row(BuildContext context, double rowWidth) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final metrics = BoardMetrics.of(context);
    final tile = _tile(context);
    final glyph = icon;
    final sub = subtitle;
    final val = value;
    final end = trailing;
    final showChevron =
        chevron ?? (onTap != null && end == null && !destructive);
    return Row(
      children: [
        if (glyph != null) ...[
          DecoratedBox(
            decoration: BoardShape.decoration(
              radius: tile * 0.26,
              color: iconColor ?? t.accent,
            ),
            child: SizedBox.square(
              dimension: tile,
              child: Icon(glyph, size: tile * 0.6, color: t.onTint),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: type.body.copyWith(
                  color: destructive ? t.danger : t.text,
                ),
              ),
              if (sub != null)
                Text(sub, style: type.footnote.copyWith(color: t.textMuted)),
            ],
          ),
        ),
        if (val != null) ...[
          const SizedBox(width: BoardSpace.s),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: _valueRoom(
                context,
                rowWidth,
                titleStyle: type.body,
                glyphRoom: glyph == null ? 0 : tile + 12,
                chevronRoom: showChevron
                    ? BoardSpace.xs + 2 + metrics.glyph * 0.8
                    : 0,
              ),
            ),
            child: Text(
              val,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: type.body.copyWith(color: t.textMuted),
            ),
          ),
        ],
        if (end != null) ...[const SizedBox(width: BoardSpace.s), end],
        if (showChevron) ...[
          const SizedBox(width: BoardSpace.xs + 2),
          Icon(
            LucideIcons.chevronRight,
            size: metrics.glyph * 0.8,
            color: t.textFaint,
          ),
        ],
      ],
    );
  }
}
