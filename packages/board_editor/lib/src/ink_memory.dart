library;

import 'package:board_core/board_core.dart';

final class BrushInk {
  const BrushInk({this.color, this.size});

  final ColorValue? color;

  final double? size;

  @override
  bool operator ==(Object other) =>
      other is BrushInk && other.color == color && other.size == size;

  @override
  int get hashCode => Object.hash(color, size);
}

final class SavedPen {
  const SavedPen({
    required this.brush,
    required this.color,
    required this.size,
  });

  final InkBrush brush;

  final ColorValue color;

  final double size;

  @override
  bool operator ==(Object other) =>
      other is SavedPen &&
      other.brush == brush &&
      other.color == color &&
      other.size == size;

  @override
  int get hashCode => Object.hash(brush, color, size);
}

final class InkMemory {
  const InkMemory({
    this.brush,
    this.brushes = const {},
    this.saved = const [],
    this.mixed = const [],
  });

  final InkBrush? brush;

  final Map<InkBrush, BrushInk> brushes;

  final List<SavedPen> saved;

  final List<ColorValue> mixed;

  static const int maxSaved = 3;

  static const int maxMixed = 4;

  static const ColorValue highlighterColor = ColorValue(0xFFFFD60A);

  static const double highlighterSize = 12;

  ({InkBrush brush, ColorValue color, double size}) resolve(
    Map<String, Object?> defaults, {
    Map<String, Object?> asked = const {},
  }) {
    final b = asked[_brush] == null
        ? brush ?? InkBrush.fromId(defaults[K.brush])
        : InkBrush.fromId(asked[_brush]);
    final chosen = brushes[b];
    final marks = b == InkBrush.highlighter;
    return (
      brush: b,
      color:
          ColorValue.fromJson(asked[_color]) ??
          chosen?.color ??
          (marks ? highlighterColor : null) ??
          ColorValue.fromJson(defaults[K.color]) ??
          ColorValue.ink,
      size:
          _positive(asked[_size]) ??
          chosen?.size ??
          (marks ? highlighterSize : null) ??
          _positive(defaults[K.size]) ??
          3,
    );
  }

  InkMemory remembering(
    Map<String, Object?> asked,
    Map<String, Object?> defaults,
  ) {
    final color = ColorValue.fromJson(asked[_color]);
    final size = _positive(asked[_size]);
    if (asked[_brush] == null && color == null && size == null) return this;
    final b = resolve(defaults, asked: asked).brush;
    final old = brushes[b] ?? const BrushInk();
    return _copy(
      brush: asked[_brush] == null ? brush : b,
      brushes: color == null && size == null
          ? brushes
          : Map.unmodifiable({
              ...brushes,
              b: BrushInk(color: color ?? old.color, size: size ?? old.size),
            }),
    );
  }

  InkMemory saving(SavedPen pen) =>
      saved.contains(pen) || saved.length >= maxSaved
      ? this
      : _copy(saved: List.unmodifiable([...saved, pen]));

  InkMemory forgetting(SavedPen pen) => saved.contains(pen)
      ? _copy(
          saved: List.unmodifiable([
            for (final p in saved)
              if (p != pen) p,
          ]),
        )
      : this;

  InkMemory mixing(ColorValue color) => _copy(
    mixed: List.unmodifiable(
      [
        color,
        for (final c in mixed)
          if (c != color) c,
      ].take(maxMixed),
    ),
  );

  InkMemory _copy({
    InkBrush? brush,
    Map<InkBrush, BrushInk>? brushes,
    List<SavedPen>? saved,
    List<ColorValue>? mixed,
  }) => InkMemory(
    brush: brush ?? this.brush,
    brushes: brushes ?? this.brushes,
    saved: saved ?? this.saved,
    mixed: mixed ?? this.mixed,
  );

  Map<String, Object?> toJson() => {
    _brush: ?brush?.id,
    'brushes': {
      for (final MapEntry(key: b, value: ink) in brushes.entries)
        b.id: {_color: ?ink.color?.toHex(), _size: ?ink.size},
    },
    if (saved.isNotEmpty)
      'saved': [
        for (final p in saved)
          {_brush: p.brush.id, _color: p.color.toHex(), _size: p.size},
      ],
    if (mixed.isNotEmpty) 'mixed': [for (final c in mixed) c.toHex()],
  };

  static InkMemory fromJson(Object? json) {
    if (json is! Map<String, Object?>) return const InkMemory();
    final list = json['brushes'];
    final saved = json['saved'], mixed = json['mixed'];
    return InkMemory(
      saved: List.unmodifiable(
        {
          if (saved is List<Object?>)
            for (final p in saved)
              if (p is Map<String, Object?>)
                if ((
                      _known(p[_brush]),
                      ColorValue.fromJson(p[_color]),
                      _positive(p[_size]),
                    )
                    case (final b?, final color?, final size?))
                  SavedPen(brush: b, color: color, size: size),
        }.take(maxSaved),
      ),
      mixed: List.unmodifiable(
        {
          if (mixed is List<Object?>)
            for (final c in mixed) ?ColorValue.fromJson(c),
        }.take(maxMixed),
      ),
      brush: _known(json[_brush]),
      brushes: Map.unmodifiable({
        if (list is Map<String, Object?>)
          for (final MapEntry(:key, :value) in list.entries)
            if (_known(key) case final b? when value is Map<String, Object?>)
              b: BrushInk(
                color: ColorValue.fromJson(value[_color]),
                size: _positive(value[_size]),
              ),
      }),
    );
  }

  static InkBrush? _known(Object? id) {
    for (final b in InkBrush.values) {
      if (b.id == id) return b;
    }
    return null;
  }

  static bool _sameList(List<Object> a, List<Object> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static double? _positive(Object? v) =>
      v is num && v.isFinite && v > 0 ? v.toDouble() : null;

  static const String _brush = 'brush';
  static const String _color = 'color';
  static const String _size = 'size';

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    if (other is! InkMemory || other.brush != brush) return false;
    if (other.brushes.length != brushes.length) return false;
    if (!_sameList(other.saved, saved) || !_sameList(other.mixed, mixed)) {
      return false;
    }
    for (final MapEntry(:key, :value) in brushes.entries) {
      if (other.brushes[key] != value) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    brush,
    Object.hashAllUnordered([
      for (final e in brushes.entries) Object.hash(e.key, e.value),
    ]),
    Object.hashAll(saved),
    Object.hashAll(mixed),
  );
}
