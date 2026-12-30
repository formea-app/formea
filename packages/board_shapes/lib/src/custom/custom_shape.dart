library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';

import '../dsl/ports.dart';
import '../dsl/shape_defs.dart' show UnitDetail;
import '../dsl/symbols.dart';

const String customShapeLibraryId = 'custom';

const String customShapeMime = 'application/vnd.formea.shape+json';

final RegExp _hash = RegExp(r'^[0-9a-f]{64}$');

String customShapeIdOf(String assetId) => '$customShapeLibraryId.$assetId';

String? customShapeAssetOf(String shapeId) {
  const prefix = '$customShapeLibraryId.';
  if (!shapeId.startsWith(prefix)) return null;
  final hash = shapeId.substring(prefix.length);
  return _hash.hasMatch(hash) ? hash : null;
}

enum CustomPartPaint {
  body,

  line,

  solid,

  fill;

  DetailPaint get detail => switch (this) {
    body => DetailPaint.fillAndStroke,
    line => DetailPaint.stroke,
    solid => DetailPaint.strokeFill,
    fill => DetailPaint.fill,
  };

  static CustomPartPaint? byName(Object? name) {
    for (final p in values) {
      if (p.name == name) return p;
    }
    return null;
  }
}

enum CustomTextPlace {
  below,

  inside,

  none;

  static CustomTextPlace? byName(Object? name) {
    for (final p in values) {
      if (p.name == name) return p;
    }
    return null;
  }
}

final class CustomShapePart {
  const CustomShapePart(this.d, this.paint);

  final String d;

  final CustomPartPaint paint;
}

final class CustomShapePort {
  const CustomShapePort(this.x, this.y, this.side);

  final double x, y;

  final String side;

  Vec2 get direction => switch (side) {
    'n' => dirN,
    'e' => dirE,
    's' => dirS,
    _ => dirW,
  };
}

abstract final class CustomShapeLimits {
  static const int maxParts = 200;

  static const int maxPathChars = 20000;

  static const int maxTotalChars = 200000;

  static const int maxPorts = 24;

  static const int maxName = 80;

  static const int maxKeywords = 12, maxKeyword = 40;

  static const double maxView = 100000;

  static const double margin = 0.1;
}

enum CustomShapeProblem {
  notAShape,

  badViewBox,

  empty,

  tooLarge,

  badPath,

  outOfBox,
}

final class CustomShapeException implements Exception {
  const CustomShapeException(this.problem, [this.part]);

  final CustomShapeProblem problem;

  final int? part;

  @override
  String toString() =>
      'CustomShapeException(${problem.name}${part == null ? '' : ', $part'})';
}

final class CustomShapeSpec {
  const CustomShapeSpec({
    required this.name,
    required this.width,
    required this.height,
    required this.parts,
    this.keywords = const [],
    this.ports = const [],
    this.text = CustomTextPlace.below,
    this.textBox,
  });

  static const String format = 'formea-shape';

  static const int version = 1;

  final String name;

  final List<String> keywords;

  final double width, height;

  final List<CustomShapePart> parts;

  final List<CustomShapePort> ports;

  final CustomTextPlace text;

  final Rect2? textBox;

  static CustomShapeSpec decode(Uint8List bytes) {
    Object? json;
    try {
      json = jsonDecode(utf8.decode(bytes));
    } on FormatException {
      throw const CustomShapeException(CustomShapeProblem.notAShape);
    }
    return fromJson(json);
  }

  static CustomShapeSpec fromJson(Object? json) {
    if (json is! Map<String, Object?> ||
        json['format'] != format ||
        json['version'] is! int ||
        (json['version']! as int) > version) {
      throw const CustomShapeException(CustomShapeProblem.notAShape);
    }
    final rawParts = json['parts'];
    if (rawParts is! List<Object?>) {
      throw const CustomShapeException(CustomShapeProblem.empty);
    }
    if (rawParts.length > CustomShapeLimits.maxParts) {
      throw const CustomShapeException(CustomShapeProblem.tooLarge);
    }
    final parts = <CustomShapePart>[];
    for (var i = 0; i < rawParts.length; i++) {
      final p = rawParts[i];
      if (p is! Map<String, Object?>) {
        throw CustomShapeException(CustomShapeProblem.badPath, i);
      }
      final d = p['d'];
      final paint = CustomPartPaint.byName(p['paint']);
      if (d is! String || paint == null) {
        throw CustomShapeException(CustomShapeProblem.badPath, i);
      }
      parts.add(CustomShapePart(d, paint));
    }
    final ports = <CustomShapePort>[];
    if (json['ports'] case final List<Object?> raw) {
      for (final p in raw) {
        if (p case {
          'x': final num x,
          'y': final num y,
          'side': final String side,
        } when const {'n', 'e', 's', 'w'}.contains(side)) {
          ports.add(CustomShapePort(x.toDouble(), y.toDouble(), side));
        }
      }
    }
    final text = CustomTextPlace.byName(json['text']) ?? CustomTextPlace.below;
    Rect2? box;
    if (json['box'] case [final num l, final num t, final num r, final num b]) {
      box = Rect2.fromLTRB(
        l.toDouble(),
        t.toDouble(),
        r.toDouble(),
        b.toDouble(),
      );
    }
    final spec = CustomShapeSpec(
      name: switch (json['name']) {
        final String n => n,
        _ => '',
      },
      keywords: [
        if (json['kw'] case final List<Object?> kw)
          for (final k in kw)
            if (k is String) k,
      ],
      width: switch (json['w']) {
        final num n => n.toDouble(),
        _ => 0,
      },
      height: switch (json['h']) {
        final num n => n.toDouble(),
        _ => 0,
      },
      parts: parts,
      ports: ports,
      text: text == CustomTextPlace.inside && box == null
          ? CustomTextPlace.below
          : text,
      textBox: text == CustomTextPlace.inside ? box : null,
    );
    return spec.validate();
  }

  CustomShapeSpec validate() {
    if (!(width > 0) ||
        !(height > 0) ||
        width > CustomShapeLimits.maxView ||
        height > CustomShapeLimits.maxView) {
      throw const CustomShapeException(CustomShapeProblem.badViewBox);
    }
    if (parts.isEmpty) {
      throw const CustomShapeException(CustomShapeProblem.empty);
    }
    if (parts.length > CustomShapeLimits.maxParts) {
      throw const CustomShapeException(CustomShapeProblem.tooLarge);
    }
    var total = 0;
    for (var i = 0; i < parts.length; i++) {
      final n = parts[i].d.length;
      total += n;
      if (n > CustomShapeLimits.maxPathChars ||
          total > CustomShapeLimits.maxTotalChars) {
        throw CustomShapeException(CustomShapeProblem.tooLarge, i);
      }
    }
    final view = Rect2.fromLTWH(0, 0, width, height);
    final slack = view.inflate(
      (width > height ? width : height) * CustomShapeLimits.margin,
    );
    Rect2? drawn;
    for (var i = 0; i < parts.length; i++) {
      final path = parseCustomPath(parts[i].d);
      if (path == null) {
        throw CustomShapeException(CustomShapeProblem.badPath, i);
      }
      final b = path.bounds;
      if (!slack.containsRect(b)) {
        throw CustomShapeException(CustomShapeProblem.outOfBox, i);
      }
      drawn = drawn == null ? b : drawn.union(b);
    }
    if (drawn == null || (drawn.width <= 0 && drawn.height <= 0)) {
      throw const CustomShapeException(CustomShapeProblem.outOfBox);
    }
    final keptPorts = [
      for (final p in ports)
        if (p.x.isFinite && p.y.isFinite && slack.contains(Vec2(p.x, p.y))) p,
    ].take(CustomShapeLimits.maxPorts).toList(growable: false);
    var place = text;
    Rect2? box;
    if (place == CustomTextPlace.inside) {
      final t = textBox;
      final clipped =
          t == null ||
              !t.left.isFinite ||
              !t.top.isFinite ||
              !t.right.isFinite ||
              !t.bottom.isFinite
          ? null
          : t.intersection(view);
      if (clipped == null || clipped.isEmpty) {
        place = CustomTextPlace.below;
      } else {
        box = clipped;
      }
    }
    return CustomShapeSpec(
      name: _cut(name.trim(), CustomShapeLimits.maxName),
      keywords: [
        for (final k in keywords)
          if (k.trim().isNotEmpty) _cut(k.trim(), CustomShapeLimits.maxKeyword),
      ].take(CustomShapeLimits.maxKeywords).toList(growable: false),
      width: width,
      height: height,
      parts: List.unmodifiable(parts),
      ports: keptPorts,
      text: place,
      textBox: box,
    );
  }

  Map<String, Object?> toJson() => {
    'format': format,
    'version': version,
    'name': name,
    'kw': keywords,
    'w': _num(width),
    'h': _num(height),
    'parts': [
      for (final p in parts) {'d': p.d, 'paint': p.paint.name},
    ],
    'ports': [
      for (final p in ports) {'x': _num(p.x), 'y': _num(p.y), 'side': p.side},
    ],
    'text': text.name,
    if (textBox case final b?)
      'box': [_num(b.left), _num(b.top), _num(b.right), _num(b.bottom)],
  };

  Uint8List encode() => Uint8List.fromList(utf8.encode(jsonEncode(toJson())));

  ShapeDef toShapeDef(String id, {String? displayName}) {
    final art = [
      for (final p in parts)
        UnitDetail.path(parseCustomPath(p.d) ?? PathData.empty, p.paint.detail),
    ];
    final terminals = [
      for (var i = 0; i < ports.length; i++)
        SymbolTerminal('p${i + 1}', ports[i].x, ports[i].y, ports[i].direction),
    ];
    final anchors = <String, String>{};
    for (var i = 0; i < ports.length; i++) {
      anchors.putIfAbsent(ports[i].side, () => 'p${i + 1}');
    }
    var drawn = art.first.path.bounds;
    for (final d in art.skip(1)) {
      drawn = drawn.union(d.path.bounds);
    }
    final long = drawn.width > drawn.height ? drawn.width : drawn.height;
    final scale = long > 0 ? customShapeSide / long : 1.0;
    final band = text == CustomTextPlace.below
        ? SymbolShapeDef.symbolLabelHeight
        : 0.0;
    final name = displayName?.trim();
    return SymbolShapeDef(
      id: id,
      name: name == null || name.isEmpty ? this.name : name,
      art: art,
      terminals: terminals,
      anchors: anchors,
      textRect: text == CustomTextPlace.inside ? textBox : null,
      labelHeight: band,
      defaultWidth: _atLeast(drawn.width * scale),
      defaultHeight: _atLeast(drawn.height * scale) + band,
      keywords: keywords,
    );
  }
}

const double customShapeSide = 64;

PathData? parseCustomPath(String d) {
  if (d.trim().isEmpty || !_pathChars.hasMatch(d)) return null;
  final PathData path;
  try {
    path = PathData.parseSvg(d);
  } on Object {
    return null;
  }
  if (path.isEmpty || path.commands.length < _commandLetters(d)) return null;
  for (final c in path.commands) {
    for (final v in _points(c)) {
      if (!v.x.isFinite || !v.y.isFinite) return null;
    }
  }
  return path;
}

final RegExp _pathChars = RegExp(r'^[MmLlHhVvCcSsQqTtAaZz0-9eE.,+\-\s]+$');

int _commandLetters(String d) {
  var n = 0;
  for (final c in d.codeUnits) {
    if ((c >= 0x41 && c <= 0x5A || c >= 0x61 && c <= 0x7A) &&
        c != 0x65 &&
        c != 0x45) {
      n++;
    }
  }
  return n;
}

Iterable<Vec2> _points(PathCommand command) => switch (command) {
  MoveTo(:final p) || LineTo(:final p) => [p],
  QuadTo(:final c, :final p) => [c, p],
  CubicTo(:final c1, :final c2, :final p) => [c1, c2, p],
  ClosePath() => const [],
};

String _cut(String s, int max) =>
    s.length <= max ? s : s.substring(0, max).trimRight();

double _atLeast(double v) => v.isFinite && v >= 8 ? v : 8;

num _num(double v) => v == v.roundToDouble() && v.abs() < 1e15 ? v.toInt() : v;
