library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_sync/board_sync.dart';

import '../cloud/cloud_account.dart';
import '../session/clock.dart';
import 'board_ops.dart';
import 'cloud_api.dart';

enum BoardProblem { ownerNeedsPlus, readOnly, removed, full, paused, signedOut }

enum PollPace { stopped, idle, active }

typedef BeforePush = Future<void> Function(List<Op> ops);

final class CloudSyncTransport implements SyncTransport {
  CloudSyncTransport({
    required this.api,
    required this.board,
    required this.clientId,
    required this.clock,
    this.beforePush,
    int seen = 0,
  }) : _cursor = seen;

  final CloudApi api;

  final String board;

  final String clientId;

  final AppClock clock;

  BeforePush? beforePush;

  static const Duration activeInterval = Duration(seconds: 2);

  static const Duration idleInterval = Duration(seconds: 10);

  static const Duration recentWindow = Duration(minutes: 1);

  static const int pageSize = 500;

  final StreamController<RemoteBatch> _remote =
      StreamController<RemoteBatch>.broadcast();
  final StreamController<SyncConnection> _connection =
      StreamController<SyncConnection>.broadcast();
  final StreamController<BoardProblem?> _problems =
      StreamController<BoardProblem?>.broadcast();
  final Set<Future<void>> _inflight = {};

  SyncConnection _state = SyncConnection.offline;
  BoardProblem? _problem;
  PollPace _pace = PollPace.stopped;
  ScheduledTask? _timer;
  Future<void>? _polling;
  bool _pollAgain = false;
  DateTime? _lastActivity;
  int _cursor;
  int _latest = 0;
  bool _closed = false;

  @override
  SyncConnection get state => _state;

  @override
  Stream<SyncConnection> get connection => _connection.stream;

  @override
  Stream<RemoteBatch> get remote => _remote.stream;

  bool get failing => _failing;
  bool _failing = false;

  BoardProblem? get problem => _problem;

  Stream<BoardProblem?> get problems => _problems.stream;

  int get latestSeq => _latest;

  PollPace get pace => _pace;
  set pace(PollPace value) {
    if (_closed || value == _pace) return;
    _pace = value;
    _schedule();
  }

  Future<void> pollNow() {
    if (_closed) return Future.value();
    final running = _polling;
    if (running != null) {
      _pollAgain = true;
      return running;
    }
    final run = _poll().whenComplete(() {
      _polling = null;
      if (_pollAgain && !_closed) {
        _pollAgain = false;
        unawaited(pollNow());
      } else {
        _schedule();
      }
    });
    _polling = run;
    return run;
  }

  Future<void> whenIdle() async {
    for (var i = 0; i < 100; i++) {
      final waiting = [..._inflight, ?_polling];
      if (waiting.isEmpty) return;
      await Future.wait(waiting.map((f) => f.catchError((Object _) {})));
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<void> _poll() async {
    try {
      final got = await _read(_cursor);
      for (final b in got) {
        if (b.clientId != clientId) _lastActivity = clock.now();
        if (!_remote.isClosed) _remote.add(b);
      }
    } on SyncUnavailable {}
  }

  @override
  Future<SyncSnapshot> snapshot() async {
    final log = await since(0);
    return SyncSnapshot(
      nodes: replayBoard(log).allNodes,
      seq: log.isEmpty ? 0 : log.last.seq,
    );
  }

  @override
  Future<List<RemoteBatch>> since(int seq) => _read(seq);

  Future<List<RemoteBatch>> _read(int after) async {
    final out = <RemoteBatch>[];
    var from = after;
    while (!_closed) {
      final answer = await _call('sync_since', {
        'board': board,
        'after': from,
        'max': pageSize,
      });
      if (!answer.ok) {
        if (answer.reason == 'not_member') _setProblem(BoardProblem.removed);
        throw SyncUnavailable(answer.reason);
      }
      final m = answer.map;
      final latest = m['seq'];
      if (latest is int && latest > _latest) _latest = latest;
      final raw = m['batches'];
      final page = <RemoteBatch>[];
      if (raw is List) {
        for (final b in raw) {
          if (b is! Map<String, Object?>) continue;
          try {
            page.add(RemoteBatch.fromJson(b));
          } on FormatException {}
        }
      }
      if (page.isEmpty) break;
      out.addAll(page);
      from = page.last.seq;
      if (from > _cursor) _cursor = from;
      if (from >= _latest) break;
    }
    _setOnline();
    return out;
  }

  @override
  Future<void> push(String txId, List<Op> ops) {
    if (_closed) return Future.error(const SyncUnavailable('closed'));
    final run = _push(txId, ops);
    _inflight.add(run);
    unawaited(
      run.then(
        (_) => _inflight.remove(run),
        onError: (Object _) => _inflight.remove(run),
      ),
    );
    return run;
  }

  Future<void> _push(String txId, List<Op> ops) async {
    await beforePush?.call(ops);
    final answer = await _call('sync_push', {
      'board': board,
      'client_id': clientId,
      'tx_id': txId,
      'ops': [for (final op in ops) op.toJson()],
    });
    if (answer.ok) {
      _setOnline();
      if (_problem != BoardProblem.readOnly) _setProblem(null);
      _lastActivity = clock.now();
      unawaited(pollNow());
      return;
    }
    final reason = answer.reason;
    switch (reason) {
      case 'read_only':
        _setProblem(BoardProblem.readOnly);
        throw SyncRejected(reason);
      case 'bad_batch' || 'too_large':
        throw SyncRejected(reason);
      case 'not_member':
        _setProblem(BoardProblem.removed);
      case 'owner_needs_plus':
        _setProblem(BoardProblem.ownerNeedsPlus);
      case 'board_full' || 'storage_full':
        _setProblem(BoardProblem.full);
      case 'paused':
        _setProblem(BoardProblem.paused);
    }
    throw SyncUnavailable(reason.isEmpty ? answer.status : reason);
  }

  Future<CloudAnswer> _call(String fn, Map<String, Object?> args) async {
    final CloudAnswer answer;
    try {
      answer = await api.rpc(fn, args);
    } on CloudException catch (e) {
      if (e.problem == AccountProblem.signedOut) {
        _setProblem(BoardProblem.signedOut);
      }
      _setOffline();
      throw SyncUnavailable(e.problem.name);
    }
    if (answer.status == 401 || answer.status == 403) {
      _setProblem(BoardProblem.signedOut);
      _setOffline();
      throw const SyncUnavailable('signed out');
    }
    if (answer.status != 200) {
      _setOffline();
      throw SyncUnavailable(answer.status);
    }
    return answer;
  }

  void _setOnline() {
    _failing = false;
    if (_problem == BoardProblem.signedOut) _setProblem(null);
    if (_state == SyncConnection.online || _closed) return;
    _state = SyncConnection.online;
    _connection.add(_state);
  }

  void _setOffline() {
    _failing = true;
    if (_state == SyncConnection.offline || _closed) return;
    _state = SyncConnection.offline;
    _connection.add(_state);
  }

  void report(BoardProblem? p) => _setProblem(p);

  void _setProblem(BoardProblem? p) {
    if (_problem == p || _closed) return;
    _problem = p;
    _problems.add(p);
  }

  void _schedule() {
    _timer?.cancel();
    _timer = null;
    if (_closed || _pace == PollPace.stopped || _polling != null) return;
    if (_problem == BoardProblem.removed) return;
    final last = _lastActivity;
    final recent = last != null && clock.now().difference(last) < recentWindow;
    final every =
        _pace == PollPace.active && recent && _state == SyncConnection.online
        ? activeInterval
        : idleInterval;
    _timer = clock.schedule(every, () {
      _timer = null;
      unawaited(pollNow());
    });
  }

  void touch() {
    _lastActivity = clock.now();
    if (_pace == PollPace.active) _schedule();
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _timer?.cancel();
    _timer = null;
    unawaited(_remote.close());
    unawaited(_connection.close());
    unawaited(_problems.close());
  }
}
