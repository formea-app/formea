library;

import 'package:board_core/board_core.dart';

import 'sync_types.dart';

abstract interface class SyncTransport {
  SyncConnection get state;

  Stream<SyncConnection> get connection;

  Stream<RemoteBatch> get remote;

  Future<SyncSnapshot> snapshot();

  Future<List<RemoteBatch>> since(int seq);

  Future<void> push(String txId, List<Op> ops);

  Future<void> close();
}
