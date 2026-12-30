library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import 'grouped_list.dart';
import 'hit_target.dart';
import 'pressable.dart';

abstract interface class SheetDragTarget {
  void dragBy(double dy);

  void dragEnd(double velocity);
}

class SheetDragScope extends InheritedWidget {
  const SheetDragScope({super.key, required this.target, required super.child});

  final SheetDragTarget target;

  static SheetDragTarget? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SheetDragScope>()?.target;

  @override
  bool updateShouldNotify(SheetDragScope old) => old.target != target;
}

class BoardSheetDragArea extends StatelessWidget {
  const BoardSheetDragArea({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final target = SheetDragScope.maybeOf(context);
    if (target == null) return child;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragUpdate: (d) => target.dragBy(d.primaryDelta ?? 0),
      onVerticalDragEnd: (d) => target.dragEnd(d.primaryVelocity ?? 0),
      child: child,
    );
  }
}

class SheetGrabber extends StatelessWidget {
  const SheetGrabber({
    super.key,
    required this.label,
    required this.target,
    required this.onSemanticTap,
    this.onTap,
  });

  final String label;

  final SheetDragTarget target;

  final VoidCallback? onTap;

  final VoidCallback onSemanticTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    onTap: onSemanticTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onVerticalDragUpdate: (d) => target.dragBy(d.primaryDelta ?? 0),
      onVerticalDragEnd: (d) => target.dragEnd(d.primaryVelocity ?? 0),
      child: SizedBox(
        key: const ValueKey('sheet:handle'),
        height: 22,
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 7),
            child: DecoratedBox(
              decoration: BoardShape.decoration(
                radius: BoardRadii.capsule,
                color: BoardTheme.of(context).textFaint,
              ),
              child: const SizedBox(width: 36, height: 5),
            ),
          ),
        ),
      ),
    ),
  );
}

class BoardSheetHeader extends StatelessWidget {
  const BoardSheetHeader({
    super.key,
    required this.title,
    this.onClose,
    this.trailing,
  });

  final String title;

  final VoidCallback? onClose;

  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final metrics = BoardMetrics.of(context);
    final close = onClose;
    return BoardSheetDragArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: BoardSpace.s),
        child: SizedBox(
          height: metrics.bar + BoardSpace.xs,
          child: NavigationToolbar(
            leading: close == null
                ? null
                : Center(
                    widthFactor: 1,
                    child: SheetCloseButton(onPressed: close),
                  ),
            middle: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: type.headline.copyWith(color: t.text),
            ),
            trailing: trailing == null
                ? null
                : Center(widthFactor: 1, child: trailing),
            middleSpacing: BoardSpace.s,
          ),
        ),
      ),
    );
  }
}

class SheetCloseButton extends StatelessWidget {
  const SheetCloseButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final touch = BoardType.of(context).isTouch;
    final side = touch ? 30.0 : 22.0;
    final label = BoardL10n.of(context).closeLabel;
    final target = BoardDensity.of(context).minTarget;
    return HitTarget(
      key: const ValueKey('sheet:close'),
      minSize: Size.square(target),
      child: BoardPressable(
        onPressed: onPressed,
        tooltip: label,
        semanticLabel: label,
        shape: BoardShape.of(BoardRadii.capsule),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoardShape.decoration(
              radius: BoardRadii.capsule,
              color: t.fill,
            ),
            child: SizedBox.square(
              dimension: side,
              child: Icon(LucideIcons.x, size: side * 0.55, color: t.textMuted),
            ),
          ),
        ),
      ),
    );
  }
}

class BoardDialogCard extends StatelessWidget {
  const BoardDialogCard({
    super.key,
    required this.child,
    this.width = 540,
    this.fixedHeight = false,
  });

  final Widget child;

  final double width;

  final bool fixedHeight;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final media = MediaQuery.of(context);
    final padding =
        media.padding +
        EdgeInsets.only(bottom: media.viewInsets.bottom) +
        const EdgeInsets.all(BoardSpace.l);
    final room = padding.deflateSize(media.size);
    final w = math.max(0.0, math.min(width, room.width));
    final h = math.max(0.0, math.min(room.height, 720.0));
    const radius = BoardRadii.dialog;
    Widget card = Material(
      type: MaterialType.transparency,
      child: RaisedSurface(
        child: fixedHeight ? SizedBox(height: h, child: child) : child,
      ),
    );
    card = DecoratedBox(
      decoration: BoardShape.decoration(
        radius: radius,
        color: t.raised,
        shadows: t.floatingShadow,
      ),
      child: ClipRSuperellipse(
        borderRadius: const BorderRadius.all(Radius.circular(radius)),
        child: card,
      ),
    );
    return Padding(
      padding: padding,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: w, maxHeight: h),
          child: SizedBox(width: w, child: card),
        ),
      ),
    );
  }
}
