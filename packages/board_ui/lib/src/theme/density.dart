library;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

@immutable
final class BoardDensity {
  const BoardDensity._(this.isTouch);

  static const BoardDensity mouse = BoardDensity._(false);

  static const BoardDensity touch = BoardDensity._(true);

  final bool isTouch;

  double get minTarget => isTouch ? 44 : 32;

  static BoardDensity of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DensityScope>()?.density ??
      mouse;

  @override
  bool operator ==(Object other) =>
      other is BoardDensity && other.isTouch == isTouch;

  @override
  int get hashCode => isTouch.hashCode;
}

class BoardDensityScope extends StatefulWidget {
  const BoardDensityScope({
    super.key,
    required this.child,
    this.initial = BoardDensity.mouse,
  });

  final Widget child;

  final BoardDensity initial;

  @override
  State<BoardDensityScope> createState() => _BoardDensityScopeState();
}

class _BoardDensityScopeState extends State<BoardDensityScope> {
  late BoardDensity _density = widget.initial;

  void _onDown(PointerDownEvent e) {
    final next = switch (e.kind) {
      PointerDeviceKind.touch ||
      PointerDeviceKind.stylus ||
      PointerDeviceKind.invertedStylus => BoardDensity.touch,
      PointerDeviceKind.mouse ||
      PointerDeviceKind.trackpad => BoardDensity.mouse,
      PointerDeviceKind.unknown => _density,
    };
    if (next != _density) setState(() => _density = next);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _onDown,
    behavior: HitTestBehavior.translucent,
    child: _DensityScope(density: _density, child: widget.child),
  );
}

class _DensityScope extends InheritedTheme {
  const _DensityScope({required this.density, required super.child});

  final BoardDensity density;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      _DensityScope(density: density, child: child);

  @override
  bool updateShouldNotify(_DensityScope old) => old.density != density;
}
