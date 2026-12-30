library;

import 'color.dart';

sealed class Fill {
  const Fill();

  static const Fill none = NoFill();

  Object toJson();

  static Fill fromJson(Object? json) {
    if (json is String) {
      final c = ColorValue.fromJson(json);
      if (c != null) return SolidFill(c);
    }
    return const NoFill();
  }
}

final class NoFill extends Fill {
  const NoFill();

  @override
  String toJson() => 'none';

  @override
  bool operator ==(Object other) => other is NoFill;

  @override
  int get hashCode => (NoFill).hashCode;

  @override
  String toString() => 'NoFill()';
}

final class SolidFill extends Fill {
  const SolidFill(this.color);

  final ColorValue color;

  @override
  String toJson() => color.toHex();

  @override
  bool operator ==(Object other) => other is SolidFill && other.color == color;

  @override
  int get hashCode => Object.hash(SolidFill, color);

  @override
  String toString() => 'SolidFill(${color.toHex()})';
}
