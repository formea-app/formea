library;

import 'dart:typed_data';

import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart' show assetIdOf;

import '../cloud/cloud_account.dart';
import 'cloud_api.dart';

const Set<String> cloudFileTypes = {
  'image/png',
  'image/jpeg',
  'image/webp',
  'image/gif',
  'image/heic',
  'application/pdf',
  'audio/mp4',
  'audio/aac',
  'audio/mpeg',
  'audio/wav',
  'audio/x-m4a',
};

String? cloudFileType(String mime) {
  final m = mime.toLowerCase().split(';').first.trim();
  final named = switch (m) {
    'image/jpg' => 'image/jpeg',
    'audio/m4a' || 'audio/x-mp4' => 'audio/x-m4a',
    'audio/x-wav' || 'audio/wave' => 'audio/wav',
    _ => m,
  };
  return cloudFileTypes.contains(named) ? named : null;
}

enum FileProblem {
  network,

  ownerNeedsPlus,

  full,

  notAllowed,

  refused,

  missing,

  later,
}

final class FileTransferException implements Exception {
  const FileTransferException(this.problem);

  final FileProblem problem;

  @override
  String toString() => 'FileTransferException(${problem.name})';
}

final class AssetTransfer {
  const AssetTransfer(this.api);

  final CloudApi api;

  Future<void> upload(String board, StoredAsset asset) async {
    final type = cloudFileType(asset.mime);
    if (type == null || asset.bytes.isEmpty) {
      throw const FileTransferException(FileProblem.refused);
    }
    final answer = await _call({
      'action': 'upload',
      'board': board,
      'asset': asset.id,
      'bytes': asset.bytes.length,
      'type': type,
    });
    if (answer.status != 200) throw FileTransferException(_problem(answer));
    final m = answer.map;
    if (m['exists'] == true) return;
    final upload = m['upload'];
    if (upload is! Map<String, Object?>) {
      throw const FileTransferException(FileProblem.later);
    }
    final url = Uri.tryParse('${upload['url'] ?? ''}');
    final rawHeaders = upload['headers'];
    if (url == null || !url.hasScheme || rawHeaders is! Map) {
      throw const FileTransferException(FileProblem.later);
    }
    final headers = <String, String>{
      for (final e in rawHeaders.entries)
        if (e.key is String && e.value is String)
          e.key as String: e.value as String,
    };
    final status = await _guard(() => api.put(url, headers, asset.bytes));
    if (status < 200 || status >= 300) {
      throw const FileTransferException(FileProblem.later);
    }
  }

  Future<({Uint8List bytes, String mime})> download(
    String board,
    String id,
  ) async {
    final answer = await _call({
      'action': 'download',
      'board': board,
      'asset': id,
    });
    if (answer.status != 200) throw FileTransferException(_problem(answer));
    final url = Uri.tryParse('${answer.map['url'] ?? ''}');
    if (url == null || !url.hasScheme) {
      throw const FileTransferException(FileProblem.later);
    }
    final r = await _guard(() => api.get(url));
    if (r.statusCode != 200) {
      throw const FileTransferException(FileProblem.later);
    }
    final bytes = r.bodyBytes;
    if (assetIdOf(bytes) != id) {
      throw const FileTransferException(FileProblem.later);
    }
    final mime = (r.headers['content-type'] ?? '').split(';').first.trim();
    return (
      bytes: bytes,
      mime: mime.isEmpty ? 'application/octet-stream' : mime,
    );
  }

  Future<CloudAnswer> _call(Map<String, Object?> body) =>
      _guard(() => api.site('/api/assets', body));

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on CloudException {
      throw const FileTransferException(FileProblem.network);
    }
  }

  static FileProblem _problem(CloudAnswer a) => switch ((a.status, a.reason)) {
    (402, _) => FileProblem.ownerNeedsPlus,
    (404, _) => FileProblem.missing,
    (403, _) || (401, _) => FileProblem.notAllowed,
    (413, _) || (415, _) || (400, _) => FileProblem.refused,
    (507, _) => FileProblem.full,
    _ => FileProblem.later,
  };
}
