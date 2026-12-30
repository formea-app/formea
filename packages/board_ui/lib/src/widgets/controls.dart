library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';

import '../theme/board_theme.dart';
import '../theme/density.dart';
import 'hit_target.dart';

class BoardSwitch extends StatelessWidget {
  const BoardSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;

  final ValueChanged<bool>? onChanged;

  final String? semanticLabel;

  static const Size _natural = Size(51, 31);

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final scale = BoardType.of(context).isTouch ? 1.0 : 0.75;
    final target = BoardDensity.of(context).minTarget;
    return Semantics(
      label: semanticLabel,
      child: HitTarget(
        minSize: Size.square(target),
        child: SizedBox(
          width: _natural.width * scale,
          height: _natural.height * scale,
          child: FittedBox(
            child: CupertinoSwitch(
              value: value,
              onChanged: onChanged,
              activeTrackColor: t.accent,
              inactiveTrackColor: t.fillStrong,
            ),
          ),
        ),
      ),
    );
  }
}

class BoardSlider extends StatelessWidget {
  const BoardSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.semanticLabel,
  });

  final double value;

  final ValueChanged<double>? onChanged;

  final ValueChanged<double>? onChangeStart;

  final ValueChanged<double>? onChangeEnd;

  final double min;

  final double max;

  final int? divisions;

  final String? semanticLabel;

  static const double _thumbInset = 22;

  double _valueAt(double x, double width) {
    final span = width - 2 * _thumbInset;
    final f = span <= 0 ? 0.0 : ((x - _thumbInset) / span).clamp(0.0, 1.0);
    var v = min + f * (max - min);
    final d = divisions;
    if (d != null && d > 0) {
      final step = (max - min) / d;
      v = min + ((v - min) / step).round() * step;
    }
    return v;
  }

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final change = onChanged;
    final slider = CupertinoSlider(
      value: value.clamp(min, max),
      min: min,
      max: max,
      divisions: divisions,
      activeColor: t.accent,
      onChanged: change,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
    );
    final height = BoardType.of(context).isTouch ? 44.0 : 32.0;
    return Semantics(
      label: semanticLabel,
      child: SizedBox(
        height: height,
        child: change == null
            ? slider
            : LayoutBuilder(
                builder: (context, box) {
                  double at(Offset p) => _valueAt(p.dx, box.maxWidth);
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    dragStartBehavior: DragStartBehavior.down,
                    onTapUp: (d) {
                      final v = at(d.localPosition);
                      onChangeStart?.call(value);
                      change(v);
                      onChangeEnd?.call(v);
                    },
                    onHorizontalDragStart: (d) {
                      onChangeStart?.call(value);
                      change(at(d.localPosition));
                    },
                    onHorizontalDragUpdate: (d) => change(at(d.localPosition)),
                    onHorizontalDragEnd: (_) => onChangeEnd?.call(value),
                    child: IgnorePointer(child: slider),
                  );
                },
              ),
      ),
    );
  }
}
