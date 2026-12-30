library;

import '../model/keys.dart';
import '../model/props.dart';
import '../util/json.dart';
import 'color.dart';

enum Dash {
  solid('solid'),

  dashed('dashed'),

  dotted('dotted'),

  dashDot('dashDot');

  const Dash(this.id);

  final String id;

  List<double> get intervals => switch (this) {
    solid => const [],
    dashed => const [6, 4],
    dotted => const [0.1, 2],
    dashDot => const [6, 3, 0.1, 3],
  };

  static Dash fromId(Object? id) {
    for (final v in values) {
      if (v.id == id) return v;
    }
    return solid;
  }
}

final class StrokeSpec {
  const StrokeSpec({
    this.color = defaultColor,
    this.width = defaultWidth,
    this.dash = Dash.solid,
  });

  static const ColorValue defaultColor = ColorValue.ink;

  static const double defaultWidth = 1.5;

  static const StrokeSpec defaults = StrokeSpec();

  static const StrokeSpec none = StrokeSpec(color: null);

  final ColorValue? color;

  final double width;

  final Dash dash;

  bool get isVisible => color != null && width > 0;

  static StrokeSpec fromProps(Props props) {
    final raw = props[K.stroke];
    final ColorValue? color = raw == 'none'
        ? null
        : (ColorValue.fromJson(raw) ?? defaultColor);
    final w = props.real(K.strokeW);
    return StrokeSpec(
      color: color,
      width: (w != null && w.isFinite && w >= 0) ? w : defaultWidth,
      dash: Dash.fromId(props[K.dash]),
    );
  }

  Map<String, Object?> toProps({bool omitDefaults = false}) => {
    if (!omitDefaults || color != defaultColor)
      K.stroke: color?.toHex() ?? 'none',
    if (!omitDefaults || width != defaultWidth) K.strokeW: jsonNum(width),
    if (!omitDefaults || dash != Dash.solid) K.dash: dash.id,
  };

  StrokeSpec copyWith({
    ColorValue? color,
    bool noStroke = false,
    double? width,
    Dash? dash,
  }) => StrokeSpec(
    color: noStroke ? null : (color ?? this.color),
    width: width ?? this.width,
    dash: dash ?? this.dash,
  );

  @override
  bool operator ==(Object other) =>
      other is StrokeSpec &&
      other.color == color &&
      other.width == width &&
      other.dash == dash;

  @override
  int get hashCode => Object.hash(color, width, dash);

  @override
  String toString() =>
      'StrokeSpec(${color?.toHex() ?? 'none'}, $width, ${dash.id})';
}
