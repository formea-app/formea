library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/board_theme.dart';

enum PressEffect { dim, darken, fill }

class BoardPressable extends StatefulWidget {
  const BoardPressable({
    super.key,
    required this.child,
    required this.onPressed,
    this.effect = PressEffect.dim,
    this.scale = false,
    this.shape,
    this.hover = false,
    this.tooltip,
    this.semanticLabel,
    this.selected,
    this.isToggle = false,
    this.onKeyboardActivate,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
  });

  final Widget child;

  final VoidCallback? onPressed;

  final PressEffect effect;

  final bool scale;

  final ShapeBorder? shape;

  final bool hover;

  final String? tooltip;

  final String? semanticLabel;

  final bool? selected;

  final bool isToggle;

  final VoidCallback? onKeyboardActivate;

  final VoidCallback? onLongPress;

  final FocusNode? focusNode;

  final bool autofocus;

  @override
  State<BoardPressable> createState() => _BoardPressableState();
}

class _BoardPressableState extends State<BoardPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: BoardMotion.pressIn,
    reverseDuration: BoardMotion.pressOut,
  )..addStatusListener(_onStatus);

  bool _hovered = false;
  bool _focused = false;
  bool _down = false;

  bool _releasePending = false;

  bool get _enabled => widget.onPressed != null;

  @override
  void didUpdateWidget(BoardPressable old) {
    super.didUpdateWidget(old);
    if (!_enabled && _press.value > 0) {
      _down = false;
      _press.value = 0;
    }
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  void _onStatus(AnimationStatus s) {
    if (s == AnimationStatus.completed && _releasePending && !_down) {
      _releasePending = false;
      _press.reverse();
    }
  }

  void _pressDown() {
    if (!_enabled) return;
    _down = true;
    _releasePending = false;
    _press.forward();
  }

  void _release() {
    _down = false;
    if (_press.isForwardOrCompleted && !_press.isCompleted) {
      _releasePending = true;
    } else {
      _press.reverse();
    }
  }

  void _tap() {
    if (_press.value == 0) {
      _press.forward();
      _releasePending = true;
    }
    widget.onPressed?.call();
  }

  void _activate() {
    final keyboard = widget.onKeyboardActivate;
    if (keyboard != null) {
      keyboard();
    } else {
      widget.onPressed?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final shape = widget.shape ?? BoardShape.of(BoardRadii.of(context).field);
    final enabled = _enabled;
    Widget face = widget.child;
    if (widget.effect == PressEffect.dim) {
      face = FadeTransition(
        opacity: Tween<double>(
          begin: 1,
          end: BoardMotion.pressedOpacity,
        ).animate(_press),
        child: face,
      );
    }
    face = AnimatedBuilder(
      animation: _press,
      builder: (context, child) {
        final v = _press.value;
        final hover = widget.hover && _hovered && enabled ? t.hover : null;
        final pressFill = widget.effect == PressEffect.fill && v > 0
            ? t.fillStrong.withValues(alpha: t.fillStrong.a * v)
            : null;
        final veil = widget.effect == PressEffect.darken && v > 0
            ? Color.fromRGBO(0, 0, 0, BoardMotion.pressedDarken * v)
            : null;
        return DecoratedBox(
          decoration: ShapeDecoration(color: pressFill ?? hover, shape: shape),
          position: DecorationPosition.background,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShapeDecoration(
              color: veil,
              shape: _focused && enabled
                  ? shape.copyWithSide(t.accent, 2)
                  : shape,
            ),
            child: child,
          ),
        );
      },
      child: face,
    );
    if (widget.scale) {
      face = ScaleTransition(
        scale: Tween<double>(
          begin: 1,
          end: BoardMotion.pressedScale,
        ).animate(_press),
        child: face,
      );
    }
    Widget result = FocusableActionDetector(
      enabled: enabled,
      autofocus: widget.autofocus,
      focusNode: widget.focusNode,
      mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            _activate();
            return null;
          },
        ),
      },
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _pressDown() : null,
        onTapUp: enabled ? (_) => _release() : null,
        onTapCancel: enabled ? _release : null,
        onTap: enabled ? _tap : null,
        onLongPress: enabled ? widget.onLongPress : null,
        child: face,
      ),
    );
    final tooltip = widget.tooltip;
    if (tooltip != null && tooltip.isNotEmpty) {
      result = Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        child: result,
      );
    }
    final label = widget.semanticLabel;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.isToggle ? null : widget.selected,
      toggled: widget.isToggle ? widget.selected : null,
      label: label,
      excludeSemantics: label != null,
      onTap: enabled && label != null ? _activate : null,
      onLongPress: enabled && label != null ? widget.onLongPress : null,
      child: result,
    );
  }
}

extension on ShapeBorder {
  ShapeBorder copyWithSide(Color color, double width) {
    final self = this;
    final side = BorderSide(color: color, width: width);
    return switch (self) {
      OutlinedBorder() => self.copyWith(side: side),
      _ => self,
    };
  }
}
