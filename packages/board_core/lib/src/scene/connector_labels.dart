library;

import 'dart:math' as math;

import '../geometry/rect2.dart';
import '../geometry/vec2.dart';
import '../model/node.dart';
import '../routing/connector_router.dart';
import '../text/text_measurer.dart';
import '../values/enums.dart';
import '../values/rich_text.dart';
import '../values/text.dart';

enum ConnectorLabelSlot { main, start, end }

final class ConnectorLabel {
  const ConnectorLabel({
    required this.slot,
    required this.request,
    required this.result,
    required this.center,
  });

  static const double platePadding = 3;

  static const double endInset = 14;

  static const double endOffset = 10;

  final ConnectorLabelSlot slot;

  final TextLayoutRequest request;

  final TextLayoutResult result;

  final Vec2 center;

  Vec2 get origin =>
      Vec2(center.x - result.width / 2, center.y - result.height / 2);

  Rect2 get textRect => Rect2.fromCenter(center, result.width, result.height);

  Rect2 get plate => textRect.inflate(platePadding);
}

const double _farthest = 0.36, _stepAlong = 0.04;

const double _bendRoom = 2;

List<ConnectorLabel> layoutConnectorLabels(
  ConnectorNode connector,
  ConnectorRoute route,
  TextMeasurer measurer, {
  bool Function(Rect2 plate)? isClear,
  bool Function(Rect2 plate)? isUncrossed,
}) {
  final length = route.length;

  ConnectorLabel label(
    ConnectorLabelSlot slot,
    RichText text,
    Vec2 Function(TextLayoutResult r) center,
  ) {
    final request = TextLayoutRequest(
      text: text,
      style: connector.textStyle,
      align: HAlign.center,
    );
    final result = measurer.layout(request);
    return ConnectorLabel(
      slot: slot,
      request: request,
      result: result,
      center: center(result),
    );
  }

  ConnectorLabel? end(ConnectorLabelSlot slot, RichText text) {
    if (text.isEmpty) return null;
    return label(slot, text, (r) {
      ({Vec2 point, Vec2 tangent}) at(double inset) {
        final t = length > 0 ? math.min(inset, length / 2) / length : 0.0;
        return route.at(slot == ConnectorLabelSlot.start ? t : 1 - t);
      }

      double half(Vec2 v) => (v.x.abs() * r.width + v.y.abs() * r.height) / 2;
      const inset = ConnectorLabel.endInset, pad = ConnectorLabel.platePadding;
      var place = at(inset);
      final long = half(place.tangent) + pad + 1;
      if (long > inset) place = at(long);
      final left = Vec2(place.tangent.y, -place.tangent.x);
      final off = math.max(ConnectorLabel.endOffset, half(left) + pad + 1);
      final there = place.point + left * off;
      if (isUncrossed == null) return there;
      Rect2 plateAt(Vec2 p) =>
          Rect2.fromCenter(p, r.width, r.height).inflate(pad);
      if (isUncrossed(plateAt(there))) return there;
      final across = place.point - left * off;
      return isUncrossed(plateAt(across)) ? across : there;
    });
  }

  final start = end(ConnectorLabelSlot.start, connector.textStart);
  final finish = end(ConnectorLabelSlot.end, connector.textEnd);

  ConnectorLabel? main;
  if (!connector.text.isEmpty) {
    main = label(ConnectorLabelSlot.main, connector.text, (r) {
      Rect2 plateAt(Vec2 p) => Rect2.fromCenter(
        p,
        r.width,
        r.height,
      ).inflate(ConnectorLabel.platePadding);
      final bends = connector.route == RouteKind.elbow
          ? route.points.sublist(
              math.min(1, route.points.length),
              math.max(1, route.points.length - 1),
            )
          : const <Vec2>[];
      bool tidy(Rect2 plate) =>
          !bends.any(plate.inflate(_bendRoom).contains) &&
          ![?start, ?finish].any((l) => l.plate.overlaps(plate));

      final middle = route.at(0.5).point;
      Vec2? second, third;
      for (var far = 0.0; far <= _farthest; far += _stepAlong) {
        for (final t in far == 0 ? const [0.5] : [0.5 - far, 0.5 + far]) {
          final p = route.at(t).point;
          final plate = plateAt(p);
          if (!tidy(plate)) continue;
          if (isClear != null && !isClear(plate)) {
            third ??= p;
            continue;
          }
          if (isUncrossed == null || isUncrossed(plate)) return p;
          second ??= p;
        }
      }
      return second ?? third ?? middle;
    });
  }
  return List.unmodifiable([?main, ?start, ?finish]);
}
