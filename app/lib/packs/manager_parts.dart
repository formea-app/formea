library;

import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

EdgeInsets managerListPadding(BuildContext context) {
  final media = MediaQuery.of(context);
  final margin = BoardMetrics.screenMargin(media.size.width);
  return EdgeInsets.fromLTRB(
    margin,
    media.padding.top + BoardSpace.xs,
    margin,
    media.padding.bottom + BoardSpace.xl,
  );
}

class ManagerCloseButton extends StatelessWidget {
  const ManagerCloseButton({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => ChromeButton(
    key: const ValueKey('libraries:close'),
    tooltip: BoardL10n.of(context).closeLabel,
    icon: LucideIcons.x,
    onPressed: onClose,
  );
}

TextStyle managerMutedStyle(BuildContext context) => BoardType.of(
  context,
).footnote.copyWith(color: BoardTheme.of(context).textMuted);

class LibraryRow extends StatelessWidget {
  const LibraryRow({
    super.key,
    required this.name,
    this.trailingSize,
    this.detail,
    this.notice,
    this.actions = const [],
  });

  final String name;

  final String? trailingSize;

  final String? detail;

  final String? notice;

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final metrics = BoardMetrics.of(context);
    final muted = managerMutedStyle(context);
    final pad = GroupedRow.padding(context);
    final size = trailingSize;
    final under = detail;
    final terms = notice;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: metrics.row),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: pad,
          vertical: BoardSpace.s + 2,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(name, style: type.body.copyWith(color: t.text)),
                ),
                if (size != null) ...[
                  const SizedBox(width: BoardSpace.s),
                  Text(size, style: type.body.copyWith(color: t.textMuted)),
                ],
              ],
            ),
            if (under != null) Text(under, style: muted),
            if (terms != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(terms, style: muted),
              ),
            if (actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: BoardSpace.s),
                child: Wrap(
                  spacing: BoardSpace.s,
                  runSpacing: BoardSpace.s,
                  children: actions,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ManagerStep extends StatelessWidget {
  const ManagerStep({
    super.key,
    required this.number,
    required this.text,
    required this.children,
  });

  final int number;

  final String text;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final side = type.isTouch ? 24.0 : 20.0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DecoratedBox(
          decoration: BoardShape.decoration(
            radius: BoardRadii.capsule,
            color: t.accent,
          ),
          child: SizedBox.square(
            dimension: side,
            child: Center(
              child: Text(
                '$number',
                style: type.footnote.copyWith(
                  fontWeight: FontWeight.w600,
                  color: t.onTint,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: BoardSpace.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1, bottom: BoardSpace.s),
                child: Text(text, style: type.body.copyWith(color: t.text)),
              ),
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: BoardSpace.s),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
