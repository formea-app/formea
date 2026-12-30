import 'dart:typed_data';

import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/sync/cloud_api.dart';
import 'package:board_app/sync/cloud_transport.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart' show assetIdOf;
import 'package:board_sync/board_sync.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_cloud.dart';
import '../support/fake_sync_server.dart';

Future<void> settle() async {
  for (var i = 0; i < 30; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

UpdateOp move(String id, int x) => UpdateOp(NodeId(id), {'x': x});

void main() {
  late FakeCloud cloud;
  late FakeSyncServer server;
  late ManualClock clock;

  setUp(() {
    cloud = FakeCloud();
    server = FakeSyncServer(cloud);
    clock = ManualClock();
  });

  Future<CloudAccount> person(String email, {bool plus = false}) async {
    final a = cloud.account();
    expect(
      await a.signUp(
        name: email.split('@').first,
        email: email,
        password: 'long password',
      ),
      isNull,
    );
    if (plus) server.plus.add(cloud.ids[email]!);
    return a;
  }

  Future<String> newBoard(CloudAccount owner) async {
    final a = await CloudApi(owner).rpc('board_create', {'title': 'Plan'});
    expect(a.ok, isTrue);
    return a.map['id']! as String;
  }

  CloudSyncTransport link(CloudAccount a, String board, String client) =>
      CloudSyncTransport(
        api: CloudApi(a),
        board: board,
        clientId: client,
        clock: clock,
      );

  test('a push comes back in order, and a repeat commits nothing', () async {
    final owner = await person('ana@x.io', plus: true);
    final board = await newBoard(owner);
    final t = link(owner, board, 'dev1');
    await t.push('t1', [move('a', 1)]);
    await t.push('t2', [move('a', 2)]);
    await t.push('t1', [move('a', 1)]);
    final log = await t.since(0);
    expect([for (final b in log) b.txId], ['t1', 't2']);
    expect([for (final b in log) b.seq], [1, 2]);
    expect(log.first.clientId, 'dev1');
    expect(t.state, SyncConnection.online);
    expect(server.boards[board]!.log, hasLength(2));
    await t.close();
  });

  test('polling brings what others pushed, and reads in pages', () async {
    final owner = await person('ana@x.io', plus: true);
    final board = await newBoard(owner);
    final mine = link(owner, board, 'dev1');
    final theirs = link(owner, board, 'dev2');
    for (var i = 0; i < 620; i++) {
      await theirs.push('t$i', [move('a', i)]);
    }
    final got = <RemoteBatch>[];
    mine.remote.listen(got.add);
    await mine.pollNow();
    await settle();
    expect(got, hasLength(620));
    expect(got.last.seq, 620);
    expect(mine.latestSeq, 620);

    await mine.pollNow();
    await settle();
    expect(got, hasLength(620));
    await mine.close();
    await theirs.close();
  });

  test(
    'the pace: quick after a change, slow when quiet, none stopped',
    () async {
      final owner = await person('ana@x.io', plus: true);
      final board = await newBoard(owner);
      final t = link(owner, board, 'dev1');
      await t.pollNow();
      int reads() => cloud.to('/rest/rpc/sync_since').length;

      t.pace = PollPace.active;
      final quiet = reads();
      clock.advance(const Duration(seconds: 3));
      await settle();
      expect(reads(), quiet, reason: 'nothing changed recently: 10 s');
      clock.advance(const Duration(seconds: 8));
      await settle();
      expect(reads(), quiet + 1);

      t.touch();
      final busy = reads();
      clock.advance(const Duration(milliseconds: 2100));
      await settle();
      expect(reads(), busy + 1, reason: 'a change just now: 2 s');

      t.pace = PollPace.stopped;
      final stopped = reads();
      clock.advance(const Duration(minutes: 5));
      await settle();
      expect(reads(), stopped);
      await t.close();
    },
  );

  test('a viewer is refused for good; a lapsed plan only waits', () async {
    final owner = await person('ana@x.io', plus: true);
    final guest = await person('bo@x.io');
    final board = await newBoard(owner);
    server.boards[board]!.members[cloud.ids['bo@x.io']!] = 'viewer';

    final g = link(guest, board, 'dev2');
    await expectLater(
      g.push('g1', [move('a', 1)]),
      throwsA(isA<SyncRejected>()),
    );
    expect(g.problem, BoardProblem.readOnly);

    server.plus.clear();
    final o = link(owner, board, 'dev1');
    await expectLater(
      o.push('o1', [move('a', 1)]),
      throwsA(isA<SyncUnavailable>()),
    );
    expect(o.problem, BoardProblem.ownerNeedsPlus);
    server.plus.add(cloud.ids['ana@x.io']!);
    await o.push('o1', [move('a', 1)]);
    expect(o.problem, isNull);
    await g.close();
    await o.close();
  });

  test('someone removed from a project hears so', () async {
    final owner = await person('ana@x.io', plus: true);
    final guest = await person('bo@x.io');
    final board = await newBoard(owner);
    server.boards[board]!.members[cloud.ids['bo@x.io']!] = 'editor';
    final g = link(guest, board, 'dev2');
    await g.push('g1', [move('a', 1)]);
    server.boards[board]!.members.remove(cloud.ids['bo@x.io']!);
    await expectLater(g.since(0), throwsA(isA<SyncUnavailable>()));
    expect(g.problem, BoardProblem.removed);
    await g.close();
  });

  test('the connection goes and comes back', () async {
    final owner = await person('ana@x.io', plus: true);
    final board = await newBoard(owner);
    final t = link(owner, board, 'dev1');
    final states = <SyncConnection>[];
    t.connection.listen(states.add);
    await t.pollNow();
    cloud.offline = true;
    await expectLater(
      t.push('t1', [move('a', 1)]),
      throwsA(isA<SyncUnavailable>()),
    );
    expect(t.state, SyncConnection.offline);
    expect(t.failing, isTrue);
    cloud.offline = false;
    await t.pollNow();
    await settle();
    expect(states, [
      SyncConnection.online,
      SyncConnection.offline,
      SyncConnection.online,
    ]);
    await t.close();
  });

  test('an expired token is renewed once and the call goes through', () async {
    final owner = await person('ana@x.io', plus: true);
    final board = await newBoard(owner);
    final t = link(owner, board, 'dev1');
    cloud.tokens.clear();
    await t.push('t1', [move('a', 1)]);
    expect(server.boards[board]!.log, hasLength(1));
    await t.close();
  });

  test('a file goes up with exactly its bytes, and comes down', () async {
    final owner = await person('ana@x.io', plus: true);
    final board = await newBoard(owner);
    final bytes = Uint8List.fromList(List.generate(3000, (i) => i % 251));
    final id = assetIdOf(bytes);
    final files = <String>[];
    final t = link(owner, board, 'dev1')
      ..beforePush = (ops) async {
        files.add(id);
        await uploadForTest(CloudApi(owner), board, id, bytes);
      };
    await t.push('t1', [
      UpdateOp(const NodeId('i1'), {'asset': id}),
    ]);
    expect(files, [id]);
    expect(server.boards[board]!.files[id]!.bytes, bytes);
    await t.close();
  });
}

Future<void> uploadForTest(
  CloudApi api,
  String board,
  String id,
  Uint8List bytes,
) async {
  final a = await api.site('/api/assets', {
    'action': 'upload',
    'board': board,
    'asset': id,
    'bytes': bytes.length,
    'type': 'image/png',
  });
  expect(a.status, 200);
  final up = a.map['upload']! as Map<String, Object?>;
  final status = await api.put(Uri.parse(up['url']! as String), {
    for (final e in (up['headers']! as Map<String, Object?>).entries)
      e.key: e.value! as String,
  }, bytes);
  expect(status, 200);
}
