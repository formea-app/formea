library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class HitTarget extends SingleChildRenderObjectWidget {
  const HitTarget({super.key, required this.minSize, super.child});

  final Size minSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHitTarget(minSize);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderHitTarget).minSize = minSize;
  }
}

class _RenderHitTarget extends RenderShiftedBox {
  _RenderHitTarget(this._minSize) : super(null);

  static const double _edgeInset = 4;

  Size _minSize;
  set minSize(Size value) {
    if (value == _minSize) return;
    _minSize = value;
    markNeedsLayout();
  }

  BoxConstraints _childConstraints(BoxConstraints c) => BoxConstraints(
    minWidth: c.minWidth > _minSize.width ? c.minWidth : 0,
    maxWidth: c.maxWidth,
    minHeight: c.minHeight > _minSize.height ? c.minHeight : 0,
    maxHeight: c.maxHeight,
  );

  Size _sizeFor(BoxConstraints c, Size child) => c.constrain(
    Size(
      math.max(child.width, _minSize.width),
      math.max(child.height, _minSize.height),
    ),
  );

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(child?.getMinIntrinsicWidth(height) ?? 0, _minSize.width);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(child?.getMaxIntrinsicWidth(height) ?? 0, _minSize.width);

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(child?.getMinIntrinsicHeight(width) ?? 0, _minSize.height);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(child?.getMaxIntrinsicHeight(width) ?? 0, _minSize.height);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final c = child;
    if (c == null) return constraints.constrain(_minSize);
    return _sizeFor(
      constraints,
      c.getDryLayout(_childConstraints(constraints)),
    );
  }

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.constrain(_minSize);
      return;
    }
    c.layout(_childConstraints(constraints), parentUsesSize: true);
    size = _sizeFor(constraints, c.size);
    (c.parentData! as BoxParentData).offset = Alignment.center.alongOffset(
      size - c.size as Offset,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTest(result, position: position)) return true;
    final c = child;
    if (c == null || !size.contains(position)) return false;
    final offset = (c.parentData! as BoxParentData).offset;
    final local = position - offset;
    final w = c.size.width;
    final h = c.size.height;
    final ix = math.min(_edgeInset, w / 2);
    final iy = math.min(_edgeInset, h / 2);
    final inside = Offset(
      local.dx.clamp(ix, math.max(ix, w - ix)),
      local.dy.clamp(iy, math.max(iy, h - iy)),
    );
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(inside),
      position: inside,
      hitTest: (result, _) => c.hitTest(result, position: inside),
    );
  }
}
