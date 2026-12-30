library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:board_io/board_io.dart';
import 'package:path/path.dart' as p;

import 'library_entry.dart';
import 'storage_fs.dart';

const Duration versionInterval = Duration(minutes: 10);

const int recentVersions = 20;

const int versionDays = 30;

const int maxVersionBytes = 100 << 20;

final class DocumentVersion {
  const DocumentVersion({
    required this.at,
    required this.taken,
    required this.size,
    required this.pages,
    required this.hash,
    required this.assets,
  });

  final DateTime at;

  final DateTime taken;

  final int size;

  final int pages;

  final String hash;

  final List<String> assets;

  Map<String, Object?> _toJson() => {
    'at': at.millisecondsSinceEpoch,
    'taken': taken.millisecondsSinceEpoch,
    'size': size,
    'pages': pages,
    'hash': hash,
    if (assets.isNotEmpty) 'assets': assets,
  };

  static DocumentVersion? _fromJson(Object? json) {
    if (json case {
      'at': final int at,
      'taken': final int taken,
      'size': final int size,
      'pages': final int pages,
      'hash': final String hash,
    }) {
      final assets = json['assets'];
      return DocumentVersion(
        at: DateTime.fromMillisecondsSinceEpoch(at),
        taken: DateTime.fromMillisecondsSinceEpoch(taken),
        size: size,
        pages: pages,
        hash: hash,
        assets: [
          if (assets is List)
            for (final a in assets)
              if (a is String && isAssetId(a)) a,
        ],
      );
    }
    return null;
  }
}

final class DocumentVersions {
  DocumentVersions(
    this.fs,
    this.root,
    this._now, {
    this.maxBytes = maxVersionBytes,
  });

  final StorageFs fs;

  final String root;

  final int maxBytes;

  final DateTime Function() _now;

  Map<String, List<DocumentVersion>>? _kept;

  final Map<String, int> _assets = {};

  final Map<String, Set<String>> _inFile = {};

  String get _indexPath => p.join(root, 'index.json');
  String _path(String id, DateTime at) =>
      p.join(root, '$id.${at.millisecondsSinceEpoch}.$_ext');
  String _assetPath(String asset) => p.join(root, 'assets', asset);
  static const String _ext = BoardCodec.fileExtension;

  Future<List<DocumentVersion>> of(String id) async =>
      [...?(await _load())[id]].reversed.toList();

  Future<void> beforeSave(
    String id,
    Uint8List next,
    Future<Uint8List?> Function() current,
  ) async {
    final kept = await _load();
    final coming = {for (final a in BoardCodec.peekManifest(next).assets) a.id};
    final before = _inFile[id];
    _inFile[id] = coming;
    final last = kept[id]?.lastOrNull;
    final due =
        last == null || _now().difference(last.taken).abs() >= versionInterval;
    final leaves = before == null || before.any((a) => !coming.contains(a));
    if (!due && !(leaves && _shown(id).isNotEmpty)) return;
    final file = await current();
    if (file == null) return;
    await _put(id, file, due: due, staying: coming);
  }

  Future<void> keep(String id, Uint8List file) async {
    await _load();
    await _put(id, file, due: true);
  }

  Future<BoardFile?> read(String id, DateTime at) async {
    final v = (await _load())[id]?.where((v) => v.at == at).firstOrNull;
    if (v == null) return null;
    final bytes = await fs.read(_path(id, at));
    if (bytes == null) return null;
    final BoardFile file;
    try {
      file = BoardCodec.decode(bytes);
    } on BoardFormatException {
      return null;
    }
    final infos = {for (final a in file.manifest.assets) a.id: a};
    final assets = <String, AssetBlob>{};
    for (final id in v.assets) {
      final info = infos[id];
      if (info == null || !_assets.containsKey(id)) continue;
      final b = await fs.read(_assetPath(id));
      if (b == null || assetIdOf(b) != id) continue;
      assets[id] = AssetBlob(
        id: id,
        mime: info.mime,
        bytes: b,
        name: info.name,
      );
    }
    return BoardFile(
      document: file.document,
      manifest: file.manifest,
      preview: file.preview,
      assets: assets,
    );
  }

  Future<Uint8List?> preview(String id, DateTime at) async {
    final bytes = await fs.read(_path(id, at));
    if (bytes == null) return null;
    try {
      return BoardCodec.readPreview(bytes);
    } on BoardFormatException {
      return null;
    }
  }

  Future<void> forget(String id) async {
    final kept = await _load();
    _inFile.remove(id);
    final gone = kept.remove(id);
    if (gone == null) return;
    final assets = _unshown();
    await _writeIndex();
    await _delete({id: gone}, assets);
  }

  Set<String> _shown(String id) => {
    for (final v in _kept?[id] ?? const <DocumentVersion>[])
      for (final a in v.assets)
        if (!_assets.containsKey(a)) a,
  };

  Future<void> _put(
    String id,
    Uint8List file, {
    required bool due,
    Set<String>? staying,
  }) async {
    final kept = _kept!;
    var changed = false;
    if (due) {
      final lean = BoardCodec.withoutAssets(file);
      final list = kept[id] ??= [];
      if (list.lastOrNull?.hash != lean.documentHash) {
        var at = DateTime.fromMillisecondsSinceEpoch(
          (lean.manifest.modifiedAt ?? _now()).millisecondsSinceEpoch,
        );
        while (list.any((v) => v.at == at)) {
          at = at.add(const Duration(milliseconds: 1));
        }
        await fs.writeAtomic(_path(id, at), lean.bytes);
        list
          ..add(
            DocumentVersion(
              at: at,
              taken: _now(),
              size: lean.bytes.length,
              pages: lean.manifest.pageCount,
              hash: lean.documentHash,
              assets: [for (final a in lean.manifest.assets) a.id],
            ),
          )
          ..sort((a, b) => a.at.compareTo(b.at));
        changed = true;
      }
      if (list.isEmpty) kept.remove(id);
    }
    final leaving = staying == null
        ? const <String>{}
        : _shown(id).difference(staying);
    if (leaving.isNotEmpty) {
      for (final a in BoardCodec.readAssets(file, leaving)) {
        await fs.writeAtomic(_assetPath(a.id), a.bytes);
        _assets[a.id] = a.bytes.length;
        changed = true;
      }
    }
    if (!changed) return;
    final gone = {id: _thin(id), ..._shrink()};
    final assets = _unshown();
    await _writeIndex();
    await _delete(gone, assets);
  }

  List<DocumentVersion> _thin(String id) {
    final list = _kept![id];
    if (list == null || list.length <= recentVersions) return const [];
    final oldest = _now().subtract(const Duration(days: versionDays));
    final gone = <DocumentVersion>[];
    for (var i = 0; i < list.length - recentVersions; i++) {
      final a = list[i].at, b = list[i + 1].at;
      final lastOfDay =
          a.year != b.year || a.month != b.month || a.day != b.day;
      if (!lastOfDay || a.isBefore(oldest)) gone.add(list[i]);
    }
    list.removeWhere(gone.contains);
    return gone;
  }

  Map<String, List<DocumentVersion>> _shrink() {
    final kept = _kept!;
    final gone = <String, List<DocumentVersion>>{};
    while (true) {
      final shown = <String>{
        for (final l in kept.values)
          for (final v in l) ...v.assets,
      };
      var total = 0;
      for (final e in _assets.entries) {
        if (shown.contains(e.key)) total += e.value;
      }
      String? largest;
      var most = -1;
      for (final e in kept.entries) {
        final size = _sizeOf(e.value);
        total += e.value.fold(0, (n, v) => n + v.size);
        if (e.value.length > 1 && size > most) {
          most = size;
          largest = e.key;
        }
      }
      if (total <= maxBytes || largest == null) return gone;
      (gone[largest] ??= []).add(kept[largest]!.removeAt(0));
    }
  }

  int _sizeOf(List<DocumentVersion> list) {
    var n = 0;
    for (final v in list) {
      n += v.size;
    }
    for (final a in {for (final v in list) ...v.assets}) {
      n += _assets[a] ?? 0;
    }
    return n;
  }

  List<String> _unshown() {
    final shown = <String>{
      for (final l in _kept!.values)
        for (final v in l) ...v.assets,
    };
    final gone = [
      for (final a in _assets.keys)
        if (!shown.contains(a)) a,
    ];
    gone.forEach(_assets.remove);
    return gone;
  }

  Future<void> _delete(
    Map<String, List<DocumentVersion>> versions,
    List<String> assets,
  ) async {
    for (final e in versions.entries) {
      for (final v in e.value) {
        await fs.delete(_path(e.key, v.at));
      }
    }
    for (final a in assets) {
      await fs.delete(_assetPath(a));
    }
  }

  Future<void> _writeIndex() => fs.writeAtomic(
    _indexPath,
    utf8.encode(
      jsonEncode({
        'version': 1,
        'documents': {
          for (final e in _kept!.entries)
            e.key: [for (final v in e.value) v._toJson()],
        },
        'assets': _assets,
      }),
    ),
  );

  Future<Map<String, List<DocumentVersion>>> _load() async {
    final known = _kept;
    if (known != null) return known;
    final out = <String, List<DocumentVersion>>{};
    final sizes = <String, Object?>{};
    final files = {...await fs.list(root)};
    final bytes = await fs.read(_indexPath);
    if (bytes != null) {
      try {
        final json = jsonDecode(utf8.decode(bytes));
        if (json case {'assets': final Map<String, Object?> assets}) {
          sizes.addAll(assets);
        }
        if (json case {'documents': final Map<String, Object?> documents}) {
          for (final e in documents.entries) {
            final list = e.value;
            if (!isValidLibraryId(e.key) || list is! List) continue;
            for (final raw in list) {
              final v = DocumentVersion._fromJson(raw);
              if (v == null) continue;
              if (!files.remove(p.basename(_path(e.key, v.at)))) continue;
              (out[e.key] ??= []).add(v);
            }
          }
        }
      } on FormatException {}
    }
    for (final name in files) {
      final parts = name.split('.');
      final ms = parts.length == 3 ? int.tryParse(parts[1]) : null;
      if (ms == null || parts[2] != _ext || !isValidLibraryId(parts[0])) {
        continue;
      }
      final b = await fs.read(p.join(root, name));
      if (b == null) continue;
      try {
        final lean = BoardCodec.withoutAssets(b);
        final at = DateTime.fromMillisecondsSinceEpoch(ms);
        (out[parts[0]] ??= []).add(
          DocumentVersion(
            at: at,
            taken: at,
            size: b.length,
            pages: lean.manifest.pageCount,
            hash: lean.documentHash,
            assets: [for (final a in lean.manifest.assets) a.id],
          ),
        );
      } on BoardFormatException {}
    }
    for (final l in out.values) {
      l.sort((a, b) => a.at.compareTo(b.at));
    }
    for (final a in await fs.list(p.join(root, 'assets'))) {
      if (!isAssetId(a)) continue;
      final size = sizes[a];
      _assets[a] = size is int
          ? size
          : (await fs.read(_assetPath(a)))?.length ?? 0;
    }
    return _kept = out;
  }
}
