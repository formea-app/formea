part of 'cloud_sync.dart';

enum ShareProblem {
  signedOut,

  needsPlus,

  planPending,

  ownerNeedsPlus,

  notOwner,

  badLink,

  expired,

  full,

  slowDown,

  network,

  unavailable,
}

final class ProjectPerson {
  const ProjectPerson({
    required this.id,
    required this.name,
    required this.role,
    required this.isMe,
  });

  final String id;

  final String name;

  final CloudRole role;

  final bool isMe;
}

typedef Joined = ({String? document, ShareProblem? problem});

typedef Shared<T> = ({T? value, ShareProblem? problem});

extension CloudSharing on CloudSync {
  static String? tokenIn(String text) => RegExp(
    r'(?<![0-9a-fA-F])([0-9a-fA-F]{64})(?![0-9a-fA-F])',
  ).firstMatch(text)?.group(1)?.toLowerCase();

  Uri inviteLink(String token) =>
      account.config.site.replace(path: '/join', fragment: token);

  Future<Shared<CloudLink>> ensureInCloud(String id) async {
    final now = links.link(id);
    if (now != null) return (value: now, problem: null);
    if (!account.isSignedIn) {
      return (value: null, problem: ShareProblem.signedOut);
    }
    await links.setLocalOnly(id, false);
    await _lookFor(() => links.link(id) != null);
    if (links.link(id) == null && planUnconfirmed && await confirmPlan()) {
      await _lookFor(() => links.link(id) != null);
    }
    final link = links.link(id);
    if (link != null) return (value: link, problem: null);
    if (_offline) return (value: null, problem: ShareProblem.network);
    if (_serverPlus == false) {
      return (
        value: null,
        problem: planUnconfirmed
            ? ShareProblem.planPending
            : ShareProblem.needsPlus,
      );
    }
    return (value: null, problem: ShareProblem.unavailable);
  }

  Future<void> _lookFor(bool Function() done) async {
    await syncNow();
    final next = _passing;
    if (!done() && next != null) await next;
  }

  Future<Shared<Uri>> createInvite(String id, CloudRole role) async {
    final link = links.link(id);
    if (link == null) return (value: null, problem: ShareProblem.notOwner);
    Future<Shared<Map<String, Object?>>> ask() => _ask('board_invite_create', {
      'board': link.board,
      'role': role == CloudRole.editor ? 'editor' : 'viewer',
      'days': 7,
      'max_uses': 10,
    });
    var a = await ask();
    if (a.problem == ShareProblem.ownerNeedsPlus && (plan?.isPlus ?? false)) {
      if (await confirmPlan()) a = await ask();
    }
    if (a.problem == ShareProblem.ownerNeedsPlus) {
      return (
        value: null,
        problem: plan?.isPlus ?? false
            ? ShareProblem.planPending
            : ShareProblem.needsPlus,
      );
    }
    if (a.problem != null) return (value: null, problem: a.problem);
    final token = a.value!['token'];
    if (token is! String || tokenIn(token) == null) {
      return (value: null, problem: ShareProblem.unavailable);
    }
    return (value: inviteLink(token), problem: null);
  }

  Future<ShareProblem?> revokeInvites(String id) async {
    final link = links.link(id);
    if (link == null) return ShareProblem.notOwner;
    return (await _ask('board_invites_revoke', {'board': link.board})).problem;
  }

  Future<Shared<List<ProjectPerson>>> people(String id) async {
    final link = links.link(id);
    if (link == null) return (value: const <ProjectPerson>[], problem: null);
    final a = await _ask('board_people', {'board': link.board});
    if (a.problem != null) return (value: null, problem: a.problem);
    final me = account.profile?.id;
    final raw = a.value!['people'];
    return (
      value: [
        if (raw is List)
          for (final p in raw)
            if (p case {'id': final String pid, 'role': final String role})
              ProjectPerson(
                id: pid,
                name: p['name'] is String ? p['name']! as String : '',
                role: CloudRole.parse(role),
                isMe: pid == me,
              ),
      ],
      problem: null,
    );
  }

  Future<ShareProblem?> removePerson(String id, String person) async {
    final link = links.link(id);
    if (link == null) return ShareProblem.notOwner;
    return (await _ask('board_share', {
      'board': link.board,
      'member': person,
      'role': null,
    })).problem;
  }

  Future<Joined> join(String text) async {
    final token = tokenIn(text);
    if (token == null) return (document: null, problem: ShareProblem.badLink);
    if (!account.isSignedIn) {
      return (document: null, problem: ShareProblem.signedOut);
    }
    final a = await _ask('board_invite_accept', {'token': token});
    if (a.problem != null) return (document: null, problem: a.problem);
    final board = a.value!['board'];
    if (board is! String) return (document: null, problem: null);
    await links.unignore(board);
    await _lookFor(() => links.documentOf(board) != null);
    return (document: links.documentOf(board), problem: null);
  }

  Future<ShareProblem?> leave(String id) async {
    final link = links.link(id);
    if (link == null) return null;
    final a = await _ask('board_leave', {'board': link.board});
    if (a.problem != null) return a.problem;
    await _forgetQuietly(id);
    return null;
  }

  Future<ShareProblem?> deleteCloudCopy(String id) async {
    final link = links.link(id);
    if (link == null) return null;
    final CloudAnswer a;
    try {
      a = await api.site('/api/boards/delete', {'board': link.board});
    } on CloudException catch (e) {
      return e.problem == AccountProblem.signedOut
          ? ShareProblem.signedOut
          : ShareProblem.network;
    }
    if (a.status != 200) {
      return switch (a.status) {
        401 => ShareProblem.signedOut,
        403 => ShareProblem.notOwner,
        429 => ShareProblem.slowDown,
        _ => ShareProblem.unavailable,
      };
    }
    await _forgetQuietly(id);
    return null;
  }

  Future<void> _forgetQuietly(String id) async {
    final o = _open[id];
    if (o != null) await _unbind(o);
    await links.unlink(id);
    _changed();
  }

  Future<Shared<Map<String, Object?>>> _ask(
    String fn,
    Map<String, Object?> args,
  ) async {
    final CloudAnswer a;
    try {
      a = await api.rpc(fn, args);
    } on CloudException catch (e) {
      return (
        value: null,
        problem: e.problem == AccountProblem.signedOut
            ? ShareProblem.signedOut
            : ShareProblem.network,
      );
    }
    if (a.status == 401 || a.status == 403) {
      return (value: null, problem: ShareProblem.signedOut);
    }
    if (a.ok) return (value: a.map, problem: null);
    if (a.status != 200) {
      return (value: null, problem: ShareProblem.unavailable);
    }
    return (
      value: null,
      problem: switch (a.reason) {
        'not_owner' || 'not_member' => ShareProblem.notOwner,
        'owner_needs_plus' => ShareProblem.ownerNeedsPlus,
        'needs_plus' => ShareProblem.needsPlus,
        'bad_link' => ShareProblem.badLink,
        'expired' => ShareProblem.expired,
        'too_many_members' || 'too_many_invites' => ShareProblem.full,
        'slow_down' => ShareProblem.slowDown,
        _ => ShareProblem.unavailable,
      },
    );
  }
}
