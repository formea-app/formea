library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/buttons.dart';
import '../widgets/chrome_button.dart';
import '../widgets/text_field.dart';
import 'swatch.dart';

class ColorMixer extends StatefulWidget {
  const ColorMixer({
    super.key,
    required this.initial,
    required this.onUse,
    required this.onBack,
  });

  final ColorValue initial;

  final ValueChanged<ColorValue> onUse;

  final VoidCallback onBack;

  @override
  State<ColorMixer> createState() => _ColorMixerState();
}

class _ColorMixerState extends State<ColorMixer> {
  late HSVColor _hsv = HSVColor.fromColor(
    Color(widget.initial.argb),
  ).withAlpha(1);
  late final TextEditingController _code = TextEditingController(
    text: _value.toHex(),
  );

  ColorValue get _value => ColorValue(_hsv.toColor().toARGB32());

  HSVColor _shade(Offset at) =>
      HSVColor.fromAHSV(1, _hsv.hue, at.dx, 1 - at.dy);

  HSVColor _hue(Offset at) => _hsv.withHue(math.min(at.dx * 360, 359.9));

  void _mix(HSVColor next) {
    setState(() => _hsv = next);
    _code.text = _value.toHex();
  }

  void _typed(String text) {
    final code = text.trim();
    final color = ColorValue.fromJson(code.startsWith('#') ? code : '#$code');
    if (color == null) return;
    final hsv = HSVColor.fromColor(Color(color.argb)).withAlpha(1);
    setState(() => _hsv = hsv.saturation == 0 ? hsv.withHue(_hsv.hue) : hsv);
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final target = BoardDensity.of(context).minTarget;
    final field = (MediaQuery.sizeOf(context).height - 4 * target - 72).clamp(
      72.0,
      132.0,
    );
    return SizedBox(
      width: 232,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ChromeButton(
                key: const ValueKey('mix:back'),
                tooltip: l.backLabel,
                icon: LucideIcons.chevronLeft,
                onPressed: widget.onBack,
              ),
              const SizedBox(width: BoardSpace.xs),
              Expanded(
                child: Text(
                  l.customColorLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.body.copyWith(color: t.text),
                ),
              ),
            ],
          ),
          const SizedBox(height: BoardSpace.xs),
          _DragField(
            key: const ValueKey('mix:shade'),
            label: l.colorShadeLabel,
            valueAt: (at) =>
                ColorValue(_shade(at).toColor().toARGB32()).toHex(),
            height: field,
            position: Offset(_hsv.saturation, 1 - _hsv.value),
            onChanged: (at) => _mix(_shade(at)),
            painter: _ShadePainter(_hsv),
          ),
          _DragField(
            key: const ValueKey('mix:hue'),
            label: l.colorHueLabel,
            valueAt: (at) => '${_hue(at).hue.round()}°',
            height: target,
            position: Offset(_hsv.hue / 360, 0),
            onChanged: (at) => _mix(_hue(at)),
            painter: _HuePainter(_hsv.hue),
          ),
          Row(
            children: [
              const SizedBox(width: BoardSpace.xs),
              SwatchDot(value: SwatchColor(_value), diameter: 24),
              const SizedBox(width: BoardSpace.s),
              Expanded(
                child: type.isTouch
                    ? Text(
                        _value.toHex(),
                        maxLines: 1,
                        style: type.footnote.copyWith(color: t.textMuted),
                      )
                    : Semantics(
                        label: l.colorCodeLabel,
                        child: BoardTextField(
                          key: const ValueKey('mix:code'),
                          controller: _code,
                          clearButton: false,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp('[#0-9a-fA-F]'),
                            ),
                            LengthLimitingTextInputFormatter(7),
                          ],
                          onChanged: _typed,
                          onSubmitted: (_) => widget.onUse(_value),
                        ),
                      ),
              ),
              const SizedBox(width: BoardSpace.s),
              BoardButton(
                key: const ValueKey('mix:use'),
                label: l.useColorLabel,
                size: BoardButtonSize.small,
                onPressed: () => widget.onUse(_value),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DragField extends StatefulWidget {
  const _DragField({
    super.key,
    required this.label,
    required this.valueAt,
    required this.height,
    required this.position,
    required this.onChanged,
    required this.painter,
  });

  final String label;

  final String Function(Offset at) valueAt;
  final double height;
  final Offset position;
  final ValueChanged<Offset> onChanged;
  final CustomPainter painter;

  @override
  State<_DragField> createState() => _DragFieldState();
}

class _DragFieldState extends State<_DragField> {
  static const double _step = 0.05;

  void _at(Offset local) {
    final size = context.size;
    if (size == null || size.isEmpty) return;
    widget.onChanged(
      Offset(
        (local.dx / size.width).clamp(0, 1),
        (local.dy / size.height).clamp(0, 1),
      ),
    );
  }

  Offset _by(double dx, double dy) => Offset(
    (widget.position.dx + dx).clamp(0, 1),
    (widget.position.dy + dy).clamp(0, 1),
  );

  void _move(double dx, double dy) => widget.onChanged(_by(dx, dy));

  KeyEventResult _key(FocusNode node, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    switch (e.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        _move(-_step, 0);
      case LogicalKeyboardKey.arrowRight:
        _move(_step, 0);
      case LogicalKeyboardKey.arrowUp:
        _move(0, -_step);
      case LogicalKeyboardKey.arrowDown:
        _move(0, _step);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Semantics(
    slider: true,
    label: widget.label,
    value: widget.valueAt(widget.position),
    increasedValue: widget.valueAt(_by(_step, 0)),
    decreasedValue: widget.valueAt(_by(-_step, 0)),
    onIncrease: () => _move(_step, 0),
    onDecrease: () => _move(-_step, 0),
    child: Focus(
      onKeyEvent: _key,
      child: Builder(
        builder: (context) => RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          gestures: {
            EagerGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                  EagerGestureRecognizer.new,
                  (_) {},
                ),
          },
          child: Listener(
            onPointerDown: (e) => _at(e.localPosition),
            onPointerMove: (e) => _at(e.localPosition),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: Focus.of(context).hasPrimaryFocus
                  ? BoardShape.decoration(
                      radius: BoardRadii.of(context).field,
                      side: BorderSide(
                        color: BoardTheme.of(context).accent,
                        width: 2,
                      ),
                    )
                  : const BoxDecoration(),
              child: CustomPaint(
                size: Size(double.infinity, widget.height),
                painter: widget.painter,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void _paintThumb(Canvas canvas, Offset at, Color fill) {
  canvas
    ..drawCircle(at, 10, Paint()..color = Colors.white)
    ..drawCircle(
      at,
      10,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.black.withValues(alpha: 0.3),
    )
    ..drawCircle(at, 7, Paint()..color = fill);
}

class _ShadePainter extends CustomPainter {
  const _ShadePainter(this.hsv);

  final HSVColor hsv;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final clip = RRect.fromRectAndRadius(rect, const Radius.circular(8));
    final hue = HSVColor.fromAHSV(1, hsv.hue, 1, 1).toColor();
    canvas
      ..drawRRect(
        clip,
        Paint()
          ..shader = LinearGradient(
            colors: [Colors.white, hue],
          ).createShader(rect),
      )
      ..drawRRect(
        clip,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00000000), Color(0xFF000000)],
          ).createShader(rect),
      );
    _paintThumb(
      canvas,
      Offset(
        (hsv.saturation * size.width).clamp(10, size.width - 10),
        ((1 - hsv.value) * size.height).clamp(10, size.height - 10),
      ),
      hsv.toColor(),
    );
  }

  @override
  bool shouldRepaint(_ShadePainter old) => old.hsv != hsv;
}

class _HuePainter extends CustomPainter {
  const _HuePainter(this.hue);

  final double hue;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.width,
      height: 12,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      Paint()
        ..shader = LinearGradient(
          colors: [
            for (var h = 0; h <= 360; h += 60)
              HSVColor.fromAHSV(1, h % 360, 1, 1).toColor(),
          ],
        ).createShader(rect),
    );
    _paintThumb(
      canvas,
      Offset(
        (hue / 360 * size.width).clamp(10, size.width - 10),
        rect.center.dy,
      ),
      HSVColor.fromAHSV(1, hue, 1, 1).toColor(),
    );
  }

  @override
  bool shouldRepaint(_HuePainter old) => old.hue != hue;
}
