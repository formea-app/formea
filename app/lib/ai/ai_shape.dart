library;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';

import 'ai_client.dart' show AiProblem;

const double aiShapeBox = 100;

CustomShapeSpec? parseAiShape(Object? data, {required String fallbackName}) {
  if (data is! Map<String, Object?>) return null;
  final rawParts = data['parts'];
  if (rawParts is! List<Object?>) return null;
  if (rawParts.length > CustomShapeLimits.maxParts) return null;
  final parts = <CustomShapePart>[];
  for (final p in rawParts) {
    if (p case {'d': final String d, 'paint': final String paint}) {
      final how = CustomPartPaint.byName(paint);
      if (how == null) return null;
      parts.add(CustomShapePart(d, how));
    } else {
      return null;
    }
  }
  final ports = [
    if (data['ports'] case final List<Object?> raw)
      for (final p in raw)
        if (p case {
          'x': final num x,
          'y': final num y,
          'side': final String side,
        } when const {'n', 'e', 's', 'w'}.contains(side))
          CustomShapePort(x.toDouble(), y.toDouble(), side),
  ];
  final place = CustomTextPlace.byName(data['label']) ?? CustomTextPlace.below;
  Rect2? box;
  if (data['text'] case {
    'x': final num x,
    'y': final num y,
    'width': final num w,
    'height': final num h,
  } when w > 0 && h > 0) {
    box = Rect2.fromLTWH(
      x.toDouble(),
      y.toDouble(),
      w.toDouble(),
      h.toDouble(),
    );
  }
  final name = switch (data['name']) {
    final String n when n.trim().isNotEmpty => n,
    _ => fallbackName,
  };
  try {
    return CustomShapeSpec(
      name: name,
      keywords: [
        if (data['keywords'] case final List<Object?> kw)
          for (final k in kw)
            if (k is String) k,
      ],
      width: aiShapeBox,
      height: aiShapeBox,
      parts: parts,
      ports: ports,
      text: place == CustomTextPlace.inside && box == null
          ? CustomTextPlace.below
          : place,
      textBox: place == CustomTextPlace.inside ? box : null,
    ).validate();
  } on CustomShapeException {
    return null;
  }
}

String shapeNameFromPrompt(String prompt) {
  final one = prompt.trim().split(RegExp(r'\s+')).join(' ');
  if (one.isEmpty) return '';
  final cut = one.length > 40 ? '${one.substring(0, 40).trimRight()}…' : one;
  return cut[0].toUpperCase() + cut.substring(1);
}

sealed class AiShapeOutcome {
  const AiShapeOutcome();
}

final class AiShapeKept extends AiShapeOutcome {
  const AiShapeKept({
    required this.spec,
    required this.name,
    required this.insert,
    this.remaining,
  });

  final CustomShapeSpec spec;

  final String name;

  final bool insert;

  final int? remaining;
}

final class AiShapeFailed extends AiShapeOutcome {
  const AiShapeFailed(this.problem);

  final AiProblem problem;
}
