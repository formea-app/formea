library;

import 'package:board_core/board_core.dart';

double paramOf(ShapeBuildContext c, ShapeParam param) =>
    param.clamp(c.params[param.key] ?? param.defaultValue);

ShapeParam widthFractionParam({
  required String key,
  required double defaultValue,
  double min = 0,
  double max = 1,
  double atY = 0,
}) => ShapeParam(
  key: key,
  min: min,
  max: max,
  defaultValue: defaultValue,
  unit: ParamUnit.ofWidth,
  handleAt: (w, h, v) => Vec2(v * w, atY * h),
  valueAt: (w, h, p) => w > 0 ? p.x / w : defaultValue,
);

ShapeParam widthFractionFromRightParam({
  required String key,
  required double defaultValue,
  double min = 0,
  double max = 1,
  double atY = 0,
}) => ShapeParam(
  key: key,
  min: min,
  max: max,
  defaultValue: defaultValue,
  unit: ParamUnit.ofWidth,
  handleAt: (w, h, v) => Vec2(w - v * w, atY * h),
  valueAt: (w, h, p) => w > 0 ? (w - p.x) / w : defaultValue,
);

ShapeParam heightFractionParam({
  required String key,
  required double defaultValue,
  double min = 0,
  double max = 1,
  double atX = 0.5,
}) => ShapeParam(
  key: key,
  min: min,
  max: max,
  defaultValue: defaultValue,
  unit: ParamUnit.ofHeight,
  handleAt: (w, h, v) => Vec2(atX * w, v * h),
  valueAt: (w, h, p) => h > 0 ? p.y / h : defaultValue,
);

ShapeParam centredBandParam({
  required String key,
  required double defaultValue,
  double min = 0,
  double max = 1,
  double atX = 0,
}) => ShapeParam(
  key: key,
  min: min,
  max: max,
  defaultValue: defaultValue,
  unit: ParamUnit.ofHeight,
  handleAt: (w, h, v) => Vec2(atX * w, (h - v * h) / 2),
  valueAt: (w, h, p) => h > 0 ? (h - 2 * p.y) / h : defaultValue,
);

ShapeParam cornerRadiusParam({
  String key = 'r',
  double defaultValue = 0.1,
  double max = 0.5,
}) => ShapeParam(
  key: key,
  min: 0,
  max: max,
  defaultValue: defaultValue,
  unit: ParamUnit.ofMinSide,
  handleAt: (w, h, v) => Vec2(v * (w < h ? w : h), 0),
  valueAt: (w, h, p) {
    final m = w < h ? w : h;
    return m > 0 ? p.x / m : defaultValue;
  },
);

ShapeParam insetParam({
  String key = 'inset',
  double defaultValue = 0.2,
  double max = 0.5,
}) => widthFractionParam(key: key, defaultValue: defaultValue, max: max);

ShapeParam absoluteXParam({
  required String key,
  required double defaultValue,
  double min = 0,
  double max = 400,
  double atY = 0,
}) => ShapeParam(
  key: key,
  min: min,
  max: max,
  defaultValue: defaultValue,
  unit: ParamUnit.absolute,
  handleAt: (w, h, v) => Vec2(v, atY),
  valueAt: (w, h, p) => p.x,
);

ShapeParam absoluteYParam({
  required String key,
  required double defaultValue,
  double min = 0,
  double max = 400,
  double atX = 0,
}) => ShapeParam(
  key: key,
  min: min,
  max: max,
  defaultValue: defaultValue,
  unit: ParamUnit.absolute,
  handleAt: (w, h, v) => Vec2(atX * w, v),
  valueAt: (w, h, p) => p.y,
);
