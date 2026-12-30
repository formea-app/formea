library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';
import 'package:board_sync/board_sync.dart';
import 'package:flutter/foundation.dart';

import '../cloud/cloud_account.dart';
import '../plan/plan_store.dart';
import '../session/clock.dart';
import '../session/document_session.dart';
import '../storage/document_source.dart' show SaveInfo;
import '../storage/library_store.dart';
import 'asset_transfer.dart';
import 'board_ops.dart';
import 'board_replica.dart';
import 'cloud_api.dart';
import 'cloud_transport.dart';
import 'sync_links.dart';

part 'cloud_sync_pass.dart';
part 'cloud_sharing.dart';

enum CloudSyncState { signedOut, needsPlus, syncing, synced, offline }

enum CloudNoticeKind { refused, removed, ownerNeedsPlus }

final class CloudNotice {
  const CloudNotice(this.kind, this.title);

  final CloudNoticeKind kind;

  final String title;
}

final class _OpenDoc {
  _OpenDoc(this.id, this.session);

  final String id;
  final DocumentSession session;
  BoardReplica? replica;
  final List<void Function()> unlisten = [];
  final List<StreamSubscription<Object?>> subs = [];
}

final class CloudSync extends ChangeNotifier {
  CloudSync({
    required this.account,
    required this.library,
    required this.links,
    required this.clock,
    this.plan,
  }) : api = CloudApi(account);

  final CloudAccount account;

  final LibraryStore library;

  final SyncLinks links;

  final AppClock clock;

  final PlanStore? plan;

  final CloudApi api;

  static const Duration passInterval = Duration(seconds: 30);

  final Map<String, _OpenDoc> _open = {};
  final Map<String, ({SyncQueueState? queue, DateTime at})> _opening = {};
  final Map<String, Completer<void>> _locks = {};
  final StreamController<CloudNotice> _notices =
      StreamController<CloudNotice>.broadcast();

  bool _started = false;
  bool _disposed = false;
  bool _foreground = true;
  String? _shown;
  bool _offline = false;
  bool? _serverPlus;
  String? _accountEmail;
  DateTime? _confirmedAt;
  Future<void>? _passing;
  bool _passAgain = false;
  ScheduledTask? _passTimer;
  String _librarySignature = '';
  CloudSyncState? _lastState;

  Stream<CloudNotice> get notices => _notices.stream;

  static const Duration confirmInterval = Duration(minutes: 30);

  bool? get serverPlus => _serverPlus;

  bool get planUnconfirmed => _serverPlus == false && (plan?.isPlus ?? false);

  Future<bool> confirmPlan() async {
    final store = plan;
    if (store == null || !account.isSignedIn || _disposed) return false;
    _confirmedAt = clock.now();
    await store.tellServer();
    await _readPlan();
    _changed();
    return _serverPlus ?? false;
  }

  Future<void> _askPlan() async {
    final allowance = await api.rpc('ai_allowance', const {});
    if (allowance.status == 200) {
      _serverPlus = allowance.map['plan'] == 'plus';
    }
  }

  Future<void> _readPlan() async {
    try {
      await _askPlan();
    } on CloudException {}
  }

  CloudSyncState get state {
    if (!account.isSignedIn) return CloudSyncState.signedOut;
    final replicas = [for (final o in _open.values) ?o.replica];
    if (_offline || replicas.any((r) => r.transport.failing)) {
      return CloudSyncState.offline;
    }
    if (planUnconfirmed) return CloudSyncState.syncing;
    if (_serverPlus == false) return CloudSyncState.needsPlus;
    if (_passing != null || replicas.any((r) => r.pending > 0)) {
      return CloudSyncState.syncing;
    }
    return CloudSyncState.synced;
  }

  CloudLink? linkOf(String id) => links.link(id);

  bool isLocalOnly(String id) => links.isLocalOnly(id);

  void start() {
    if (_started || _disposed) return;
    _started = true;
    _accountEmail = account.isSignedIn ? account.profile?.email : null;
    account.addListener(_onAccount);
    plan?.addListener(_onPlan);
    library.addListener(_onLibrary);
    _librarySignature = _signatureOf();
    _soon();
  }

  bool get foreground => _foreground;
  set foreground(bool value) {
    if (value == _foreground || _disposed) return;
    _foreground = value;
    _applyPace();
    if (value) {
      _soon();
    } else {
      _passTimer?.cancel();
      _passTimer = null;
    }
  }

  void show(String? id) {
    if (id == _shown) return;
    _shown = id;
    _applyPace();
  }

  Future<void> beforeOpen(String id) async {
    final lock = _locks[id];
    if (lock != null) await lock.future;
    _opening[id] = (queue: await links.readQueue(id), at: clock.now());
  }

  void cancelOpen(String id) => _opening.remove(id);

  bool _busy(String id) {
    if (_open.containsKey(id)) return true;
    final o = _opening[id];
    if (o == null) return false;
    if (clock.now().difference(o.at) < const Duration(minutes: 1)) return true;
    _opening.remove(id);
    return false;
  }

  void attach(DocumentSession session, String id) {
    if (_disposed || _open.containsKey(id)) return;
    final o = _OpenDoc(id, session);
    _open[id] = o;
    final opening = _opening.remove(id);
    final link = links.link(id);
    if (link != null) _bind(o, link, queue: opening?.queue);
    _applyPace();
    _soon();
  }

  Future<void> detach(DocumentSession session) async {
    final entry = _open.entries.where((e) => e.value.session == session);
    if (entry.isEmpty) return;
    final o = entry.first.value;
    _open.remove(o.id);
    await _unbind(o);
    _changed();
  }

  void _bind(
    _OpenDoc o,
    CloudLink link, {
    SyncQueueState? queue,
    List<List<Op>> upload = const [],
  }) {
    final s = o.session;
    final r = BoardReplica.start(
      localId: o.id,
      board: link.board,
      document: s.document,
      assets: s.assets,
      links: links,
      api: api,
      clock: clock,
      resume: queue,
      upload: upload,
    );
    o.replica = r;
    r
      ..canPersist = (() => !s.isDirty && !s.isSaving)
      ..onFilesArrived = s.noteOutsideChange
      ..onChanged = _changed;
    o.unlisten.add(
      s.document.changes.listen((c) {
        if (c.changes.isEmpty) return;
        final tx = c.transaction;
        if (tx.origin == TxOrigin.remote) {
          s.noteOutsideChange();
        } else if (!tx.interim) {
          r.transport.touch();
        }
      }),
    );
    void onSession() {
      if (!s.isDirty && !s.isSaving) unawaited(r.persist());
    }

    s.addListener(onSession);
    o.unlisten.add(() => s.removeListener(onSession));
    o.unlisten.add(
      r.engine.rejections.listen((x) {
        if (x.label == uploadLabel) return;
        _tell(CloudNoticeKind.refused, s.title);
      }),
    );
    o.subs.add(
      r.transport.problems.listen((p) {
        switch (p) {
          case BoardProblem.removed:
            unawaited(_letGo(o.id));
          case BoardProblem.ownerNeedsPlus:
            _tell(CloudNoticeKind.ownerNeedsPlus, s.title);
          case _:
        }
        _changed();
      }),
    );
    r.transport.pace = _paceOf(o.id);
  }

  Future<void> _unbind(_OpenDoc o) async {
    for (final u in o.unlisten) {
      u();
    }
    o.unlisten.clear();
    for (final sub in o.subs) {
      unawaited(sub.cancel());
    }
    o.subs.clear();
    final r = o.replica;
    o.replica = null;
    await r?.close();
  }

  PollPace _paceOf(String id) {
    if (!_foreground || _disposed) return PollPace.stopped;
    return id == _shown ? PollPace.active : PollPace.idle;
  }

  void _applyPace() {
    for (final o in _open.values) {
      o.replica?.transport.pace = _paceOf(o.id);
    }
  }

  void _tell(CloudNoticeKind kind, String title) {
    if (!_notices.isClosed) _notices.add(CloudNotice(kind, title));
  }

  void _changed() {
    if (_disposed) return;
    _lastState = state;
    notifyListeners();
  }

  void _onAccount() {
    final email = account.isSignedIn ? account.profile?.email : null;
    if (email != _accountEmail) {
      _accountEmail = email;
      _serverPlus = null;
      _confirmedAt = null;
    }
    if (account.isSignedIn) {
      _soon();
    }
    _changed();
  }

  void _onPlan() => _soon();

  void _onLibrary() {
    final sig = _signatureOf();
    if (sig == _librarySignature) return;
    _librarySignature = sig;
    _soon(const Duration(seconds: 2));
  }

  String _signatureOf() => [
    for (final e in library.documents) e.id,
    '|',
    for (final e in library.trash) e.id,
  ].join(',');

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _passTimer?.cancel();
    if (_started) {
      account.removeListener(_onAccount);
      plan?.removeListener(_onPlan);
      library.removeListener(_onLibrary);
    }
    for (final o in _open.values.toList()) {
      unawaited(_unbind(o));
    }
    _open.clear();
    unawaited(_notices.close());
    super.dispose();
  }

  @visibleForTesting
  CloudSyncState? get lastState => _lastState;
}
