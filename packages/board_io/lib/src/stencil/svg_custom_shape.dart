library;

import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';

import 'svg_issue.dart';
import 'svg_stencil_compiler.dart';

enum SvgShapeProblem { unreadable, noDrawing, tooLarge }

final class SvgShapeResult {
  const SvgShapeResult._(this.spec, this.problem, this.dropped);

  final CustomShapeSpec? spec;

  final SvgShapeProblem? problem;

  final bool dropped;
}

final class SvgCustomShapeConverter {
  const SvgCustomShapeConverter({
    this.limits = const SvgCompileLimits(
      maxBytes: 2 << 20,
      maxElements: 20000,
      maxLayers: CustomShapeLimits.maxParts,
    ),
  });

  final SvgCompileLimits limits;

  static const double darkFill = 0.5;

  SvgShapeResult convert(Uint8List bytes, {required String name}) {
    final art = SvgStencilCompiler(limits: limits).compileBytes(bytes);
    if (art.issues.any((i) => i.kind == SvgIssueKind.tooLarge)) {
      return const SvgShapeResult._(null, SvgShapeProblem.tooLarge, false);
    }
    if (art.width <= 0 || art.height <= 0) {
      final empty = art.issues.any((i) => i.kind == SvgIssueKind.empty);
      return SvgShapeResult._(
        null,
        empty ? SvgShapeProblem.noDrawing : SvgShapeProblem.unreadable,
        false,
      );
    }
    final parts = <CustomShapePart>[];
    for (final layer in art.layers) {
      if (layer.opacity <= 0) continue;
      final paint = _paintOf(layer.fill, layer.stroke, layer.strokeWidth);
      if (paint == null) continue;
      parts.add(CustomShapePart(layer.d, paint));
    }
    if (parts.isEmpty) {
      return const SvgShapeResult._(null, SvgShapeProblem.noDrawing, false);
    }
    final dropped = art.issues.any(
      (i) => i.kind.severity == SvgIssueSeverity.unsupported,
    );
    try {
      final spec = CustomShapeSpec(
        name: name,
        width: art.width,
        height: art.height,
        parts: parts,
      ).validate();
      return SvgShapeResult._(spec, null, dropped);
    } on CustomShapeException catch (e) {
      return SvgShapeResult._(
        null,
        e.problem == CustomShapeProblem.tooLarge
            ? SvgShapeProblem.tooLarge
            : SvgShapeProblem.noDrawing,
        dropped,
      );
    }
  }

  static CustomPartPaint? _paintOf(
    ArtPaint? fill,
    ArtPaint? stroke,
    double strokeWidth,
  ) {
    final stroked = stroke != null && strokeWidth > 0;
    final fillLight = fill == null ? null : _luminance(fill) >= darkFill;
    return switch ((fillLight, stroked)) {
      (null, true) => CustomPartPaint.line,
      (null, false) => null,
      (true, true) => CustomPartPaint.body,
      (true, false) => CustomPartPaint.fill,
      (false, _) => CustomPartPaint.solid,
    };
  }

  static double _luminance(ArtPaint paint) {
    final ColorValue c = switch (paint) {
      ArtColor(:final color) => color,
      ArtLinearGradient(:final colors) || ArtRadialGradient(:final colors) =>
        colors.isEmpty ? ColorValue.white : colors.first,
    };
    if (c.alpha < 32) return 1;
    return (0.2126 * c.red + 0.7152 * c.green + 0.0722 * c.blue) / 255;
  }
}
