library;

import 'package:board_core/board_core.dart';

import 'input.dart';

const int longPressMs = 500;

const double touchSlopPx = 10;

const int fingerTapMs = 250;

const int palmWindowMs = 300;

const int handBeforePenMs = 800;

const int pinchTogetherMs = 150;

const double palmRadiusPx = 45;

const double edgePanZonePx = 40;

const double edgePanMaxSpeed = 600;

const double momentumFrictionPerFrame = 0.135;

const double momentumStopSpeed = 20;

const int flingWindowMs = 100;

const double touchHandleDrawPx = 12;

const double touchHandleHitPx = 44;

const double touchRotateHandleOffsetPx = 28;

const double touchSmallNodePx = 24;

const double touchSmallNodeGrowPx = 12;

const double touchArrowGapPx = 16;

const double touchPortHintPx = 16;

const double touchPortSnapPx = 22;

const double sizeMatchPx = 8;

const double textEditMinPx = 14;

const double textEditZoomPx = 16;

const double textEditMarginPx = 24;

const double symbolLabelMinPx = 10;

const double symbolReachPx =
    touchHandleHitPx / 2 + touchArrowGapPx + touchHandleHitPx + 2;

bool isTouchKind(PointerKind kind) =>
    kind == PointerKind.touch ||
    kind == PointerKind.stylus ||
    kind == PointerKind.eraser;

final class TouchAssist {
  const TouchAssist({required this.position, this.target});

  final Vec2 position;

  final NodeId? target;
}
