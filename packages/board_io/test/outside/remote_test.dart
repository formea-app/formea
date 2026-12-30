import 'package:board_io/src/outside/remote.dart';
import 'package:board_io/src/outside/sniff/sniffed_image.dart';
import 'package:test/test.dart';

import 'support.dart';

final class _FakeFetcher implements RemoteFetcher {
  _FakeFetcher(this.answers);

  final Map<Uri, RemoteFetchResult> answers;
  final List<Uri> requested = [];

  @override
  Future<RemoteFetchResult> fetch(Uri url, {RemoteFetchCancel? cancel}) async {
    requested.add(url);
    if (cancel?.isCancelled ?? false) {
      return const RemoteFetchFailed(RemoteFetchFailure.cancelled);
    }
    return answers[url] ??
        const RemoteFetchFailed(RemoteFetchFailure.httpError);
  }
}

void main() {
  test('a fetched body is accepted only when the content type and the '
      'bytes agree it is a storable image', () {
    expect(
      acceptFetchedImage(
        RemoteFetched(bytes: png(4, 3), contentType: 'image/png; q=1'),
      )?.type,
      ImageType.png,
    );
    expect(
      acceptFetchedImage(
        RemoteFetched(bytes: png(4, 3), contentType: 'text/html'),
      ),
      isNull,
    );
    expect(
      acceptFetchedImage(
        RemoteFetched(bytes: utf8Bytes('<html>'), contentType: 'image/png'),
      ),
      isNull,
    );
    expect(
      acceptFetchedImage(RemoteFetched(bytes: bmp(), contentType: 'image/bmp')),
      isNull,
    );
  });

  test('cancelling is idempotent and observable', () async {
    final cancel = RemoteFetchCancel();
    expect(cancel.isCancelled, isFalse);
    cancel
      ..cancel()
      ..cancel();
    expect(cancel.isCancelled, isTrue);
    await cancel.whenCancelled;
    final fetcher = _FakeFetcher({});
    final result = await fetcher.fetch(
      Uri.parse('https://example.org/a.png'),
      cancel: cancel,
    );
    expect(
      result,
      isA<RemoteFetchFailed>().having(
        (f) => f.reason,
        'reason',
        RemoteFetchFailure.cancelled,
      ),
    );
  });

  test('the limits are fixed', () {
    expect(RemoteFetchLimits.maxRedirects, 5);
    expect(RemoteFetchLimits.timeout, const Duration(seconds: 15));
    expect(RemoteFetchLimits.maxBytes, 25 * 1024 * 1024);
    expect(RemoteFetchLimits.maxConcurrent, 4);
  });

  test('remote images compare by value', () {
    final a = RemoteImage(
      url: Uri.parse('https://example.org/a.png'),
      placeholderId: 'outside1',
      alt: 'A',
    );
    expect(
      a,
      RemoteImage(
        url: Uri.parse('https://example.org/a.png'),
        placeholderId: 'outside1',
        alt: 'A',
      ),
    );
  });
}
