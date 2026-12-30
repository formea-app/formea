library;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter/foundation.dart';

import 'library_entry.dart';

abstract final class SubjectIcons {
  static const String book = 'book';

  static const String flask = 'flask';

  static const String calculator = 'calculator';

  static const String globe = 'globe';

  static const String music = 'music';

  static const String palette = 'palette';

  static const String code = 'code';

  static const String languages = 'languages';

  static const String dumbbell = 'dumbbell';

  static const String landmark = 'landmark';

  static const String leaf = 'leaf';

  static const String atom = 'atom';

  static const List<String> all = [
    book,
    calculator,
    flask,
    atom,
    leaf,
    globe,
    landmark,
    languages,
    palette,
    music,
    code,
    dumbbell,
  ];

  static String resolve(String? id) => all.contains(id) ? id! : book;
}

@immutable
final class LibrarySubject {
  const LibrarySubject({
    required this.id,
    required this.name,
    required this.color,
    this.icon = SubjectIcons.book,
  });

  final String id;

  final String name;

  final ColorValue color;

  final String icon;

  LibrarySubject copyWith({String? name, ColorValue? color, String? icon}) =>
      LibrarySubject(
        id: id,
        name: name ?? this.name,
        color: color ?? this.color,
        icon: icon ?? this.icon,
      );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'color': color.toHex(),
    'icon': icon,
  };

  static LibrarySubject? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'];
    final name = json['name'];
    if (id is! String || !isValidLibraryId(id)) return null;
    if (name is! String || name.trim().isEmpty) return null;
    final icon = json['icon'];
    return LibrarySubject(
      id: id,
      name: name.trim(),
      color: ColorValue.fromJson(json['color']) ?? CoverDesigns.palette.first,
      icon: icon is String && icon.isNotEmpty ? icon : SubjectIcons.book,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LibrarySubject &&
      other.id == id &&
      other.name == name &&
      other.color == color &&
      other.icon == icon;

  @override
  int get hashCode => Object.hash(id, name, color, icon);

  @override
  String toString() => 'LibrarySubject($id, $name, ${color.toHex()}, $icon)';
}
