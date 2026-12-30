library;

import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:crypto/crypto.dart';

final class AssetBlob {
  AssetBlob({
    required this.id,
    required this.mime,
    required this.bytes,
    this.name,
  });

  factory AssetBlob.fromBytes(
    Uint8List bytes, {
    required String mime,
    String? name,
  }) => AssetBlob(id: assetIdOf(bytes), mime: mime, bytes: bytes, name: name);

  final String id;

  final String mime;

  final String? name;

  final Uint8List bytes;

  AssetInfo get info =>
      AssetInfo(id: id, mime: mime, size: bytes.length, name: name);

  @override
  bool operator ==(Object other) =>
      other is AssetBlob &&
      other.id == id &&
      other.mime == mime &&
      other.name == name &&
      _sameBytes(other.bytes, bytes);

  @override
  int get hashCode => Object.hash(id, mime, name, bytes.length);

  @override
  String toString() => 'AssetBlob($id, $mime, ${bytes.length} bytes)';
}

String assetIdOf(List<int> bytes) => sha256.convert(bytes).toString();

bool isAssetId(String id) => _assetIdPattern.hasMatch(id);

final RegExp _assetIdPattern = RegExp(r'^[0-9a-f]{64}$');

bool _sameBytes(Uint8List a, Uint8List b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

final class AssetInfo {
  const AssetInfo({
    required this.id,
    required this.mime,
    required this.size,
    this.name,
  });

  final String id;

  final String mime;

  final int size;

  final String? name;

  @override
  bool operator ==(Object other) =>
      other is AssetInfo &&
      other.id == id &&
      other.mime == mime &&
      other.size == size &&
      other.name == name;

  @override
  int get hashCode => Object.hash(id, mime, size, name);

  @override
  String toString() => 'AssetInfo($id, $mime, $size)';
}

final class FileManifest {
  const FileManifest({
    required this.formatVersion,
    required this.minReaderVersion,
    this.generator = '',
    this.createdAt,
    this.modifiedAt,
    this.title,
    this.profile = BoardProfile.board,
    this.pageCount = 0,
    this.nodeCount = 0,
    this.assets = const [],
    this.extra = const {},
  });

  static const String formatId = 'board';

  final int formatVersion;

  final int minReaderVersion;

  final String generator;

  final DateTime? createdAt;

  final DateTime? modifiedAt;

  final String? title;

  final BoardProfile profile;

  final int pageCount;

  final int nodeCount;

  final List<AssetInfo> assets;

  final Map<String, Object?> extra;

  FileManifest withFormatVersion(int formatVersion) => FileManifest(
    formatVersion: formatVersion,
    minReaderVersion: minReaderVersion,
    generator: generator,
    createdAt: createdAt,
    modifiedAt: modifiedAt,
    title: title,
    profile: profile,
    pageCount: pageCount,
    nodeCount: nodeCount,
    assets: assets,
    extra: extra,
  );

  @override
  bool operator ==(Object other) =>
      other is FileManifest &&
      other.formatVersion == formatVersion &&
      other.minReaderVersion == minReaderVersion &&
      other.generator == generator &&
      other.createdAt == createdAt &&
      other.modifiedAt == modifiedAt &&
      other.title == title &&
      other.profile == profile &&
      other.pageCount == pageCount &&
      other.nodeCount == nodeCount &&
      _sameAssets(other.assets, assets) &&
      jsonEquals(other.extra, extra);

  @override
  int get hashCode => Object.hash(
    formatVersion,
    minReaderVersion,
    generator,
    createdAt,
    modifiedAt,
    title,
    profile,
    pageCount,
    nodeCount,
    Object.hashAll(assets),
    jsonHash(extra),
  );

  @override
  String toString() =>
      'FileManifest(v$formatVersion, min v$minReaderVersion, '
      '$pageCount pages, $nodeCount nodes, ${assets.length} assets)';
}

bool _sameAssets(List<AssetInfo> a, List<AssetInfo> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

final class BoardFile {
  const BoardFile({
    required this.document,
    required this.manifest,
    this.assets = const {},
    this.preview,
    this.skippedNodes = 0,
    this.droppedAssets = const [],
  });

  final Document document;

  final Map<String, AssetBlob> assets;

  final FileManifest manifest;

  final Uint8List? preview;

  final int skippedNodes;

  final List<String> droppedAssets;
}

final class LeanBoardFile {
  const LeanBoardFile(this.bytes, this.manifest, this.documentHash);

  final Uint8List bytes;

  final FileManifest manifest;

  final String documentHash;
}
