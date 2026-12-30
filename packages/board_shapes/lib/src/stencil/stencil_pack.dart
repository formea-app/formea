library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';

import 'gzip.dart';
import 'pack_json_reader.dart';
import 'stencil_art.dart';
import 'stencil_shape_def.dart';

const String stencilPackFormat = 'boardpack';

const int stencilPackVersion = 1;

final RegExp stencilIdPattern = RegExp(r'^[a-z0-9]+\.[A-Za-z0-9]+$');

final RegExp stencilPackIdPattern = RegExp(r'^[a-z0-9]+$');

final class StencilPackSource {
  const StencilPackSource({this.name, this.release, this.url});

  final String? name;

  final String? release;

  final String? url;
}

final class StencilPack {
  StencilPack._({
    required this.id,
    required this.name,
    required this.group,
    required this.notice,
    required this.source,
    required this.categories,
    required this.stencils,
    required Map<String, StencilShapeDef> byId,
    required Map<String, StencilShapeDef> aliases,
  }) : _byId = byId,
       _aliases = aliases;

  factory StencilPack.decode(Uint8List bytes) {
    final json = isGzip(bytes) ? gunzip(bytes) : bytes;
    return _decode(json);
  }

  final String id;

  final String name;

  final String group;

  final String? notice;

  final StencilPackSource source;

  final List<String> categories;

  final List<StencilShapeDef> stencils;

  final Map<String, StencilShapeDef> _byId;
  final Map<String, StencilShapeDef> _aliases;

  ShapeLibrary? _library;

  ShapeLibrary get library => _library ??= ShapeLibrary(
    id: id,
    name: name,
    group: group,
    notice: notice,
    shapes: List.unmodifiable([
      for (final s in stencils)
        if (!s.legacy) s,
    ]),
  );

  StencilShapeDef? resolve(String id) => _byId[id] ?? _aliases[id];

  Map<String, StencilShapeDef> get aliases => _aliases;
}

StencilPack _decode(Uint8List bytes) {
  final r = PackJsonReader(bytes)..skipBom();
  String? format;
  Object? version;
  String? id;
  String? name;
  String? group;
  String? notice;
  var source = const StencilPackSource();
  final categories = <String>[];
  final raw = <_RawStencil>[];
  r.readObject((key) {
    switch (key) {
      case 'format':
        format = _str(r.value());
      case 'version':
        version = r.value();
      case 'id':
        id = _str(r.value());
      case 'name':
        name = _str(r.value());
      case 'group':
        group = _str(r.value());
      case 'notice':
        notice = _str(r.value());
      case 'source':
        final s = r.value();
        if (s is Map<String, Object?>) {
          source = StencilPackSource(
            name: _str(s['name']),
            release: _str(s['release']),
            url: _str(s['url']),
          );
        }
      case 'categories':
        final c = r.value();
        if (c is List<Object?>) {
          for (final v in c) {
            categories.add(_str(v) ?? '');
          }
        }
      case 'stencils':
        if (r.peek() != 0x5B) {
          r.skip();
        } else {
          r.readArray((_) => raw.add(_readStencil(r)));
        }
      default:
        r.skip();
    }
  });
  r.skipSpace();
  if (r.pos != bytes.length) {
    throw FormatException('trailing data after the pack', null, r.pos);
  }
  if (format != stencilPackFormat) {
    throw FormatException('not a stencil pack (format "$format")');
  }
  final v = version;
  if (v is! int || v < 1) throw const FormatException('missing pack version');
  if (v > stencilPackVersion) {
    throw FormatException('pack version $v is newer than this app reads');
  }
  final packId = id;
  if (packId == null || !stencilPackIdPattern.hasMatch(packId)) {
    throw FormatException('bad pack id "$packId"');
  }

  final stencils = <StencilShapeDef>[];
  final byId = <String, StencilShapeDef>{};
  final pendingAliases = <(String, StencilShapeDef)>[];
  final prefix = '$packId.';
  for (final s in raw) {
    final sid = s.id;
    if (sid == null ||
        !stencilIdPattern.hasMatch(sid) ||
        !sid.startsWith(prefix) ||
        byId.containsKey(sid)) {
      continue;
    }
    final w = s.w, h = s.h;
    if (w == null || h == null || !(w > 0) || !(h > 0)) continue;
    if (!w.isFinite || !h.isFinite) continue;
    final cat = s.cat;
    final start = s.artStart, end = s.artEnd;
    final def = StencilShapeDef(
      id: sid,
      name: s.name ?? sid.substring(prefix.length),
      viewWidth: w,
      viewHeight: h,
      category: cat != null && cat >= 0 && cat < categories.length
          ? categories[cat]
          : null,
      keywords: List.unmodifiable(s.keywords),
      hasText: s.label,
      legacy: s.legacy,
      defaultWidth: s.dw,
      defaultHeight: s.dh,
      loadArt: start == null || end == null
          ? () => const []
          : () => decodeStencilArt(
              jsonDecode(utf8.decode(Uint8List.sublistView(bytes, start, end))),
            ),
    );
    stencils.add(def);
    byId[sid] = def;
    for (final a in s.aliases) {
      pendingAliases.add((a, def));
    }
  }
  final aliases = <String, StencilShapeDef>{};
  for (final (alias, def) in pendingAliases) {
    if (!stencilIdPattern.hasMatch(alias) || !alias.startsWith(prefix)) {
      continue;
    }
    if (byId.containsKey(alias) || aliases.containsKey(alias)) continue;
    aliases[alias] = def;
  }
  return StencilPack._(
    id: packId,
    name: name ?? packId,
    group: group ?? 'General',
    notice: notice,
    source: source,
    categories: List.unmodifiable(categories),
    stencils: List.unmodifiable(stencils),
    byId: Map.unmodifiable(byId),
    aliases: Map.unmodifiable(aliases),
  );
}

final class _RawStencil {
  String? id;
  String? name;
  int? cat;
  List<String> keywords = const [];
  List<String> aliases = const [];
  double? w;
  double? h;
  double? dw;
  double? dh;
  bool legacy = false;
  bool label = true;
  int? artStart;
  int? artEnd;
}

_RawStencil _readStencil(PackJsonReader r) {
  final s = _RawStencil();
  if (r.peek() != 0x7B) {
    r.skip();
    return s;
  }
  r.readObject((key) {
    switch (key) {
      case 'art':
        r.skipSpace();
        final start = r.pos;
        r.skip();
        s.artStart = start;
        s.artEnd = r.pos;
      case 'id':
        s.id = _str(r.value());
      case 'name':
        s.name = _str(r.value());
      case 'cat':
        final v = r.value();
        s.cat = v is int ? v : null;
      case 'kw':
        s.keywords = _strings(r.value());
      case 'aliases':
        s.aliases = _strings(r.value());
      case 'w':
        s.w = _num(r.value());
      case 'h':
        s.h = _num(r.value());
      case 'dw':
        s.dw = _num(r.value());
      case 'dh':
        s.dh = _num(r.value());
      case 'legacy':
        s.legacy = r.value() == true;
      case 'label':
        s.label = r.value() != false;
      default:
        r.skip();
    }
  });
  return s;
}

String? _str(Object? v) => v is String ? v : null;

double? _num(Object? v) => v is num ? v.toDouble() : null;

List<String> _strings(Object? v) => v is List<Object?>
    ? [
        for (final e in v)
          if (e is String) e,
      ]
    : const [];
