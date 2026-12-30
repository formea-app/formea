part of 'cloud_sync.dart';

final class _Board {
  const _Board({
    required this.id,
    required this.title,
    required this.seq,
    required this.role,
  });

  final String id;
  final String title;
  final int seq;
  final CloudRole role;
}

extension CloudSyncPass on CloudSync {
  Future<void> syncNow() {
    final running = _passing;
    if (running != null) {
      _passAgain = true;
      return running;
    }
    if (!account.isSignedIn || _disposed) return Future.value();
    _passTimer?.cancel();
    _passTimer = null;
    final run = _pass()
        .catchError((Object _) {
          _offline = true;
        })
        .whenComplete(() {
          _passing = null;
          _changed();
          if (_passAgain && !_disposed) {
            _passAgain = false;
            unawaited(syncNow());
          } else {
            _soon(CloudSync.passInterval);
          }
        });
    _passing = run;
    _changed();
    return run;
  }

  void _soon([Duration delay = Duration.zero]) {
    if (_disposed || !_started || !_foreground || !account.isSignedIn) return;
    if (_passing != null) {
      if (delay == Duration.zero) _passAgain = true;
      return;
    }
    _passTimer?.cancel();
    _passTimer = clock.schedule(delay, () {
      _passTimer = null;
      unawaited(syncNow());
    });
  }

  Future<void> _pass() async {
    final me = await account.userId();
    if (me == null) {
      _offline = true;
      return;
    }
    final hadLinks = links.links.keys.toSet();
    await links.adoptAccount(me, ownDevice: account.isDeviceAccount);
    if (links.links.length != hadLinks.length) {
      for (final o in _open.values) {
        if (o.replica != null && links.link(o.id) == null) await _unbind(o);
      }
    }
    final Map<String, _Board> boards;
    try {
      await _askPlan();
      final asked = _confirmedAt;
      if (planUnconfirmed &&
          (asked == null ||
              clock.now().difference(asked) >= CloudSync.confirmInterval)) {
        _confirmedAt = clock.now();
        await plan!.tellServer();
        await _askPlan();
      }
      boards = await _listBoards(me);
    } on CloudException {
      _offline = true;
      return;
    }
    _offline = false;

    for (final MapEntry(key: id, value: link) in links.links.entries) {
      final entry = library.entry(id);
      if (entry == null && !_open.containsKey(id)) {
        await links.unlink(id);
        continue;
      }
      final remote = boards[link.board];
      if (remote == null) {
        await _letGo(id);
      } else if (remote.role != link.role) {
        await links.setLink(id, link.copyWith(role: remote.role));
      }
    }

    if (_serverPlus == true) {
      final candidates = [
        for (final e in library.documents)
          if (links.link(e.id) == null && !links.isLocalOnly(e.id)) e.id,
        for (final o in _open.values)
          if (library.entry(o.id) != null &&
              links.link(o.id) == null &&
              !links.isLocalOnly(o.id))
            o.id,
      ];
      for (final id in {...candidates}) {
        if (_disposed || !account.isSignedIn) return;
        await _upload(id);
      }
    }

    for (final b in boards.values) {
      if (_disposed || !account.isSignedIn) return;
      if (b.seq <= 0 || links.isIgnored(b.id)) continue;
      if (links.documentOf(b.id) != null) continue;
      await _download(b);
    }

    for (final MapEntry(key: id, value: link) in links.links.entries) {
      if (_disposed || !account.isSignedIn) return;
      if (_busy(id)) continue;
      final entry = library.entry(id);
      final remote = boards[link.board];
      if (entry == null || entry.isTrashed || remote == null) continue;
      final queue = await links.readQueue(id);
      final behind = remote.seq > (queue?.lastSeq ?? 0);
      if (behind || (queue?.pending.isNotEmpty ?? false)) {
        await _syncClosed(id, link, queue);
      }
    }

    for (final o in _open.values) {
      final r = o.replica;
      if (r != null && r.pending > 0) unawaited(r.engine.retry());
    }
  }

  Future<Map<String, _Board>> _listBoards(String me) async {
    final list = await api.select('/rest/boards?select=id,title,owner_id,seq');
    final roles = await api.select(
      '/rest/board_members?select=board_id,role'
      '&user_id=eq.${Uri.encodeQueryComponent(me)}',
    );
    if (list.status != 200 || roles.status != 200) {
      throw const CloudException(AccountProblem.unavailable);
    }
    final roleOf = <String, CloudRole>{};
    if (roles.json case final List<Object?> rows) {
      for (final r in rows) {
        if (r case {'board_id': final String b, 'role': final String role}) {
          roleOf[b] = CloudRole.parse(role);
        }
      }
    }
    final out = <String, _Board>{};
    if (list.json case final List<Object?> rows) {
      for (final r in rows) {
        if (r case {'id': final String id}) {
          final seq = r['seq'];
          final owner = r['owner_id'];
          final title = r['title'];
          out[id] = _Board(
            id: id,
            title: title is String ? title : '',
            seq: seq is int ? seq : int.tryParse('$seq') ?? 0,
            role:
                roleOf[id] ??
                (owner == me ? CloudRole.owner : CloudRole.viewer),
          );
        }
      }
    }
    return out;
  }

  Future<T> _locked<T>(String id, Future<T> Function() body) async {
    for (var running = _locks[id]; running != null; running = _locks[id]) {
      await running.future;
    }
    final done = Completer<void>();
    _locks[id] = done;
    try {
      return await body();
    } finally {
      _locks.remove(id);
      done.complete();
    }
  }

  static String _titleFor(String? title) {
    final t = (title ?? '').trim();
    if (t.isEmpty) return 'Untitled';
    return t.length > 200 ? t.substring(0, 200) : t;
  }

  Future<void> _upload(String id) async {
    final entry = library.entry(id);
    if (entry == null || entry.isTrashed) return;
    final open = _open[id];
    if (open != null) {
      if (open.replica != null) return;
      await open.session.save();
      final board = await _createBoard(entry.title);
      if (board == null || _disposed) return;
      final link = CloudLink(board: board, role: CloudRole.owner);
      await links.setLink(id, link);
      if (_open[id] != open || open.replica != null) return;
      _bind(open, link, upload: uploadBatches(open.session.document));
      await open.replica?.persist(force: true);
      return;
    }
    await _locked(id, () async {
      if (_busy(id)) return;
      if (links.link(id) != null) return;
      final bytes = await library.read(id);
      if (bytes == null) return;
      final BoardFile file;
      try {
        file = BoardCodec.decode(bytes);
      } on BoardFormatException {
        await links.setLocalOnly(id, true);
        return;
      }
      final board = await _createBoard(entry.title);
      if (board == null) return;
      final link = CloudLink(board: board, role: CloudRole.owner);
      await links.setLink(id, link);
      final r = BoardReplica.start(
        localId: id,
        board: board,
        document: file.document,
        assets: _storeOf(file.assets),
        links: links,
        api: api,
        clock: clock,
        upload: uploadBatches(file.document),
      );
      await r.persist(force: true);
      await _drainClosed(id, r, file);
    });
  }

  Future<String?> _createBoard(String? title) async {
    final CloudAnswer a;
    try {
      a = await api.rpc('board_create', {'title': _titleFor(title)});
    } on CloudException {
      _offline = true;
      return null;
    }
    if (a.ok && a.map['id'] is String) return a.map['id']! as String;
    if (a.reason == 'needs_plus') _serverPlus = false;
    return null;
  }

  Future<void> _download(_Board b) async {
    final reader = CloudSyncTransport(
      api: api,
      board: b.id,
      clientId: links.clientId,
      clock: clock,
    );
    final List<RemoteBatch> log;
    try {
      log = await reader.since(0);
    } on SyncUnavailable {
      return;
    } finally {
      await reader.close();
    }
    if (log.isEmpty || links.documentOf(b.id) != null) return;
    final doc = replayBoard(log);
    final files = AssetTransfer(api);
    final assets = <String, AssetBlob>{};
    for (final id in referencedAssetIds(doc)) {
      try {
        final got = await files.download(b.id, id);
        assets[id] = AssetBlob(id: id, mime: got.mime, bytes: got.bytes);
      } on FileTransferException {}
    }
    final now = clock.now();
    final bytes = BoardCodec.encode(
      doc,
      assets: assets,
      modifiedAt: now,
      createdAt: now,
      generator: LibraryStore.generatorName,
    );
    final id = library.newId();
    final info = SaveInfo.of(doc);
    await library.save(
      id,
      bytes,
      title: info.title,
      profile: info.profile,
      cover: info.cover,
      coverColor: info.coverColor,
    );
    await links.setLink(
      id,
      CloudLink(board: b.id, role: b.role, files: assets.keys.toSet()),
    );
    await links.writeQueue(
      id,
      SyncQueueState(lastSeq: log.last.seq, pending: const []),
    );
  }

  Future<void> _syncClosed(String id, CloudLink link, SyncQueueState? queue) =>
      _locked(id, () async {
        if (_busy(id)) return;
        final bytes = await library.read(id);
        if (bytes == null) return;
        final BoardFile file;
        try {
          file = BoardCodec.decode(bytes);
        } on BoardFormatException {
          return;
        }
        final r = BoardReplica.start(
          localId: id,
          board: link.board,
          document: file.document,
          assets: _storeOf(file.assets),
          links: links,
          api: api,
          clock: clock,
          resume: queue,
        );
        await _drainClosed(id, r, file);
      });

  Future<void> _drainClosed(String id, BoardReplica r, BoardFile file) async {
    final before = r.document.revision;
    var filesArrived = false;
    r
      ..canPersist = (() => false)
      ..onFilesArrived = (() => filesArrived = true);
    try {
      await r.drain();
      if (r.transport.problem == BoardProblem.removed) {
        await r.close();
        await _letGo(id);
        return;
      }
      if (r.document.revision != before || filesArrived) {
        final doc = r.document;
        final all = <String, AssetBlob>{
          for (final a in r.assets.ids)
            if (r.assets[a] case final StoredAsset s)
              a: AssetBlob(id: a, mime: s.mime, bytes: s.bytes, name: s.name),
        };
        final out = BoardCodec.encode(
          doc,
          assets: usedAssetBlobs(doc, all),
          preview: file.preview,
          modifiedAt: clock.now(),
          basedOn: file.manifest,
          generator: LibraryStore.generatorName,
        );
        final info = SaveInfo.of(doc);
        await library.save(
          id,
          out,
          title: info.title,
          profile: info.profile,
          cover: info.cover,
          coverColor: info.coverColor,
        );
      }
      r.canPersist = () => true;
    } finally {
      await r.close();
    }
  }

  static MemoryAssetStore _storeOf(Map<String, AssetBlob> assets) =>
      MemoryAssetStore([
        for (final a in assets.values)
          StoredAsset(id: a.id, bytes: a.bytes, mime: a.mime, name: a.name),
      ]);

  Future<void> _letGo(String id) async {
    if (links.link(id) == null) return;
    final o = _open[id];
    if (o != null) await _unbind(o);
    await links.unlink(id);
    final title = o?.session.title ?? library.entry(id)?.title ?? '';
    _tell(CloudNoticeKind.removed, title.trim());
    _changed();
  }
}
