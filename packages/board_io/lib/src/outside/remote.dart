library;

import 'dart:async';
import 'dart:typed_data';

import 'sniff/sniff_image.dart';
import 'sniff/sniffed_image.dart';

final class RemoteImage {
  const RemoteImage({required this.url, required this.placeholderId, this.alt});

  final Uri url;

  final String placeholderId;

  final String? alt;

  @override
  bool operator ==(Object other) =>
      other is RemoteImage &&
      other.url == url &&
      other.placeholderId == placeholderId &&
      other.alt == alt;

  @override
  int get hashCode => Object.hash(url, placeholderId, alt);

  @override
  String toString() => 'RemoteImage($url → $placeholderId)';
}

abstract final class RemoteFetchLimits {
  static const int maxRedirects = 5;

  static const Duration timeout = Duration(seconds: 15);

  static const int maxBytes = 25 * 1024 * 1024;

  static const int maxConcurrent = 4;
}

final class RemoteFetchCancel {
  final Completer<void> _done = Completer<void>();

  bool get isCancelled => _done.isCompleted;

  Future<void> get whenCancelled => _done.future;

  void cancel() {
    if (!_done.isCompleted) _done.complete();
  }
}

enum RemoteFetchFailure {
  notHttps,

  tooManyRedirects,

  timeout,

  tooLarge,

  httpError,

  notAnImage,

  blocked,

  network,

  cancelled,
}

sealed class RemoteFetchResult {
  const RemoteFetchResult();
}

final class RemoteFetched extends RemoteFetchResult {
  const RemoteFetched({required this.bytes, required this.contentType});

  final Uint8List bytes;

  final String contentType;
}

final class RemoteFetchFailed extends RemoteFetchResult {
  const RemoteFetchFailed(this.reason);

  final RemoteFetchFailure reason;
}

abstract interface class RemoteFetcher {
  Future<RemoteFetchResult> fetch(Uri url, {RemoteFetchCancel? cancel});
}

SniffedImage? acceptFetchedImage(RemoteFetched fetched) {
  final type = fetched.contentType.split(';').first.trim().toLowerCase();
  if (!type.startsWith('image/')) return null;
  if (fetched.bytes.length > RemoteFetchLimits.maxBytes) return null;
  final sniffed = sniffImage(fetched.bytes);
  return sniffed != null && sniffed.isStorable ? sniffed : null;
}
