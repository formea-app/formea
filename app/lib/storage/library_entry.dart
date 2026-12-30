library;

import 'package:board_core/board_core.dart';
import 'package:flutter/foundation.dart';

final RegExp _idPattern = RegExp(r'^[0-9A-Za-z_-]{1,64}$');

bool isValidLibraryId(String id) => _idPattern.hasMatch(id);

@immutable
final class LibraryEntry {
  const LibraryEntry({
    required this.id,
    required this.title,
    required this.profile,
    required this.createdAt,
    required this.modifiedAt,
    this.favorite = false,
    this.trashedAt,
    this.cover,
    this.coverColor,
    this.subject,
  });

  final String id;

  final String? title;

  final BoardProfile profile;

  final DateTime createdAt;

  final DateTime modifiedAt;

  final bool favorite;

  final DateTime? trashedAt;

  final String? cover;

  final ColorValue? coverColor;

  final String? subject;

  bool get isTrashed => trashedAt != null;

  LibraryEntry copyWith({
    String? title,
    BoardProfile? profile,
    DateTime? modifiedAt,
    bool? favorite,
    ({DateTime? value})? trashedAt,
    ({String? value})? subject,
  }) => LibraryEntry(
    id: id,
    title: title ?? this.title,
    profile: profile ?? this.profile,
    createdAt: createdAt,
    modifiedAt: modifiedAt ?? this.modifiedAt,
    favorite: favorite ?? this.favorite,
    trashedAt: trashedAt == null ? this.trashedAt : trashedAt.value,
    cover: cover,
    coverColor: coverColor,
    subject: subject == null ? this.subject : subject.value,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'title': ?title,
    'profile': profile.id,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'modifiedAt': modifiedAt.toUtc().toIso8601String(),
    if (favorite) 'favorite': true,
    if (trashedAt != null) 'trashedAt': trashedAt!.toUtc().toIso8601String(),
    'cover': ?cover,
    if (coverColor != null) 'coverColor': coverColor!.toHex(),
    'subject': ?subject,
  };

  static LibraryEntry? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'];
    final created = _date(json['createdAt']);
    final modified = _date(json['modifiedAt']);
    if (id is! String || !isValidLibraryId(id)) return null;
    if (created == null || modified == null) return null;
    final title = json['title'];
    final cover = json['cover'];
    final subject = json['subject'];
    return LibraryEntry(
      id: id,
      title: title is String ? title : null,
      profile: BoardProfile.fromId(json['profile']),
      createdAt: created,
      modifiedAt: modified,
      favorite: json['favorite'] == true,
      trashedAt: _date(json['trashedAt']),
      cover: cover is String && cover.isNotEmpty ? cover : null,
      coverColor: ColorValue.fromJson(json['coverColor']),
      subject: subject is String && isValidLibraryId(subject) ? subject : null,
    );
  }

  static DateTime? _date(Object? v) =>
      v is String ? DateTime.tryParse(v)?.toLocal() : null;
}
