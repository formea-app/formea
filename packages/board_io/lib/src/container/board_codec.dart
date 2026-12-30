library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';

import '../drawio/drawio_replaced.dart';
import 'board_file.dart';
import 'canonical_json.dart';
import 'errors.dart';
import 'manifest_json.dart';
import 'migrations.dart';
import 'zip_reader.dart';
import 'zip_writer.dart';

abstract final class BoardCodec {
  static const String fileExtension = 'formea';

  static const String legacyExtension = 'board';

  static const int formatVersion = 1;

  static const int minReaderVersion = 1;

  static const String manifestEntry = 'manifest.json';

  static const String documentEntry = 'document.json';

  static const String previewEntry = 'preview.png';

  static const String assetPrefix = 'assets/';

  static const int maxUncompressedSize = 1 << 30;

  static const int maxEntries = 20000;

  static const int maxNodes = 1000000;

  static const int maxJsonDepth = 128;

  static const int maxManifestSize = 8 << 20;

  static const Set<String> storedMimeTypes = {
    'application/pdf',
    'image/png',
    'image/jpeg',
    'image/gif',
    'image/webp',
    'image/avif',
    'image/heic',
  };

  static const List<String> _leadingNodeKeys = [
    K.id,
    K.kind,
    K.parent,
    K.order,
  ];

  static String assetId(Uint8List bytes) => assetIdOf(bytes);

  static Uint8List encode(
    Document document, {
    Map<String, AssetBlob> assets = const {},
    Uint8List? preview,
    required DateTime modifiedAt,
    DateTime? createdAt,
    String generator = 'board_io',
    FileManifest? basedOn,
  }) {
    final nodes = withoutReplaced(document.toNodeList());
    if (nodes.length > maxNodes) {
      throw BoardSizeLimitException(
        '${nodes.length} nodes; the format allows $maxNodes',
      );
    }
    final ids = assets.keys.toList()..sort();
    for (final id in ids) {
      final blob = assets[id]!;
      if (blob.id != id || !isAssetId(id) || assetIdOf(blob.bytes) != id) {
        throw ArgumentError.value(
          id,
          'assets',
          'asset key must be the SHA-256 of its bytes',
        );
      }
    }
    if (ids.length + 3 > maxEntries) {
      throw BoardSizeLimitException(
        '${ids.length} assets; the format allows ${maxEntries - 3}',
      );
    }

    final documentJson = encodeNodeList(nodes);
    final manifest = FileManifest(
      formatVersion: _max(formatVersion, basedOn?.formatVersion),
      minReaderVersion: _max(minReaderVersion, basedOn?.minReaderVersion),
      generator: generator,
      createdAt: normalizeManifestTime(
        createdAt ?? basedOn?.createdAt ?? modifiedAt,
      ),
      modifiedAt: normalizeManifestTime(modifiedAt),
      title: document.root.title,
      profile: document.root.profile,
      pageCount: document.pages.length,
      nodeCount: nodes.length,
      assets: [for (final id in ids) assets[id]!.info],
      extra: basedOn?.extra ?? const {},
    );
    final manifestOut = StringBuffer();
    writeCanonicalJson(
      manifestOut,
      manifestToJson(manifest),
      leadingKeys: ManifestKeys.order,
    );
    final manifestBytes = utf8.encode(manifestOut.toString());

    var total =
        manifestBytes.length + documentJson.length + (preview?.length ?? 0);
    for (final id in ids) {
      total += assets[id]!.bytes.length;
    }
    if (total > maxUncompressedSize || manifestBytes.length > maxManifestSize) {
      throw BoardSizeLimitException(
        'the file would hold $total bytes; the format allows '
        '$maxUncompressedSize',
      );
    }

    return writeZip([
      ZipWriteEntry(manifestEntry, manifestBytes, compress: false),
      ZipWriteEntry(documentEntry, documentJson),
      for (final id in ids)
        ZipWriteEntry(
          '$assetPrefix$id',
          assets[id]!.bytes,
          compress: !storedMimeTypes.contains(assets[id]!.mime),
        ),
      if (preview != null)
        ZipWriteEntry(previewEntry, preview, compress: false),
    ]);
  }

  static Uint8List encodeNodeList(List<Node> nodes) {
    final out = StringBuffer('{"nodes":[');
    for (var i = 0; i < nodes.length; i++) {
      out.write(i == 0 ? '\n' : ',\n');
      writeCanonicalJson(out, nodes[i].toJson(), leadingKeys: _leadingNodeKeys);
    }
    out.write(nodes.isEmpty ? ']}\n' : '\n]}\n');
    return utf8.encode(out.toString());
  }

  static FileManifest peekManifest(Uint8List bytes) =>
      _guard(() => _readManifest(_directory(bytes)));

  static BoardFile decode(
    Uint8List bytes, {
    FormatMigrations migrations = FormatMigrations.standard,
  }) => _guard(() => _decode(bytes, migrations));

  static LeanBoardFile withoutAssets(Uint8List bytes) => _guard(() {
    final dir = _directory(bytes);
    final manifest = _readManifest(dir);
    final document = dir.entries[documentEntry];
    if (document == null) throw _corrupt('$documentEntry is missing');
    final json = dir.read(document);
    final preview = dir.entries[previewEntry];
    return LeanBoardFile(
      writeZip([
        ZipWriteEntry(
          manifestEntry,
          dir.read(dir.entries[manifestEntry]!),
          compress: false,
        ),
        ZipWriteEntry(documentEntry, json),
        if (preview != null)
          ZipWriteEntry(previewEntry, dir.read(preview), compress: false),
      ]),
      manifest,
      assetIdOf(json),
    );
  });

  static Uint8List? readPreview(Uint8List bytes) => _guard(() {
    final dir = _directory(bytes);
    final entry = dir.entries[previewEntry];
    return entry == null ? null : dir.read(entry);
  });

  static List<AssetBlob> readAssets(Uint8List bytes, Set<String> ids) =>
      _guard(() {
        final dir = _directory(bytes);
        return [
          for (final info in _readManifest(dir).assets)
            if (ids.contains(info.id))
              if (dir.entries['$assetPrefix${info.id}'] case final entry?)
                ?_readAsset(dir, entry, info),
        ];
      });

  static BoardFile _decode(Uint8List bytes, FormatMigrations migrations) {
    final dir = _directory(bytes);
    var manifest = _readManifest(dir);
    if (manifest.minReaderVersion > formatVersion) {
      throw BoardFormatException(
        BoardFormatError.needsNewerApp,
        'the file needs reader version ${manifest.minReaderVersion}; this is '
        'version $formatVersion',
        requiredVersion: manifest.minReaderVersion,
      );
    }
    final from = manifest.formatVersion;
    if (from < formatVersion && !migrations.canMigrate(from, formatVersion)) {
      throw _corrupt('no migration from format version $from');
    }

    final docEntry = dir.entries[documentEntry];
    if (docEntry == null) throw _corrupt('$documentEntry is missing');
    final raw = _readJson(dir, docEntry);
    final list = raw is Map<String, Object?> ? raw['nodes'] : null;
    if (list is! List<Object?>) {
      throw _corrupt('$documentEntry has no "nodes" array');
    }
    if (list.length > maxNodes) {
      throw _corrupt('${list.length} nodes; the format allows $maxNodes');
    }
    var objects = <Json>[
      for (final n in list)
        if (n is Map<String, Object?>) n,
    ];
    var skipped = list.length - objects.length;
    if (from < formatVersion) {
      try {
        objects = migrations.run(objects, from: from, to: formatVersion);
      } catch (e) {
        throw _corrupt('migration from version $from failed: $e');
      }
      manifest = manifest.withFormatVersion(formatVersion);
    }
    final nodes = <Node>[];
    for (final o in objects) {
      final node = Node.tryFromJson(o);
      if (node == null) {
        skipped++;
      } else {
        nodes.add(node);
      }
    }
    final document = Document.fromNodes(nodes);

    final assets = <String, AssetBlob>{};
    final dropped = <String>[];
    for (final info in manifest.assets) {
      final entry = dir.entries['$assetPrefix${info.id}'];
      final blob = entry == null ? null : _readAsset(dir, entry, info);
      if (blob == null) {
        dropped.add(info.id);
      } else {
        assets[info.id] = blob;
      }
    }
    Uint8List? preview;
    final previewInfo = dir.entries[previewEntry];
    if (previewInfo != null) {
      try {
        preview = dir.read(previewInfo);
      } on BoardFormatException {
        preview = null;
      }
    }
    return BoardFile(
      document: document,
      manifest: manifest,
      assets: Map.unmodifiable(assets),
      preview: preview,
      skippedNodes: skipped,
      droppedAssets: List.unmodifiable(dropped),
    );
  }

  static AssetBlob? _readAsset(
    ZipDirectory dir,
    ZipEntryInfo entry,
    AssetInfo info,
  ) {
    try {
      final bytes = dir.read(entry);
      if (assetIdOf(bytes) != info.id) return null;
      return AssetBlob(
        id: info.id,
        mime: info.mime,
        bytes: bytes,
        name: info.name,
      );
    } on BoardFormatException {
      return null;
    }
  }

  static ZipDirectory _directory(Uint8List bytes) => ZipDirectory.parse(
    bytes,
    maxEntries: maxEntries,
    maxTotalSize: maxUncompressedSize,
  );

  static FileManifest _readManifest(ZipDirectory dir) {
    final entry = dir.entries[manifestEntry];
    if (entry == null) {
      throw const BoardFormatException(
        BoardFormatError.notABoardFile,
        'the archive has no $manifestEntry',
      );
    }
    if (entry.size > maxManifestSize) {
      throw _corrupt('$manifestEntry is ${entry.size} bytes');
    }
    final json = _readJson(dir, entry);
    if (json is! Map<String, Object?>) {
      throw _corrupt('$manifestEntry is not a JSON object');
    }
    if (json[ManifestKeys.format] != FileManifest.formatId) {
      throw const BoardFormatException(
        BoardFormatError.notABoardFile,
        'the manifest does not describe a board file',
      );
    }
    final manifest = manifestFromJson(json);
    if (manifest == null) throw _corrupt('the manifest has no formatVersion');
    return manifest;
  }

  static Object? _readJson(ZipDirectory dir, ZipEntryInfo entry) {
    final bytes = dir.read(entry);
    final Object? value;
    try {
      value = jsonDecode(utf8.decode(bytes));
    } on FormatException catch (e) {
      throw _corrupt('${entry.name} is not valid UTF-8 JSON: ${e.message}');
    }
    if (!jsonDepthAtMost(value, maxJsonDepth)) {
      throw _corrupt('${entry.name} is nested deeper than $maxJsonDepth');
    }
    return value;
  }

  static T _guard<T>(T Function() body) {
    try {
      return body();
    } on BoardFormatException {
      rethrow;
    } catch (e) {
      throw _corrupt('unreadable file ($e)');
    }
  }

  static int _max(int a, int? b) => b != null && b > a ? b : a;

  static BoardFormatException _corrupt(String message) =>
      BoardFormatException(BoardFormatError.corrupt, message);
}
