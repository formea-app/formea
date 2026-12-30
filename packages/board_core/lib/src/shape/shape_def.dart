library;

import '../geometry/path_data.dart';
import '../geometry/rect2.dart';
import '../geometry/vec2.dart';
import '../values/color.dart';
import '../values/text.dart';

enum DetailPaint { stroke, fill, fillAndStroke, strokeFill, textFill, art }

sealed class ArtPaint {
  const ArtPaint();
}

final class ArtColor extends ArtPaint {
  const ArtColor(this.color);

  final ColorValue color;
}

final class ArtLinearGradient extends ArtPaint {
  const ArtLinearGradient({
    required this.from,
    required this.to,
    required this.stops,
    required this.colors,
  });

  final Vec2 from;

  final Vec2 to;

  final List<double> stops;

  final List<ColorValue> colors;
}

final class ArtRadialGradient extends ArtPaint {
  const ArtRadialGradient({
    required this.center,
    required this.radius,
    required this.stops,
    required this.colors,
  });

  final Vec2 center;

  final double radius;

  final List<double> stops;

  final List<ColorValue> colors;
}

final class ShapeDetail {
  const ShapeDetail(this.path, this.paint)
    : fill = null,
      stroke = null,
      strokeWidth = 0,
      opacity = 1,
      evenOdd = false;

  const ShapeDetail.art(
    this.path, {
    this.fill,
    this.stroke,
    this.strokeWidth = 1,
    this.opacity = 1,
    this.evenOdd = false,
  }) : paint = DetailPaint.art;

  final PathData path;

  final DetailPaint paint;

  final ArtPaint? fill;

  final ArtPaint? stroke;

  final double strokeWidth;

  final double opacity;

  final bool evenOdd;
}

enum OutlinePaint { fillAndStroke, strokeOnly, none }

final class ShapePort {
  const ShapePort(this.id, this.u, this.v, this.direction);

  final String id;

  final double u;

  final double v;

  final Vec2 direction;
}

final class ShapeGeometry {
  const ShapeGeometry({
    required this.outline,
    required this.textBox,
    this.details = const [],
    this.ports = const [],
    this.outlinePaint = OutlinePaint.fillAndStroke,
    this.textTurns = 0,
    this.timeline,
  });

  final PathData outline;

  final List<ShapeDetail> details;

  final Rect2 textBox;

  final List<ShapePort> ports;

  final OutlinePaint outlinePaint;

  final int textTurns;

  final Rect2? timeline;
}

const double timelineLean = 0.001;

enum ParamUnit { absolute, ofMinSide, ofWidth, ofHeight }

final class ShapeParam {
  const ShapeParam({
    required this.key,
    required this.min,
    required this.max,
    required this.defaultValue,
    required this.unit,
    required this.handleAt,
    required this.valueAt,
  });

  final String key;

  final double min;

  final double max;

  final double defaultValue;

  final ParamUnit unit;

  final Vec2 Function(double w, double h, double value) handleAt;

  final double Function(double w, double h, Vec2 p) valueAt;

  double clamp(double value) {
    if (!value.isFinite) return defaultValue;
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }
}

enum StyleRole { surface, note, text, icon, container, solid, outline, artwork }

final class SectionStyle {
  const SectionStyle({this.align, this.bold, this.italic});

  final HAlign? align;

  final bool? bold;

  final bool? italic;

  @override
  bool operator ==(Object other) =>
      other is SectionStyle &&
      other.align == align &&
      other.bold == bold &&
      other.italic == italic;

  @override
  int get hashCode => Object.hash(align, bold, italic);
}

final class ShapeBuildContext {
  const ShapeBuildContext(this.w, this.h, [this.params = const {}]);

  final double w;

  final double h;

  final Map<String, double> params;

  double param(String key) => params[key] ?? 0;

  double get minSide => w < h ? w : h;
}

abstract class ShapeDef {
  const ShapeDef();

  String get id;

  String get library;

  String get name;

  List<String> get keywords => const [];

  String? get category => null;

  double get defaultWidth => 120;

  double get defaultHeight => 80;

  double get minWidth => 8;

  double get minHeight => 8;

  bool get lockAspect => false;

  bool get hasText => true;

  bool get isContainer => false;

  Set<String> get carries => const {};

  bool get isWired => false;

  StyleRole get styleRole => StyleRole.surface;

  Map<String, Object?> get initialProps => const {};

  List<ShapeParam> get params => const [];

  List<SectionStyle> get sectionStyles => const [];

  ShapeGeometry build(ShapeBuildContext context);

  Map<String, double> resolveParams(Map<String, Object?> stored) {
    final declared = params;
    if (declared.isEmpty) return const {};
    final out = <String, double>{};
    for (final p in declared) {
      final v = stored[p.key];
      out[p.key] = v is num ? p.clamp(v.toDouble()) : p.defaultValue;
    }
    return out;
  }
}

final class ShapeLibrary {
  const ShapeLibrary({
    required this.id,
    required this.name,
    required this.shapes,
    this.group = 'General',
    this.notice,
  });

  final String id;

  final String name;

  final String group;

  final String? notice;

  final List<ShapeDef> shapes;
}

abstract interface class ShapeRegistry {
  ShapeDef resolve(String id);

  bool has(String id);

  ShapeDef get fallback;

  List<ShapeLibrary> get libraries;
}
