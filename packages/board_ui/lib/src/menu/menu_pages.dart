library;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import 'menu_parts.dart';
import 'menu_row.dart';

class BoardMenuPages extends StatefulWidget {
  const BoardMenuPages({super.key, required this.builder});

  final WidgetBuilder builder;

  static BoardMenuPagesState of(BuildContext context) {
    final state = context.findAncestorStateOfType<BoardMenuPagesState>();
    if (state == null) {
      throw FlutterError('BoardMenuPages.of() called outside a menu.');
    }
    return state;
  }

  @override
  State<BoardMenuPages> createState() => BoardMenuPagesState();
}

class BoardMenuPagesState extends State<BoardMenuPages> {
  final List<_MenuPage> _stack = [];
  bool _forward = true;

  bool get canGoBack => _stack.isNotEmpty;

  void open(String title, WidgetBuilder builder) => setState(() {
    _forward = true;
    _stack.add(_MenuPage(title, builder));
  });

  void back() {
    if (_stack.isEmpty) return;
    setState(() {
      _forward = false;
      _stack.removeLast();
    });
  }

  @override
  Widget build(BuildContext context) {
    final page = _stack.isEmpty ? null : _stack.last;
    final Widget content = page == null
        ? Builder(builder: widget.builder)
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MenuBackRow(title: page.title, onTap: back),
              const MenuGroupGap(),
              Builder(builder: page.builder),
            ],
          );
    final current = ValueKey<int>(_stack.length);
    final forward = _forward;
    return ClipRect(
      child: AnimatedSize(
        duration: BoardMotion.settle,
        curve: BoardMotion.settleCurve,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: BoardMotion.settle,
          switchInCurve: BoardMotion.settleCurve,
          switchOutCurve: BoardMotion.settleCurve,
          layoutBuilder: (top, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [...previous, ?top],
          ),
          transitionBuilder: (child, animation) {
            final incoming = child.key == current;
            final side = forward == incoming ? 1.0 : -1.0;
            return SlideTransition(
              position: Tween(
                begin: Offset(side, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            );
          },
          child: KeyedSubtree(key: current, child: content),
        ),
      ),
    );
  }
}

class _MenuPage {
  const _MenuPage(this.title, this.builder);

  final String title;
  final WidgetBuilder builder;
}

class MenuBackRow extends StatelessWidget {
  const MenuBackRow({super.key, required this.title, required this.onTap});

  final String title;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MenuRow(
    key: const ValueKey('menu:back'),
    label: title,
    icon: LucideIcons.chevronLeft,
    semanticLabel: BoardL10n.of(context).backLabel,
    onTap: onTap,
  );
}
