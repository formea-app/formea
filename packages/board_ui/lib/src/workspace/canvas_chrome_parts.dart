library;

import 'dart:math' as math;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../corner/zoom_pill.dart';
import '../dock/tool_dock.dart';
import '../editor_builder.dart';
import '../pages/page_tabs.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/glass.dart';
import 'strip_insets_reporter.dart';

enum BottomLift { none, renaming, finding }

class BottomChrome extends StatefulWidget {
  const BottomChrome({
    super.key,
    required this.left,
    required this.right,
    required this.bottom,
    required this.builder,
    this.finding,
  });

  final double left, right, bottom;

  final ValueListenable<bool>? finding;

  final Widget Function(
    BuildContext context,
    BottomLift lift,
    ValueChanged<bool> onRenaming,
  )
  builder;

  @override
  State<BottomChrome> createState() => _BottomChromeState();
}

class _BottomChromeState extends State<BottomChrome> {
  bool _renaming = false;

  void _onRenaming(bool on) {
    if (mounted && on != _renaming) setState(() => _renaming = on);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.finding]),
    builder: (context, _) {
      final keyboard = MediaQuery.viewInsetsOf(context).bottom;
      final lift = keyboard <= 0
          ? BottomLift.none
          : _renaming
          ? BottomLift.renaming
          : widget.finding?.value ?? false
          ? BottomLift.finding
          : BottomLift.none;
      return Positioned(
        left: widget.left,
        right: widget.right,
        bottom: math.max(
          widget.bottom,
          lift == BottomLift.none ? 0 : keyboard + BoardSpace.s,
        ),
        child: widget.builder(context, lift, _onRenaming),
      );
    },
  );
}

class PhoneBottomChrome extends StatelessWidget {
  const PhoneBottomChrome({
    super.key,
    required this.controller,
    required this.keys,
    required this.dockTallest,
    this.lift = BottomLift.none,
    this.isTight = false,
    this.pageTabs,
    this.pagePill,
    this.cornerAction,
    this.cornerAbove,
    this.writingBox,
  });

  final EditorController controller;

  final StripChromeKeys keys;

  final double dockTallest;

  final BottomLift lift;

  final bool isTight;

  final Widget? pageTabs;

  final Widget? pagePill;

  final Widget? cornerAction;

  final Widget? cornerAbove;

  final Widget? writingBox;

  @override
  Widget build(
    BuildContext context,
  ) => EditorValue<({bool onSheet, bool tabs})>(
    controller: controller,
    read: (c) =>
        (onSheet: c.strip != null, tabs: showsPageTabs(c, compact: true)),
    builder: (context, page) {
      final touch = BoardDensity.of(context).isTouch;
      final lifted = lift != BottomLift.none;
      final dock = KeyedSubtree(
        key: keys.bottomDock,
        child: EditorBuilder(
          controller: controller,
          flags: EditorChange.textEdit,
          builder: (context, c, _) => Visibility(
            visible: !touch || c.textEdit == null,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: ToolDock(controller: controller, spanWidth: true),
          ),
        ),
      );
      final pill = pagePill;
      final above = switch (cornerAbove) {
        final Widget button => EditorBuilder(
          controller: controller,
          flags: EditorChange.textEdit,
          builder: (context, c, _) => touch && c.textEdit != null
              ? const SizedBox.shrink()
              : GlassCapsule(children: [button]),
        ),
        null => null,
      };
      final inOneRow = lifted && isTight;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (above != null && !inOneRow) ...[
            Align(alignment: AlignmentDirectional.centerEnd, child: above),
            const SizedBox(height: BoardSpace.xs),
          ],
          if (!lifted || cornerAction != null || (inOneRow && above != null))
            SizedBox(
              height: BoardDensity.of(context).minTarget,
              child: Stack(
                children: [
                  if (!lifted)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: KeyedSubtree(
                        key: keys.bottomBar,
                        child: ZoomPill(controller: controller, compact: true),
                      ),
                    ),
                  if (pill != null) Center(child: pill),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: BoardSpace.s,
                      children: [
                        if (above != null && inOneRow) above,
                        if (cornerAction case final Widget action)
                          Flexible(child: action),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (pageTabs case final Widget tabs
              when page.tabs && lift != BottomLift.finding) ...[
            const SizedBox(height: BoardSpace.s),
            Center(key: const ValueKey('phone:pageTabs'), child: tabs),
          ],
          if (writingBox case final Widget box when !lifted) ...[
            const SizedBox(height: BoardSpace.s),
            box,
          ],
          if (!lifted) ...[
            const SizedBox(height: BoardSpace.s),
            if (page.onSheet)
              SizedBox(
                height: dockTallest,
                child: Align(alignment: Alignment.bottomCenter, child: dock),
              )
            else
              Center(child: dock),
          ],
        ],
      );
    },
  );
}

class FloatingPanel extends StatelessWidget {
  const FloatingPanel({super.key, required this.width, required this.child});

  final double width;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final radius = BoardRadii.of(context).card;
    return DecoratedBox(
      decoration: BoardShape.decoration(
        radius: radius,
        color: t.chromeAlt,
        side: BoardShape.hairlineSide(context, t.border),
        shadows: t.floatingShadow,
      ),
      child: ClipRSuperellipse(
        borderRadius: BorderRadius.all(Radius.circular(radius)),
        child: SizedBox(width: width, child: child),
      ),
    );
  }
}

class SidePanel extends StatelessWidget {
  const SidePanel({
    super.key,
    required this.width,
    required this.start,
    required this.child,
  });

  final double width;

  final bool start;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final side = BoardShape.hairlineSide(context, t.border);
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: t.chromeAlt,
        border: BorderDirectional(
          end: start ? side : BorderSide.none,
          start: start ? BorderSide.none : side,
        ),
      ),
      child: SafeArea(bottom: false, left: start, right: !start, child: child),
    );
  }
}
