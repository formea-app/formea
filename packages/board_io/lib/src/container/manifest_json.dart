library;

import 'package:board_core/board_core.dart';

import 'board_file.dart';

abstract final class ManifestKeys {
  static const String format = 'format';

  static const String formatVersion = 'formatVersion';

  static const String minReaderVersion = 'minReaderVersion';

  static const String generator = 'generator';

  static const String createdAt = 'createdAt';

  static const String modifiedAt = 'modifiedAt';

  static const String title = 'title';

  static const String profile = 'profile';

  static const String pageCount = 'pageCount';

  static const String nodeCount = 'nodeCount';

  static const String assets = 'assets';

  static const String assetId = 'id';

  static const String assetMime = 'mime';

  static const String assetSize = 'size';

  static const String assetName = 'name';

  static const List<String> order = [
    format,
    formatVersion,
    minReaderVersion,
    generator,
    createdAt,
    modifiedAt,
    title,
    profile,
    pageCount,
    nodeCount,
    assets,
  ];

  static const List<String> assetOrder = [
    assetId,
    assetMime,
    assetSize,
    assetName,
  ];
}

Json manifestToJson(FileManifest m) => {
  for (final e in m.extra.entries)
    if (!ManifestKeys.order.contains(e.key)) e.key: e.value,
  ManifestKeys.format: FileManifest.formatId,
  ManifestKeys.formatVersion: m.formatVersion,
  ManifestKeys.minReaderVersion: m.minReaderVersion,
  ManifestKeys.generator: m.generator,
  ManifestKeys.createdAt: ?_formatTime(m.createdAt),
  ManifestKeys.modifiedAt: ?_formatTime(m.modifiedAt),
  ManifestKeys.title: ?m.title,
  ManifestKeys.profile: m.profile.id,
  ManifestKeys.pageCount: m.pageCount,
  ManifestKeys.nodeCount: m.nodeCount,
  ManifestKeys.assets: [
    for (final a in m.assets)
      {
        ManifestKeys.assetId: a.id,
        ManifestKeys.assetMime: a.mime,
        ManifestKeys.assetSize: a.size,
        ManifestKeys.assetName: ?a.name,
      },
  ],
};

FileManifest? manifestFromJson(Json json) {
  final version = _int(json[ManifestKeys.formatVersion]);
  if (version == null || version < 0) return null;
  final minReader = _int(json[ManifestKeys.minReaderVersion]) ?? version;
  final assets = <AssetInfo>[];
  final seen = <String>{};
  if (json[ManifestKeys.assets] case final List<Object?> list) {
    for (final e in list) {
      if (e is! Map<String, Object?>) continue;
      final id = e[ManifestKeys.assetId];
      if (id is! String || !isAssetId(id) || !seen.add(id)) continue;
      final mime = e[ManifestKeys.assetMime];
      final name = e[ManifestKeys.assetName];
      assets.add(
        AssetInfo(
          id: id,
          mime: mime is String && mime.isNotEmpty
              ? mime
              : 'application/octet-stream',
          size: _int(e[ManifestKeys.assetSize]) ?? 0,
          name: name is String ? name : null,
        ),
      );
    }
  }
  final title = json[ManifestKeys.title];
  final generator = json[ManifestKeys.generator];
  return FileManifest(
    formatVersion: version,
    minReaderVersion: minReader,
    generator: generator is String ? generator : '',
    createdAt: _parseTime(json[ManifestKeys.createdAt]),
    modifiedAt: _parseTime(json[ManifestKeys.modifiedAt]),
    title: title is String ? title : null,
    profile: BoardProfile.fromId(json[ManifestKeys.profile]),
    pageCount: _int(json[ManifestKeys.pageCount]) ?? 0,
    nodeCount: _int(json[ManifestKeys.nodeCount]) ?? 0,
    assets: List.unmodifiable(assets),
    extra: Map<String, Object?>.unmodifiable({
      for (final e in json.entries)
        if (!ManifestKeys.order.contains(e.key)) e.key: e.value,
    }),
  );
}

int? _int(Object? v) => switch (v) {
  final int i => i,
  final double d when d.isFinite && d == d.truncateToDouble() => d.toInt(),
  _ => null,
};

String? _formatTime(DateTime? t) {
  if (t == null) return null;
  final u = t.toUtc();
  String two(int v) => v.toString().padLeft(2, '0');
  final y = u.year.toString().padLeft(4, '0');
  final base =
      '$y-${two(u.month)}-${two(u.day)}T${two(u.hour)}:${two(u.minute)}:'
      '${two(u.second)}';
  return u.millisecond == 0
      ? '${base}Z'
      : '$base.${u.millisecond.toString().padLeft(3, '0')}Z';
}

DateTime? _parseTime(Object? v) =>
    v is String ? DateTime.tryParse(v)?.toUtc() : null;

DateTime? normalizeManifestTime(DateTime? t) {
  if (t == null) return null;
  final u = t.toUtc();
  return DateTime.fromMillisecondsSinceEpoch(
    u.millisecondsSinceEpoch,
    isUtc: true,
  );
}
