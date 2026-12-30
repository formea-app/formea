library;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../theme/density.dart';
import '../widgets/scrub.dart';

class NumberField extends StatefulWidget {
  const NumberField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.icon,
    this.step = 1,
    this.min = double.negativeInfinity,
    this.max = double.infinity,
    this.decimals = 1,
    this.suffix,
    this.pixelsPerStep = 2,
    this.enabled = true,
  });

  final String label;

  final String? semanticLabel;

  final IconData? icon;

  final double? value;

  final ScrubChanged onChanged;

  final double step;

  final double min;

  final double max;

  final int decimals;

  final String? suffix;

  final double pixelsPerStep;

  final bool enabled;

  @override
  State<NumberField> createState() => _NumberFieldState();
}

class _NumberFieldState extends State<NumberField> {
  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  String? _scrubKey;
  double _scrubStart = 0;
  double _scrubDx = 0;
  String _locale = 'en';

  double? _sent;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _commit();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _locale = Localizations.localeOf(context).toLanguageTag();
    _sync();
  }

  @override
  void didUpdateWidget(NumberField old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _sent = null;
      if (!_focus.hasFocus) _sync();
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  NumberFormat get _format {
    final pattern = widget.decimals <= 0 ? '0' : '0.${'#' * widget.decimals}';
    try {
      return NumberFormat(pattern, _locale);
    } catch (_) {
      return NumberFormat(pattern, 'en');
    }
  }

  void _sync() {
    final v = widget.value;
    _text.text = v == null ? '' : _format.format(v);
  }

  double _clean(double v) {
    final factor = _pow10(widget.decimals);
    final rounded = (v * factor).round() / factor;
    return rounded.clamp(widget.min, widget.max).toDouble();
  }

  static double _pow10(int n) {
    var f = 1.0;
    for (var i = 0; i < n; i++) {
      f *= 10;
    }
    return f;
  }

  double? _parse(String s) {
    final t = s.trim();
    if (t.isEmpty) return null;
    try {
      return _format.parse(t).toDouble();
    } on FormatException {
      return double.tryParse(t.replaceAll(',', '.'));
    }
  }

  void _commit() {
    final v = _parse(_text.text);
    if (v == null || !v.isFinite) {
      _sync();
      return;
    }
    final next = _clean(v);
    if (next != widget.value && next != _sent) {
      _sent = next;
      widget.onChanged(next, null);
    }
    _text.text = _format.format(next);
  }

  void _stepBy(double steps) {
    final base = _parse(_text.text) ?? widget.value ?? 0;
    final next = _clean(base + steps * widget.step);
    _text.text = _format.format(next);
    widget.onChanged(next, null);
  }

  void _scrubStartAt(DragStartDetails d) {
    _scrubKey = newScrubKey();
    _scrubStart = widget.value ?? 0;
    _scrubDx = 0;
  }

  void _scrubUpdate(DragUpdateDetails d) {
    _scrubDx += d.delta.dx;
    final steps = (_scrubDx / widget.pixelsPerStep).roundToDouble();
    final next = _clean(_scrubStart + steps * widget.step);
    _text.text = _format.format(next);
    widget.onChanged(next, _scrubKey);
  }

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final l = BoardL10n.of(context);
    final height = BoardDensity.of(context).minTarget;
    final type = BoardType.of(context);
    final style = (type.isTouch ? type.subhead : type.body).copyWith(
      color: t.text,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final grip = MouseRegion(
      cursor: widget.enabled
          ? SystemMouseCursors.resizeLeftRight
          : SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        dragStartBehavior: DragStartBehavior.down,
        onHorizontalDragStart: widget.enabled ? _scrubStartAt : null,
        onHorizontalDragUpdate: widget.enabled ? _scrubUpdate : null,
        onHorizontalDragEnd: (_) => _scrubKey = null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: BoardSpace.s),
          child: widget.icon != null
              ? Icon(
                  widget.icon,
                  size: type.footnote.fontSize! + 2,
                  color: t.textMuted,
                )
              : ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 72),
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.footnote.copyWith(color: t.textMuted),
                  ),
                ),
        ),
      ),
    );
    return Semantics(
      label: widget.semanticLabel ?? widget.label,
      textField: true,
      child: Container(
        height: height,
        decoration: ShapeDecoration(
          color: t.fill,
          shape: BoardShape.of(BoardRadii.of(context).field),
        ),
        child: Row(
          children: [
            if (type.isTouch)
              grip
            else
              Tooltip(
                message: widget.semanticLabel ?? widget.label,
                excludeFromSemantics: true,
                child: grip,
              ),
            Expanded(
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                      _stepBy(1),
                  const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                      _stepBy(-1),
                  const SingleActivator(
                    LogicalKeyboardKey.arrowUp,
                    shift: true,
                  ): () =>
                      _stepBy(10),
                  const SingleActivator(
                    LogicalKeyboardKey.arrowDown,
                    shift: true,
                  ): () =>
                      _stepBy(-10),
                },
                child: TextField(
                  controller: _text,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  style: style,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _commit(),
                  decoration: InputDecoration.collapsed(
                    hintText: widget.value == null ? l.mixedValue : null,
                    hintStyle: style.copyWith(color: t.textMuted),
                  ),
                ),
              ),
            ),
            if (widget.suffix != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: BoardSpace.s),
                child: Text(widget.suffix!, style: style),
              ),
          ],
        ),
      ),
    );
  }
}
