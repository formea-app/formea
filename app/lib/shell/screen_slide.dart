library;

import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';

class ScreenSlide extends StatefulWidget {
  const ScreenSlide({
    super.key,
    required this.pageKey,
    required this.isHome,
    required this.canStay,
    required this.child,
    this.animate = true,
  });

  final Key pageKey;

  final bool isHome;

  final bool Function(Key pageKey) canStay;

  final Widget child;

  final bool animate;

  @override
  State<ScreenSlide> createState() => _ScreenSlideState();
}

class _Page {
  const _Page(this.key, this.child);

  final Key key;
  final Widget child;
}

class _ScreenSlideState extends State<ScreenSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _move;
  late final CurvedAnimation _curve;

  _Page? _previous;

  bool _push = true;

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _previous != null) {
      setState(() => _previous = null);
    }
  }

  @override
  void initState() {
    super.initState();
    _move = AnimationController(
      vsync: this,
      duration: BoardMotion.settle,
      value: 1,
    )..addStatusListener(_onStatus);
    _curve = CurvedAnimation(parent: _move, curve: BoardMotion.settleCurve);
  }

  @override
  void didUpdateWidget(ScreenSlide old) {
    super.didUpdateWidget(old);
    if (old.pageKey == widget.pageKey) return;
    if (!widget.animate || old.isHome == widget.isHome) {
      _previous = null;
      _move.value = 1;
      return;
    }
    _previous = _Page(old.pageKey, old.child);
    _push = !widget.isHome;
    _move.forward(from: 0);
  }

  @override
  void dispose() {
    _curve.dispose();
    _move.dispose();
    super.dispose();
  }

  Widget _layer(Key key, Widget child, Animation<Offset> position, bool out) =>
      KeyedSubtree(
        key: key,
        child: SlideTransition(
          position: position,
          child: IgnorePointer(
            ignoring: out,
            child: ExcludeFocus(excluding: out, child: child),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final previous = _previous;
    final sliding =
        previous != null &&
        previous.key != widget.pageKey &&
        widget.canStay(previous.key);
    const still = AlwaysStoppedAnimation<Offset>(Offset.zero);
    if (!sliding) {
      return ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [_layer(widget.pageKey, widget.child, still, false)],
        ),
      );
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final across = Offset(rtl ? -1 : 1, 0);
    final drift = Offset(rtl ? 0.3 : -0.3, 0);
    final Widget under;
    final Widget over;
    if (_push) {
      under = _layer(
        previous.key,
        previous.child,
        Tween(begin: Offset.zero, end: drift).animate(_curve),
        true,
      );
      over = _layer(
        widget.pageKey,
        widget.child,
        Tween(begin: across, end: Offset.zero).animate(_curve),
        false,
      );
    } else {
      under = _layer(
        widget.pageKey,
        widget.child,
        Tween(begin: drift, end: Offset.zero).animate(_curve),
        false,
      );
      over = _layer(
        previous.key,
        previous.child,
        Tween(begin: Offset.zero, end: across).animate(_curve),
        true,
      );
    }
    return ClipRect(
      child: Stack(fit: StackFit.expand, children: [under, over]),
    );
  }
}
