library;

import 'package:board_io/board_io.dart';

final class OfflineRemoteFetcher implements RemoteFetcher {
  const OfflineRemoteFetcher();

  @override
  Future<RemoteFetchResult> fetch(Uri url, {RemoteFetchCancel? cancel}) async =>
      const RemoteFetchFailed(RemoteFetchFailure.blocked);
}
