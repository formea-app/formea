import 'dart:convert';
import 'dart:math';

import 'package:board_app/sync/board_ops.dart' show jsonbBytes;
import 'package:board_io/board_io.dart' show assetIdOf;
import 'package:http/http.dart' as http;

import 'fake_cloud.dart';

final class FakeBoard {
  FakeBoard(this.id, this.owner, this.title);

  final String id;
  final String owner;
  String title;

  final Map<String, String> members = {};

  final List<Map<String, Object?>> log = [];

  final Map<String, ({List<int> bytes, String type})?> files = {};

  int get seq => log.length;
}

final class FakeSyncServer {
  FakeSyncServer(this.cloud) {
    cloud.more = _handle;
  }

  final FakeCloud cloud;

  final Set<String> plus = {};

  final Map<String, FakeBoard> boards = {};

  final Map<String, ({String board, String role, int left, bool expired})>
  invites = {};

  int pushes = 0;

  int fileCalls = 0;

  bool paused = false;

  int _ids = 0;
  final Random _random = Random(7);

  String _uuid() {
    final n = (++_ids).toRadixString(16).padLeft(12, '0');
    return '00000000-0000-4000-8000-$n';
  }

  String _nameOf(String user) {
    for (final e in cloud.ids.entries) {
      if (e.value == user) return cloud.accounts[e.key]?.name ?? '';
    }
    return '';
  }

  Future<http.Response?> _handle(http.Request r, String? user) async {
    final path = r.url.path;
    if (r.url.host == 'bucket.test') return _bucket(r);
    if (user == null) return _json(401, {'error': 'auth'});
    if (path.startsWith('/rest/rpc/')) {
      final args = r.body.isEmpty
          ? const <String, Object?>{}
          : jsonDecode(r.body) as Map<String, Object?>;
      return _json(200, _rpc(path.substring('/rest/rpc/'.length), args, user));
    }
    if (path == '/rest/boards') {
      return _json(200, [
        for (final b in boards.values)
          if (b.members.containsKey(user))
            {'id': b.id, 'title': b.title, 'owner_id': b.owner, 'seq': b.seq},
      ]);
    }
    if (path == '/rest/board_members') {
      final who = r.url.queryParameters['user_id']?.replaceFirst('eq.', '');
      return _json(200, [
        for (final b in boards.values)
          for (final m in b.members.entries)
            if (m.key == who && b.members.containsKey(user))
              {'board_id': b.id, 'role': m.value},
      ]);
    }
    if (path == '/api/assets') return _assets(jsonDecode(r.body), user);
    if (path == '/api/boards/delete') {
      final board = boards[(jsonDecode(r.body) as Map)['board']];
      if (board == null || board.owner != user) {
        return _json(403, {'error': 'not_owner'});
      }
      boards.remove(board.id);
      invites.removeWhere((_, i) => i.board == board.id);
      return _json(200, {'ok': true});
    }
    return null;
  }

  Map<String, Object?> _no(String reason) => {'ok': false, 'reason': reason};

  Object? _rpc(String fn, Map<String, Object?> a, String user) {
    final board = boards[a['board']];
    final role = board?.members[user];
    switch (fn) {
      case 'me':
        return user;
      case 'ai_allowance':
        return {
          'plan': plus.contains(user) ? 'plus' : 'free',
          'used': 0,
          'allowance': 100,
          'enabled': true,
        };
      case 'board_create':
        if (paused) return _no('paused');
        if (!plus.contains(user)) return _no('needs_plus');
        final title = '${a['title'] ?? ''}'.trim();
        if (title.isEmpty || title.length > 200) return _no('bad_title');
        final b = FakeBoard(_uuid(), user, title)..members[user] = 'owner';
        boards[b.id] = b;
        return {'ok': true, 'id': b.id};
      case 'sync_push':
        if (paused) return _no('paused');
        if (board == null || role == null) return _no('not_member');
        if (role == 'viewer') return _no('read_only');
        final ops = a['ops'];
        if (ops is! List) return _no('bad_batch');
        if (jsonbBytes(ops) > 65536) return _no('too_large');
        if (!plus.contains(board.owner)) return _no('owner_needs_plus');
        pushes++;
        for (final b in board.log) {
          if (b['tx'] == a['tx_id']) {
            return {'ok': true, 'seq': b['seq'], 'duplicate': true};
          }
        }
        board.log.add({
          'seq': board.seq + 1,
          'client': a['client_id'],
          'tx': a['tx_id'],
          'ops': jsonDecode(jsonEncode(ops)),
        });
        return {'ok': true, 'seq': board.seq, 'duplicate': false};
      case 'sync_since':
        if (board == null || role == null) return _no('not_member');
        final after = (a['after'] as num?)?.toInt() ?? 0;
        final max = min((a['max'] as num?)?.toInt() ?? 500, 500);
        return {
          'ok': true,
          'seq': board.seq,
          'batches': [
            for (final b in board.log)
              if ((b['seq']! as int) > after) b,
          ].take(max).toList(),
        };
      case 'board_invite_create':
        if (board == null || board.owner != user) return _no('not_owner');
        if (!plus.contains(user)) return _no('owner_needs_plus');
        final token = [
          for (var i = 0; i < 32; i++)
            _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
        ].join();
        invites[token] = (
          board: board.id,
          role: '${a['role']}',
          left: (a['max_uses'] as num?)?.toInt() ?? 10,
          expired: false,
        );
        return {'ok': true, 'id': token, 'token': token, 'expires_at': ''};
      case 'board_invite_accept':
        final inv = invites['${a['token']}'];
        if (inv == null || inv.left <= 0) return _no('bad_link');
        if (inv.expired) return _no('expired');
        final b = boards[inv.board]!;
        if (b.owner == user) {
          return {'ok': true, 'board': b.id, 'role': 'owner'};
        }
        if (!plus.contains(b.owner)) return _no('owner_needs_plus');
        b.members.putIfAbsent(user, () => inv.role);
        invites['${a['token']}'] = (
          board: inv.board,
          role: inv.role,
          left: inv.left - 1,
          expired: false,
        );
        return {'ok': true, 'board': b.id, 'role': b.members[user]};
      case 'board_invites_revoke':
        if (board == null || board.owner != user) return _no('not_owner');
        final n = invites.length;
        invites.removeWhere((_, i) => i.board == board.id);
        return {'ok': true, 'revoked': n - invites.length};
      case 'board_people':
        if (board == null || role == null) return _no('not_member');
        return {
          'ok': true,
          'people': [
            for (final m in board.members.entries)
              {'id': m.key, 'name': _nameOf(m.key), 'role': m.value},
          ],
        };
      case 'board_share':
        if (board == null || board.owner != user) return _no('not_owner');
        final member = '${a['member']}';
        if (a['role'] == null) {
          board.members.remove(member);
        } else {
          board.members[member] = '${a['role']}';
        }
        return {'ok': true};
      case 'board_leave':
        if (board != null && role != 'owner') board.members.remove(user);
        return {'ok': true};
    }
    return _no('unknown');
  }

  static const Set<String> _types = {
    'image/png',
    'image/jpeg',
    'image/webp',
    'image/gif',
    'image/heic',
    'application/pdf',
    'audio/mp4',
    'audio/aac',
    'audio/mpeg',
    'audio/wav',
    'audio/x-m4a',
  };

  http.Response _assets(Object? body, String user) {
    fileCalls++;
    final b = body is Map ? body : const <String, Object?>{};
    final board = boards[b['board']];
    final role = board?.members[user];
    final asset = '${b['asset']}';
    if (board == null || role == null) {
      return _json(403, {'error': 'not_member'});
    }
    if (b['action'] == 'upload') {
      if (role == 'viewer') return _json(403, {'error': 'read_only'});
      if (!_types.contains(b['type'])) return _json(415, {'error': 'bad_type'});
      if (!plus.contains(board.owner)) {
        return _json(402, {'error': 'owner_needs_plus'});
      }
      final exists = board.files[asset] != null;
      board.files.putIfAbsent(asset, () => null);
      final sha = _base64OfHex(asset);
      return _json(200, {
        'upload': {
          'url': 'https://bucket.test/boards/${board.id}/$asset?sig=1',
          'headers': {
            'content-length': '${b['bytes']}',
            'content-type': '${b['type']}',
            'x-amz-checksum-sha256': sha,
          },
        },
        'exists': exists,
      });
    }
    final file = board.files[asset];
    if (file == null) return _json(404, {'error': 'no_asset'});
    return _json(200, {
      'url': 'https://bucket.test/boards/${board.id}/$asset?get=1',
    });
  }

  http.Response _bucket(http.Request r) {
    final parts = r.url.pathSegments;
    final board = boards[parts[1]];
    final asset = parts[2];
    if (board == null) return http.Response('', 404);
    if (r.method == 'PUT') {
      final hex = assetIdOf(r.bodyBytes);
      if (r.headers['x-amz-checksum-sha256'] != _base64OfHex(hex) ||
          hex != asset ||
          !board.files.containsKey(asset)) {
        return http.Response('BadDigest', 400);
      }
      board.files[asset] = (
        bytes: r.bodyBytes,
        type: r.headers['content-type'] ?? '',
      );
      return http.Response('', 200);
    }
    final file = board.files[asset];
    if (file == null) return http.Response('', 404);
    return http.Response.bytes(
      file.bytes,
      200,
      headers: {'content-type': file.type},
    );
  }

  static String _base64OfHex(String hex) => base64.encode([
    for (var i = 0; i + 1 < hex.length; i += 2)
      int.parse(hex.substring(i, i + 2), radix: 16),
  ]);

  static http.Response _json(int status, Object? data) => http.Response(
    jsonEncode(data),
    status,
    headers: {'content-type': 'application/json'},
  );
}
