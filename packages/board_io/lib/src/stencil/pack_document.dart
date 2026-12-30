library;

import 'dart:convert';
import 'dart:typed_data';

import 'pack_art.dart';
import 'pack_gzip.dart';

const String packFormat = 'boardpack';

const int packFormatVersion = 1;

final RegExp packIdPattern = RegExp(r'^[a-z0-9]+$');

final RegExp packStencilIdPattern = RegExp(r'^[a-z0-9]+\.[A-Za-z0-9]+$');

const int maxPackBytes = 128 << 20;

final class PackStencil {
  const PackStencil({
    required this.id,
    required this.name,
    required this.width,
    required this.height,
    required this.art,
    this.category,
    this.keywords = const [],
    this.aliases = const [],
    this.legacy = false,
    this.label = true,
    this.defaultWidth,
    this.defaultHeight,
    this.extra = const {},
  });

  final String id;

  final String name;

  final int? category;

  final List<String> keywords;

  final double width;

  final double height;

  final List<String> aliases;

  final bool legacy;

  final bool label;

  final double? defaultWidth;

  final double? defaultHeight;

  final List<ArtLayer> art;

  final Map<String, Object?> extra;

  PackStencil copyWith({
    String? id,
    String? name,
    int? category,
    List<String>? aliases,
    bool? legacy,
    List<String>? keywords,
  }) => PackStencil(
    id: id ?? this.id,
    name: name ?? this.name,
    width: width,
    height: height,
    art: art,
    category: category ?? this.category,
    keywords: keywords ?? this.keywords,
    aliases: aliases ?? this.aliases,
    legacy: legacy ?? this.legacy,
    label: label,
    defaultWidth: defaultWidth,
    defaultHeight: defaultHeight,
    extra: extra,
  );

  static PackStencil? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'];
    final w = json['w'];
    final h = json['h'];
    if (id is! String || w is! num || h is! num) return null;
    final cat = json['cat'];
    final dw = json['dw'];
    final dh = json['dh'];
    final art = json['art'];
    return PackStencil(
      id: id,
      name: json['name'] is String ? json['name']! as String : id,
      width: w.toDouble(),
      height: h.toDouble(),
      category: cat is int ? cat : null,
      keywords: _strings(json['kw']),
      aliases: _strings(json['aliases']),
      legacy: json['legacy'] == true,
      label: json['label'] != false,
      defaultWidth: dw is num ? dw.toDouble() : null,
      defaultHeight: dh is num ? dh.toDouble() : null,
      art: [
        if (art is List<Object?>)
          for (final a in art) ?ArtLayer.fromJson(a),
      ],
      extra: packExtraKeys(json, const {
        'id',
        'name',
        'cat',
        'kw',
        'w',
        'h',
        'aliases',
        'legacy',
        'label',
        'dw',
        'dh',
        'art',
      }),
    );
  }

  Map<String, Object?> toJson({int precision = 3}) => {
    'id': id,
    'name': name,
    if (category != null) 'cat': category,
    if (keywords.isNotEmpty) 'kw': keywords,
    'w': roundTo(width, precision),
    'h': roundTo(height, precision),
    if (aliases.isNotEmpty) 'aliases': aliases,
    if (legacy) 'legacy': true,
    if (!label) 'label': false,
    if (defaultWidth != null) 'dw': roundTo(defaultWidth!, 2),
    if (defaultHeight != null) 'dh': roundTo(defaultHeight!, 2),
    'art': [for (final a in art) a.toJson(precision: precision)],
    ...extra,
  };
}

final class PackDocument {
  const PackDocument({
    required this.id,
    required this.name,
    required this.stencils,
    this.group = 'General',
    this.notice,
    this.sourceName,
    this.sourceRelease,
    this.sourceUrl,
    this.categories = const [],
    this.version = packFormatVersion,
    this.extra = const {},
    this.sourceExtra = const {},
  });

  final String id;

  final String name;

  final String group;

  final String? notice;

  final String? sourceName;

  final String? sourceRelease;

  final String? sourceUrl;

  final List<String> categories;

  final List<PackStencil> stencils;

  final int version;

  final Map<String, Object?> extra;

  final Map<String, Object?> sourceExtra;

  static PackDocument decode(Uint8List bytes) {
    final plain = bytes.length >= 2 && bytes[0] == 0x1F && bytes[1] == 0x8B
        ? gunzipPack(bytes, maxOutput: maxPackBytes)
        : bytes;
    final Object? json = jsonDecode(utf8.decode(plain));
    return fromJson(json);
  }

  static PackDocument fromJson(Object? json) {
    if (json is! Map<String, Object?> || json['format'] != packFormat) {
      throw const FormatException('not a stencil pack');
    }
    final version = json['version'];
    if (version is! int || version < 1 || version > packFormatVersion) {
      throw FormatException('unsupported pack version $version');
    }
    final id = json['id'];
    if (id is! String || !packIdPattern.hasMatch(id)) {
      throw FormatException('bad pack id "$id"');
    }
    final source = json['source'];
    final src = source is Map<String, Object?>
        ? source
        : const <String, Object?>{};
    final stencils = json['stencils'];
    return PackDocument(
      id: id,
      name: json['name'] is String ? json['name']! as String : id,
      group: json['group'] is String ? json['group']! as String : 'General',
      notice: json['notice'] is String ? json['notice']! as String : null,
      sourceName: src['name'] is String ? src['name']! as String : null,
      sourceRelease: src['release'] is String
          ? src['release']! as String
          : null,
      sourceUrl: src['url'] is String ? src['url']! as String : null,
      categories: _strings(json['categories']),
      stencils: [
        if (stencils is List<Object?>)
          for (final s in stencils) ?PackStencil.fromJson(s),
      ],
      version: version,
      extra: packExtraKeys(json, const {
        'format',
        'version',
        'id',
        'name',
        'group',
        'notice',
        'source',
        'categories',
        'stencils',
      }),
      sourceExtra: packExtraKeys(src, const {'name', 'release', 'url'}),
    );
  }

  Map<String, Object?> toJson({int precision = 3}) => {
    'format': packFormat,
    'version': packFormatVersion,
    'id': id,
    'name': name,
    'group': group,
    if (notice != null) 'notice': notice,
    if (sourceName != null ||
        sourceRelease != null ||
        sourceUrl != null ||
        sourceExtra.isNotEmpty)
      'source': {
        if (sourceName != null) 'name': sourceName,
        if (sourceRelease != null) 'release': sourceRelease,
        if (sourceUrl != null) 'url': sourceUrl,
        ...sourceExtra,
      },
    'categories': categories,
    'stencils': [for (final s in stencils) s.toJson(precision: precision)],
    ...extra,
  };

  Uint8List encodeJson({int precision = 3}) =>
      Uint8List.fromList(utf8.encode(jsonEncode(toJson(precision: precision))));

  Uint8List encode({int precision = 3}) =>
      gzipPack(encodeJson(precision: precision));
}

List<String> _strings(Object? v) => v is List<Object?>
    ? [
        for (final e in v)
          if (e is String) e,
      ]
    : const [];
