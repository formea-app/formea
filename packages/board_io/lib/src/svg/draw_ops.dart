library;

import 'package:board_core/board_core.dart';

import '../container/board_file.dart';
import 'export_options.dart';

enum LineCap { butt, round }

enum LineJoin { miter, round }

enum BlendKind { normal, multiply }

sealed class DrawOp {
  const DrawOp();

  Rect2 get bounds;
}

final class FillOp extends DrawOp {
  const FillOp(this.path, this.paint, {this.evenOdd = false});

  final PathData path;

  final ArtPaint paint;

  final bool evenOdd;

  @override
  Rect2 get bounds => path.bounds;
}

final class StrokeOp extends DrawOp {
  const StrokeOp(
    this.path,
    this.paint, {
    required this.width,
    this.cap = LineCap.butt,
    this.join = LineJoin.miter,
    this.dash = const [],
  });

  final PathData path;

  final ArtPaint paint;

  final double width;

  final LineCap cap;

  final LineJoin join;

  final List<double> dash;

  @override
  Rect2 get bounds =>
      path.bounds.inflate(join == LineJoin.miter ? 2 * width : width / 2);
}

final class ShadowOp extends DrawOp {
  const ShadowOp(this.path, this.color, this.sigma);

  final PathData path;

  final ColorValue color;

  final double sigma;

  @override
  Rect2 get bounds => path.bounds.inflate(3 * sigma);
}

final class TextSpanOp {
  const TextSpanOp({
    required this.x,
    required this.width,
    required this.text,
    required this.style,
  });

  final double x;

  final double width;

  final String text;

  final TextStyleSpec style;
}

final class TextLineOp extends DrawOp {
  const TextLineOp({
    required this.top,
    required this.height,
    required this.baseline,
    required this.spans,
  });

  final double top;

  final double height;

  final double baseline;

  final List<TextSpanOp> spans;

  @override
  Rect2 get bounds {
    var l = double.infinity;
    var r = double.negativeInfinity;
    for (final s in spans) {
      if (s.x < l) l = s.x;
      if (s.x + s.width > r) r = s.x + s.width;
    }
    return Rect2.fromLTRB(l, top, r, top + height).inflate(1);
  }
}

final class ImageOp extends DrawOp {
  const ImageOp({
    required this.dst,
    required this.crop,
    required this.asset,
    this.opacity = 1,
    this.alt,
    this.words = const [],
  });

  final Rect2 dst;

  final Rect2 crop;

  final AssetBlob asset;

  final double opacity;

  final String? alt;

  final List<BackdropWord> words;

  @override
  Rect2 get bounds => dst;
}

final class GroupOp extends DrawOp {
  const GroupOp(
    this.children, {
    this.transform = Affine2.identity,
    this.opacity = 1,
    this.blend = BlendKind.normal,
    this.clip,
    this.clipEvenOdd = false,
  });

  final List<DrawOp> children;

  final Affine2 transform;

  final double opacity;

  final BlendKind blend;

  final PathData? clip;

  final bool clipEvenOdd;

  bool get isComposited => opacity < 1 || blend != BlendKind.normal;

  Rect2 get innerBounds {
    Rect2? r;
    for (final c in children) {
      final b = c.bounds;
      r = r == null ? b : r.union(b);
    }
    final clipPath = clip;
    if (clipPath != null && r != null) {
      r = r.intersection(clipPath.bounds) ?? Rect2.zero;
    }
    return r ?? Rect2.zero;
  }

  @override
  Rect2 get bounds => transform.applyToRect(innerBounds);
}

final class NodeDrawing {
  const NodeDrawing(this.node, this.ops);

  final Node node;

  final List<DrawOp> ops;

  Rect2 get bounds {
    Rect2? r;
    for (final o in ops) {
      final b = o.bounds;
      r = r == null ? b : r.union(b);
    }
    return r ?? Rect2.zero;
  }
}

final class DrawPage {
  const DrawPage({
    required this.area,
    required this.nodes,
    this.background,
    this.paper = const [],
    this.clip,
  });

  final Rect2 area;

  final ColorValue? background;

  final List<DrawOp> paper;

  final Rect2? clip;

  final List<NodeDrawing> nodes;

  Set<String> get embeddedAssets {
    final out = <String>{};
    void visit(List<DrawOp> ops) {
      for (final op in ops) {
        if (op is ImageOp) out.add(op.asset.id);
        if (op is GroupOp) visit(op.children);
      }
    }

    visit(paper);
    for (final n in nodes) {
      visit(n.ops);
    }
    return out;
  }
}
