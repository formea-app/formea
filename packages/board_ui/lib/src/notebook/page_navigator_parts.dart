library;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/glass.dart';
import '../widgets/pressable.dart';

const double pageRowExtent = 104;

const double pageRowThumbWidth = 66;

class PageMenuBadge extends StatelessWidget {
  const PageMenuBadge({
    super.key,
    required this.tooltip,
    required this.onPressed,
  });

  final String tooltip;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final side = BoardDensity.of(context).minTarget;
    final touch = BoardType.of(context).isTouch;
    return BoardPressable(
      onPressed: onPressed,
      tooltip: tooltip,
      semanticLabel: tooltip,
      shape: BoardShape.of(BoardRadii.capsule),
      child: SizedBox.square(
        dimension: side,
        child: Center(
          child: GlassPanel(
            radius: BoardRadii.capsule,
            child: SizedBox.square(
              dimension: touch ? 30 : 22,
              child: Icon(
                LucideIcons.ellipsis,
                size: touch ? 18 : 14,
                color: t.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PageRow extends StatelessWidget {
  const PageRow({
    super.key,
    required this.thumbnail,
    required this.title,
    required this.detail,
    required this.current,
    required this.trailing,
    this.detailKey,
    this.last = false,
  });

  final Widget thumbnail;

  final String title;

  final String detail;

  final bool current;

  final List<Widget> trailing;

  final Key? detailKey;

  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final row = Row(
      children: [
        SizedBox(
          width: pageRowThumbWidth,
          child: Center(child: thumbnail),
        ),
        const SizedBox(width: BoardSpace.m),
        Expanded(
          child: ExcludeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: MediaQuery.textScalerOf(context).scale(1) > 1.2
                      ? 1
                      : 2,
                  overflow: TextOverflow.ellipsis,
                  style: type.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: current ? t.accent : t.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  key: detailKey,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.subhead.copyWith(
                    color: current ? t.accent : t.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
        ...trailing,
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: BoardSpace.s),
      child: DecoratedBox(
        decoration: BoardShape.decoration(
          radius: BoardRadii.of(context).card,
          color: current ? t.selected : null,
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: BoardSpace.s,
                vertical: BoardSpace.xs,
              ),
              child: row,
            ),
            if (!last && !current)
              PositionedDirectional(
                start: BoardSpace.s + pageRowThumbWidth + BoardSpace.m,
                end: 0,
                bottom: 0,
                child: Container(
                  height: BoardShape.hairline(context),
                  color: t.border,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class AddPageRow extends StatelessWidget {
  const AddPageRow({super.key, required this.label, required this.onTap});

  final String label;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: BoardSpace.s),
      child: SizedBox(
        height: pageRowExtent,
        child: BoardPressable(
          key: const ValueKey('pages:add'),
          onPressed: onTap,
          effect: PressEffect.fill,
          semanticLabel: label,
          shape: BoardShape.of(BoardRadii.of(context).card),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BoardSpace.s,
              vertical: BoardSpace.xs,
            ),
            child: Row(
              children: [
                const SizedBox(
                  width: pageRowThumbWidth,
                  height: 88,
                  child: Center(child: AddPagePreview()),
                ),
                const SizedBox(width: BoardSpace.m),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BoardType.of(context).body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: t.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AddPagePreview extends StatelessWidget {
  const AddPagePreview({super.key});

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    return AspectRatio(
      aspectRatio: 1 / 1.414,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: DecoratedBox(
          decoration: BoardShape.decoration(
            radius: 4,
            color: t.selected,
            side: BorderSide(
              color: t.accent.withValues(alpha: 0.5),
              width: 1.5,
            ),
          ),
          child: Icon(LucideIcons.plus, size: 22, color: t.accent),
        ),
      ),
    );
  }
}
