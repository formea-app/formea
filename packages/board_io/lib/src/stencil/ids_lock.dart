library;

import 'dart:convert';

const String idsLockFormat = 'boardpack-ids';

final class IdsLockEntry {
  const IdsLockEntry({
    required this.key,
    required this.id,
    required this.name,
    required this.art,
  });

  final String key;

  final String id;

  final String name;

  final String art;

  Map<String, Object?> toJson() => {
    'key': key,
    'id': id,
    'name': name,
    'art': art,
  };

  static IdsLockEntry? fromJson(Object? json) {
    if (json is! Map) return null;
    final key = json['key'], id = json['id'];
    if (key is! String || id is! String) return null;
    return IdsLockEntry(
      key: key,
      id: id,
      name: json['name'] is String ? json['name'] as String : id,
      art: json['art'] is String ? json['art'] as String : '',
    );
  }
}

final class IdsLock {
  const IdsLock({
    required this.pack,
    this.entries = const [],
    this.legacy = const [],
    this.aliases = const {},
  });

  const IdsLock.empty(this.pack)
    : entries = const [],
      legacy = const [],
      aliases = const {};

  final String pack;

  final List<IdsLockEntry> entries;

  final List<IdsLockEntry> legacy;

  final Map<String, String> aliases;

  Set<String> get allIds => {
    for (final e in entries) e.id,
    for (final e in legacy) e.id,
    ...aliases.keys,
  };

  static IdsLock decode(String text) => fromJson(jsonDecode(text));

  static IdsLock fromJson(Object? json) {
    if (json is! Map || json['format'] != idsLockFormat) {
      throw const FormatException('not an ids.lock file');
    }
    final pack = json['pack'];
    if (pack is! String) throw const FormatException('ids.lock without pack');
    List<IdsLockEntry> list(Object? v) => [
      if (v is List)
        for (final e in v) ?IdsLockEntry.fromJson(e),
    ];
    final aliases = json['aliases'];
    return IdsLock(
      pack: pack,
      entries: list(json['entries']),
      legacy: list(json['legacy']),
      aliases: {
        if (aliases is Map)
          for (final e in aliases.entries)
            if (e.key is String && e.value is String)
              e.key as String: e.value as String,
      },
    );
  }

  Map<String, Object?> toJson() {
    final sortedEntries = [...entries]..sort((a, b) => a.key.compareTo(b.key));
    final sortedLegacy = [...legacy]..sort((a, b) => a.id.compareTo(b.id));
    final aliasKeys = aliases.keys.toList()..sort();
    return {
      'format': idsLockFormat,
      'version': 1,
      'pack': pack,
      'entries': [for (final e in sortedEntries) e.toJson()],
      'legacy': [for (final e in sortedLegacy) e.toJson()],
      'aliases': {for (final k in aliasKeys) k: aliases[k]},
    };
  }

  String encode() =>
      '${const JsonEncoder.withIndent('  ').convert(toJson())}\n';
}
