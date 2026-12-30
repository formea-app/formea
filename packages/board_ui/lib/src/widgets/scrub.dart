library;

import 'package:flutter/widgets.dart';

import 'controls.dart';

typedef ScrubChanged = void Function(double value, String? mergeKey);

int _counter = 0;

String newScrubKey() => 'ui-scrub-${++_counter}';

class ScrubSlider extends StatefulWidget {
  const ScrubSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.semanticLabel,
  });

  final double? value;

  final double min;

  final double max;

  final ScrubChanged onChanged;

  final String semanticLabel;

  @override
  State<ScrubSlider> createState() => _ScrubSliderState();
}

class _ScrubSliderState extends State<ScrubSlider> {
  String? _key;
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final v = (_dragValue ?? widget.value ?? (widget.min + widget.max) / 2)
        .clamp(widget.min, widget.max);
    return BoardSlider(
      value: v,
      min: widget.min,
      max: widget.max,
      semanticLabel: widget.semanticLabel,
      onChangeStart: (x) => _key = newScrubKey(),
      onChanged: (x) {
        setState(() => _dragValue = x);
        widget.onChanged(x, _key);
      },
      onChangeEnd: (x) => setState(() {
        _key = null;
        _dragValue = null;
      }),
    );
  }
}
