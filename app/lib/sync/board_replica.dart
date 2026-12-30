library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart' show referencedAssetIds;
import 'package:board_sync/board_sync.dart';

import '../session/clock.dart';
import 'asset_transfer.dart';
import 'board_ops.dart';
import 'cloud_api.dart';
import 'cloud_transport.dart';
import 'replaced_records.dart';
import 'sync_links.dart';

const String uploadLabel = 'cloud.upload';

final class BoardReplica {
  BoardReplica._({
    required this.localId,
    required this.document,
    required this.assets,
    required this.links,
    required this.transport,
    required this.engine,
    required AssetTransfer files,
    required AppClock clock,
  }) : _files = files,
       _clock = clock;

  factory BoardReplica.start({
    required String localId,
    required String board,
    required Document document,
    required AssetStore assets,
    required SyncLinks links,
    required CloudApi api,
    required AppClock clock,
    SyncQueueState? resume,
    List<List<Op>> upload = const [],
  }) {
    final ids = RandomIdGenerator();
    final queue = upload.isEmpty
        ? resume
        : SyncQueueState(
            lastSeq: resume?.lastSeq ?? 0,
            pending: [
              ...?resume?.pending,
              for (final ops in upload)
                PendingTx(
                  txId: ids.next().value,
                  ops: ops,
                  inverse: const [],
                  label: uploadLabel,
                ),
            ],
          );
    final transport = CloudSyncTransport(
      api: api,
      board: board,
      clientId: links.clientId,
      clock: clock,
      seen: queue?.lastSeq ?? 0,
    );
    final engine = SyncEngine(
      document: document,
      transport: transport,
      clientId: links.clientId,
      resume: queue,
      filter: ReplacedRecords(document),
    );
    final replica = BoardReplica._(
      localId: localId,
      document: document,
      assets: assets,
      links: links,
      transport: transport,
      engine: engine,
      files: AssetTransfer(api),
      clock: clock,
    );
    transport.beforePush = replica._uploadFiles;
    replica._unlisten = engine.changes.listen(replica._onStatus);
    engine.start();
    unawaited(transport.pollNow());
    return replica;
  }

  final String localId;

  final Document document;

  final AssetStore assets;

  final SyncLinks links;

  final CloudSyncTransport transport;

  final SyncEngine engine;

  final AssetTransfer _files;
  final AppClock _clock;

  bool Function()? canPersist;

  void Function()? onFilesArrived;

  void Function()? onChanged;

  void Function()? _unlisten;
  String? _persisted;
  Future<void> _persisting = Future.value();
  bool _fetching = false;
  final Map<String, DateTime> _missingSince = {};
  int _seenSeq = -1;
  bool _closed = false;

  String get board => transport.board;

  bool get isSynced =>
      engine.status.isSynced && transport.problem == null && !_fetching;

  int get pending => engine.status.pending;

  void _onStatus(SyncStatus status) {
    if (_closed) return;
    if (status.lastSeq != _seenSeq) {
      _seenSeq = status.lastSeq;
      unawaited(fetchMissingFiles());
    }
    unawaited(persist());
    onChanged?.call();
  }

  Future<void> persist({bool force = false}) {
    if (_closed || !(force || (canPersist?.call() ?? true))) {
      return _persisting;
    }
    final state = engine.queueState;
    final key = '${state.lastSeq}:${[for (final p in state.pending) p.txId]}';
    if (key == _persisted) return _persisting;
    _persisted = key;
    return _persisting = _persisting.then(
      (_) => links.writeQueue(localId, state),
    );
  }

  Future<void> _uploadFiles(List<Op> ops) async {
    final link = links.link(localId);
    final known = link?.files ?? const <String>{};
    final done = <String>[];
    try {
      for (final id in assetIdsIn(ops)) {
        if (known.contains(id)) continue;
        final a = assets[id];
        if (a == null) continue;
        try {
          await _files.upload(board, a);
          done.add(id);
        } on FileTransferException catch (e) {
          if (e.problem == FileProblem.refused ||
              e.problem == FileProblem.notAllowed) {
            continue;
          }
          if (e.problem == FileProblem.ownerNeedsPlus) {
            transport.report(BoardProblem.ownerNeedsPlus);
          } else if (e.problem == FileProblem.full) {
            transport.report(BoardProblem.full);
          }
          throw SyncUnavailable(e.problem.name);
        }
      }
    } finally {
      if (done.isNotEmpty) await links.addFiles(localId, done);
    }
  }

  Future<void> fetchMissingFiles() async {
    if (_fetching || _closed) return;
    final missing = [
      for (final id in referencedAssetIds(document))
        if (!assets.contains(id)) id,
    ];
    if (missing.isEmpty) return;
    _fetching = true;
    var arrived = false;
    try {
      for (final id in missing) {
        if (_closed) return;
        final since = _missingSince[id];
        if (since != null &&
            _clock.now().difference(since) < const Duration(seconds: 30)) {
          continue;
        }
        try {
          final got = await _files.download(board, id);
          if (_closed) return;
          assets.put(StoredAsset(id: id, bytes: got.bytes, mime: got.mime));
          _missingSince.remove(id);
          arrived = true;
        } on FileTransferException catch (e) {
          if (e.problem == FileProblem.network) break;
          _missingSince[id] = _clock.now();
        }
      }
    } finally {
      _fetching = false;
      if (arrived && !_closed) {
        await links.addFiles(localId, [
          for (final id in missing)
            if (assets.contains(id)) id,
        ]);
        onFilesArrived?.call();
      }
      if (!_closed) onChanged?.call();
    }
  }

  Future<bool> drain({int rounds = 40}) async {
    for (var i = 0; i < rounds && !_closed; i++) {
      await transport.pollNow();
      await transport.whenIdle();
      final status = engine.status;
      if (status.connection != SyncConnection.online) return false;
      if (transport.problem != null && status.pending > 0) return false;
      if (status.pending == 0 && status.lastSeq >= transport.latestSeq) {
        await fetchMissingFiles();
        return true;
      }
      await engine.retry();
      await transport.whenIdle();
    }
    return false;
  }

  Future<void> close() async {
    if (_closed) return;
    await persist();
    await _persisting;
    _closed = true;
    _unlisten?.call();
    unawaited(engine.dispose());
    await transport.close();
  }
}
