library;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import 'glass.dart';

class BoardRootScreen extends StatefulWidget {
  const BoardRootScreen({
    super.key,
    required this.title,
    required this.slivers,
    this.leading,
    this.actions = const [],
    this.controller,
    this.background,
    this.blur = true,
  });

  final String title;

  final List<Widget> slivers;

  final Widget? leading;

  final List<Widget> actions;

  final ScrollController? controller;

  final Color? background;

  final bool blur;

  @override
  State<BoardRootScreen> createState() => _BoardRootScreenState();
}

class _BoardRootScreenState extends State<BoardRootScreen> {
  bool _scrolled = false;
  bool _collapsed = false;

  bool _onScroll(ScrollNotification n, double collapseAt) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final px = n.metrics.pixels;
    final scrolled = px > 0;
    final collapsed = px >= collapseAt;
    if (scrolled != _scrolled || collapsed != _collapsed) {
      setState(() {
        _scrolled = scrolled;
        _collapsed = collapsed;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final metrics = BoardMetrics.of(context);
    final media = MediaQuery.of(context);
    final width = media.size.width;
    final margin = BoardMetrics.screenMargin(width);
    final bg = widget.background ?? t.chromeAlt;
    final barTop = media.padding.top + BoardSpace.s;
    final contentTop = barTop + metrics.bar + BoardSpace.xs;
    final large = type.largeTitle;
    final collapseAt = (large.fontSize ?? 34) * (large.height ?? 1.2);
    return ColoredBox(
      color: bg,
      child: Stack(
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: (n) => _onScroll(n, collapseAt),
            child: CustomScrollView(
              controller: widget.controller,
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    margin,
                    contentTop,
                    margin,
                    BoardSpace.s,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Semantics(
                      header: true,
                      child: Text(
                        widget.title,
                        key: const ValueKey('screen:largeTitle'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: large.copyWith(color: t.text),
                      ),
                    ),
                  ),
                ),
                ...widget.slivers,
                SliverPadding(
                  padding: EdgeInsets.only(
                    bottom: media.padding.bottom + BoardSpace.l,
                  ),
                ),
              ],
            ),
          ),
          _TopControls(
            top: barTop,
            margin: margin,
            fade: _scrolled,
            background: bg,
            blur: widget.blur,
            leading: widget.leading,
            actions: widget.actions,
            middle: ExcludeSemantics(
              excluding: !_collapsed,
              child: AnimatedOpacity(
                key: const ValueKey('screen:smallTitle'),
                opacity: _collapsed ? 1 : 0,
                duration: BoardMotion.pressOut,
                child: Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.headline.copyWith(color: t.text),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BoardPushedScreen extends StatelessWidget {
  const BoardPushedScreen({
    super.key,
    required this.title,
    required this.body,
    this.titleWidget,
    this.actions = const [],
    this.onBack,
    this.background,
    this.edgeFade = true,
    this.blur = true,
  });

  final String title;

  final Widget body;

  final Widget? titleWidget;

  final List<Widget> actions;

  final VoidCallback? onBack;

  final Color? background;

  final bool edgeFade;

  final bool blur;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final metrics = BoardMetrics.of(context);
    final media = MediaQuery.of(context);
    final margin = BoardMetrics.screenMargin(media.size.width);
    final bg = background ?? t.chromeAlt;
    final barTop = media.padding.top + BoardSpace.s;
    final back =
        onBack ??
        (Navigator.of(context).canPop()
            ? () => Navigator.of(context).maybePop()
            : null);
    return ColoredBox(
      color: bg,
      child: Stack(
        children: [
          MediaQuery(
            data: media.copyWith(
              padding: media.padding.copyWith(
                top: barTop + metrics.bar + BoardSpace.xs,
              ),
            ),
            child: body,
          ),
          _TopControls(
            top: barTop,
            margin: margin,
            fade: edgeFade,
            background: bg,
            blur: blur,
            leading: back == null
                ? null
                : GlassIconButton(
                    key: const ValueKey('screen:back'),
                    icon: LucideIcons.chevronLeft,
                    tooltip: BoardL10n.of(context).backLabel,
                    blur: blur,
                    onPressed: back,
                  ),
            actions: actions,
            middle: Semantics(
              header: true,
              label: title,
              child: ExcludeSemantics(
                child:
                    titleWidget ??
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.headline.copyWith(color: t.text),
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopControls extends StatelessWidget {
  const _TopControls({
    required this.top,
    required this.margin,
    required this.fade,
    required this.background,
    required this.blur,
    required this.leading,
    required this.actions,
    required this.middle,
  });

  final double top;
  final double margin;
  final bool fade;
  final Color background;
  final bool blur;
  final Widget? leading;
  final List<Widget> actions;
  final Widget middle;

  @override
  Widget build(BuildContext context) {
    final bar = BoardMetrics.of(context).bar;
    final height = top + bar + BoardSpace.l;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: fade ? 1 : 0,
                duration: BoardMotion.pressOut,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        background,
                        background.withValues(alpha: 0.92),
                        background.withValues(alpha: 0),
                      ],
                      stops: const [0, 0.72, 1],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: top,
            left: margin,
            right: margin,
            height: bar,
            child: NavigationToolbar(
              leading: leading == null
                  ? null
                  : Center(widthFactor: 1, child: leading),
              middle: middle,
              trailing: actions.isEmpty
                  ? null
                  : Center(
                      widthFactor: 1,
                      child: GlassCapsule(blur: blur, children: actions),
                    ),
              middleSpacing: BoardSpace.m,
            ),
          ),
        ],
      ),
    );
  }
}
