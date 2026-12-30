library;

import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'pack_compile.dart';

const int maxPackDownloadBytes = 256 * 1024 * 1024;

final class PackDownloadProgress {
  const PackDownloadProgress({
    required this.file,
    required this.files,
    required this.received,
    required this.total,
  });

  final int file;

  final int files;

  final int received;

  final int? total;

  double? get fraction {
    final t = total;
    if (t == null || t <= 0 || files <= 0) return null;
    final share = (received / t).clamp(0.0, 1.0);
    return ((file + share) / files).clamp(0.0, 1.0);
  }
}

final class PackDownloadCancel {
  final Completer<void> _trigger = Completer<void>();

  bool get isCancelled => _trigger.isCompleted;

  Future<void> get trigger => _trigger.future;

  void cancel() {
    if (!_trigger.isCompleted) _trigger.complete();
  }
}

enum PackDownloadProblem { network, unexpected }

sealed class PackDownloadResult {
  const PackDownloadResult();
}

final class PackDownloaded extends PackDownloadResult {
  const PackDownloaded(this.zips);

  final List<PackSourceZip> zips;
}

final class PackDownloadCancelled extends PackDownloadResult {
  const PackDownloadCancelled();
}

final class PackDownloadFailed extends PackDownloadResult {
  const PackDownloadFailed(this.problem, this.url);

  final PackDownloadProblem problem;

  final Uri url;
}

Future<PackDownloadResult> downloadPackZips(
  http.Client client,
  List<Uri> urls, {
  void Function(PackDownloadProgress progress)? onProgress,
  PackDownloadCancel? cancel,
  int maxBytes = maxPackDownloadBytes,
}) async {
  final zips = <PackSourceZip>[];
  var budget = maxBytes;
  for (var i = 0; i < urls.length; i++) {
    final url = urls[i];
    if (cancel?.isCancelled ?? false) return const PackDownloadCancelled();
    if (url.scheme != 'https') {
      return PackDownloadFailed(PackDownloadProblem.unexpected, url);
    }
    final got = await _fetch(
      client,
      url,
      budget: budget,
      cancel: cancel,
      onChunk: (received, total) => onProgress?.call(
        PackDownloadProgress(
          file: i,
          files: urls.length,
          received: received,
          total: total,
        ),
      ),
    );
    switch (got) {
      case final Uint8List bytes:
        budget -= bytes.length;
        zips.add(PackSourceZip(_fileName(url), bytes));
      case final PackDownloadResult other:
        return other;
    }
  }
  return PackDownloaded(zips);
}

Future<Object> _fetch(
  http.Client client,
  Uri url, {
  required int budget,
  required PackDownloadCancel? cancel,
  required void Function(int received, int? total) onChunk,
}) async {
  PackDownloadResult failed(PackDownloadProblem p) =>
      cancel?.isCancelled ?? false
      ? const PackDownloadCancelled()
      : PackDownloadFailed(p, url);
  final request = http.AbortableRequest(
    'GET',
    url,
    abortTrigger: cancel?.trigger,
  );
  final http.StreamedResponse response;
  try {
    response = await _orCancel(client.send(request), cancel);
  } on _Cancelled {
    return const PackDownloadCancelled();
  } on Object {
    return failed(PackDownloadProblem.network);
  }
  final total = response.contentLength;
  final body = StreamIterator(response.stream);
  unawaited(
    cancel?.trigger
        .then((_) => body.cancel())
        .then((_) {}, onError: (Object _) {}),
  );
  try {
    if (response.statusCode != 200) return failed(PackDownloadProblem.network);
    if (total != null && total > budget) {
      return failed(PackDownloadProblem.unexpected);
    }
    final bytes = BytesBuilder(copy: false);
    onChunk(0, total);
    while (await body.moveNext()) {
      if (cancel?.isCancelled ?? false) break;
      final chunk = body.current;
      bytes.add(chunk);
      final n = bytes.length;
      if (n > budget || (total != null && n > total)) {
        return failed(PackDownloadProblem.unexpected);
      }
      if (n >= 4 && n - chunk.length < 4 && !_startsLikeZip(bytes.toBytes())) {
        return failed(PackDownloadProblem.unexpected);
      }
      onChunk(n, total);
    }
    if (cancel?.isCancelled ?? false) return const PackDownloadCancelled();
    final out = bytes.takeBytes();
    if (!_startsLikeZip(out)) return failed(PackDownloadProblem.unexpected);
    if (total != null && out.length != total) {
      return failed(PackDownloadProblem.network);
    }
    return out;
  } on Object {
    return failed(PackDownloadProblem.network);
  } finally {
    unawaited(body.cancel().then((_) {}, onError: (Object _) {}));
  }
}

Future<T> _orCancel<T>(Future<T> future, PackDownloadCancel? cancel) {
  if (cancel == null) return future;
  if (cancel.isCancelled) {
    unawaited(future.then((_) {}, onError: (Object _) {}));
    return Future.error(const _Cancelled());
  }
  return Future.any([
    future,
    cancel.trigger.then<T>((_) => throw const _Cancelled()),
  ]);
}

final class _Cancelled implements Exception {
  const _Cancelled();
}

bool _startsLikeZip(Uint8List b) =>
    b.length >= 4 &&
    b[0] == 0x50 &&
    b[1] == 0x4B &&
    ((b[2] == 0x03 && b[3] == 0x04) || (b[2] == 0x05 && b[3] == 0x06));

String _fileName(Uri url) {
  final segments = url.pathSegments.where((s) => s.isNotEmpty);
  return segments.isEmpty ? 'download.zip' : segments.last;
}

http.Client offlineHttpClient() => _OfflineClient();

final class _OfflineClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      Future.error(http.ClientException('offline', request.url));
}
