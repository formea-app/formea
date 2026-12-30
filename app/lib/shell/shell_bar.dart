library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/app_l10n.dart';
import '../session/document_session.dart';
import 'shell_controller.dart';

class ShellBar extends StatelessWidget {
  const ShellBar({super.key, required this.shell, required this.menus});

  final ShellController shell;

  final Widget? menus;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final metrics = BoardMetrics.of(context);
    final menus = this.menus;
    return Container(
      height: metrics.bar + BoardSpace.m,
      decoration: BoxDecoration(
        color: t.chromeAlt,
        border: Border(bottom: BoardShape.hairlineSide(context, t.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: BoardSpace.s),
      child: LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            if (menus != null)
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: box.maxWidth * 0.62),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: menus,
                ),
              ),
            Expanded(child: _Tabs(shell: shell)),
          ],
        ),
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.shell});

  final ShellController shell;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final sessions = shell.sessions;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: BoardSpace.xs),
      clipBehavior: Clip.none,
      child: Row(
        children: [
          Center(
            child: GlassIconButton(
              key: const ValueKey('tab:home'),
              tooltip: l.cmdHome,
              icon: LucideIcons.house,
              selected: shell.active == null,
              onPressed: () => shell.activate(null),
            ),
          ),
          for (final s in sessions)
            _InView(
              key: ObjectKey(s),
              shown: shell.active == s,
              child: _Tab(shell: shell, session: s),
            ),
        ],
      ),
    );
  }
}

class _InView extends StatefulWidget {
  const _InView({super.key, required this.shown, required this.child});

  final bool shown;
  final Widget child;

  @override
  State<_InView> createState() => _InViewState();
}

class _InViewState extends State<_InView> {
  @override
  void initState() {
    super.initState();
    if (widget.shown) _reveal();
  }

  @override
  void didUpdateWidget(_InView old) {
    super.didUpdateWidget(old);
    if (widget.shown && !old.shown) _reveal();
  }

  void _reveal() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    for (final edge in const [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      unawaited(Scrollable.ensureVisible(context, alignmentPolicy: edge));
    }
  });

  @override
  Widget build(BuildContext context) => widget.child;
}

class _Tab extends StatelessWidget {
  const _Tab({required this.shell, required this.session});

  final ShellController shell;
  final DocumentSession session;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final metrics = BoardMetrics.of(context);
    final selected = shell.active == session;
    final capsule = BoardShape.of(BoardRadii.capsule);
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final title = shell.displayTitle(session);
        return Padding(
          padding: const EdgeInsets.only(left: BoardSpace.s),
          child: Center(
            child: GlassPanel(
              radius: BoardRadii.capsule,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: selected ? t.selected : null,
                  shape: capsule,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 240),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: BoardPressable(
                          key: ValueKey('tab:${session.source.key}'),
                          onPressed: () => shell.activate(session),
                          selected: selected,
                          semanticLabel: title,
                          shape: capsule,
                          child: Container(
                            height: metrics.bar,
                            alignment: Alignment.center,
                            padding: const EdgeInsetsDirectional.only(
                              start: BoardSpace.m,
                              end: BoardSpace.xs,
                            ),
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: type.control.copyWith(
                                color: selected ? t.text : t.textMuted,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (session.isDirty)
                        Semantics(
                          label: l.tabUnsaved,
                          child: Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: ShapeDecoration(
                              color: t.textMuted,
                              shape: capsule,
                            ),
                          ),
                        ),
                      ChromeButton(
                        key: ValueKey('tab:close:${session.source.key}'),
                        tooltip: l.tabClose(title),
                        icon: LucideIcons.x,
                        round: true,
                        onPressed: () => shell.close(session),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
