import 'dart:convert';

import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/cloud/cloud_config.dart';
import 'package:board_app/cloud/credential_store.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final CloudConfig fakeCloudConfig = CloudConfig(
  backend: Uri.parse('https://backend.test'),
  publishableKey: 'publishable-key',
  site: Uri.parse('https://site.test'),
);

final class FakeCloud {
  final Map<String, ({String password, String name})> accounts = {};

  final Set<String> sessions = {};

  final Set<String> tokens = {};

  final Map<String, String> ids = {};

  final Map<String, String> _sessionUser = {}, _tokenUser = {};

  Future<http.Response?> Function(http.Request r, String? userId)? more;

  bool offline = false;

  final List<http.Request> requests = [];

  (int, Map<String, Object?>) aiAnswer = (
    200,
    {'text': 'and so on.', 'remaining': 99},
  );

  final List<(int, Map<String, Object?>)> aiQueue = [];

  (int, Map<String, Object?>) planRefreshAnswer = (
    200,
    {'ok': true, 'plus': true, 'until': null},
  );

  void Function(String user)? onPlanRefresh;

  (int, Map<String, Object?>) feedbackAnswer = (201, {'ok': true});

  Future<void>? feedbackHold;

  Future<void>? aiHold;

  int rejectNextSiteCalls = 0;

  bool deleted = false;

  int _counter = 0;

  late final http.Client client = MockClient(_handle);

  CloudAccount account([CredentialStore? store]) => CloudAccount(
    config: fakeCloudConfig,
    store: store ?? MemoryCredentialStore(),
    client: client,
  );

  CloudAccount webAccount([CredentialStore? store]) => CloudAccount(
    config: fakeCloudConfig,
    store: store ?? MemoryCredentialStore(),
    client: client,
    headerSession: true,
    makesDeviceAccounts: false,
  );

  String serverPlan = 'free';

  List<http.Request> to(String path) => [
    for (final r in requests)
      if (r.url.path == path) r,
  ];

  String? userOf(String? token) {
    final email = _tokenUser[token];
    return email == null ? null : ids[email];
  }

  Future<http.Response> _handle(http.Request r) async {
    if (offline) throw http.ClientException('offline', r.url);
    requests.add(r);
    Map<String, Object?> body() =>
        r.body.isEmpty ? const {} : jsonDecode(r.body) as Map<String, Object?>;
    http.Response json(int status, Object? data, {Map<String, String>? h}) =>
        http.Response(
          jsonEncode(data),
          status,
          headers: {'content-type': 'application/json', ...?h},
        );
    final headerJar =
        r.headers['X-AmplifyGen3-Session'] ??
        r.headers['x-amplifygen3-session'];
    String? session() {
      final cookie =
          headerJar ?? r.headers['Cookie'] ?? r.headers['cookie'] ?? '';
      final m = RegExp(r'session=([^;]+)').firstMatch(cookie);
      final v = m?.group(1);
      return v != null && sessions.contains(v) ? v : null;
    }

    String? bearer() {
      final m = RegExp(
        r'^Bearer (.+)$',
      ).firstMatch(r.headers['Authorization'] ?? '');
      return m?.group(1);
    }

    switch (r.url.path) {
      case '/auth/sign-up/email':
        final b = body();
        final email = b['email']! as String;
        if (accounts.containsKey(email)) {
          return json(422, {'code': 'USER_ALREADY_EXISTS'});
        }
        if ((b['password']! as String).length < 10) {
          return json(400, {'code': 'PASSWORD_TOO_SHORT'});
        }
        accounts[email] = (
          password: b['password']! as String,
          name: b['name']! as String,
        );
        return _signedIn(email, json, tokenMode: headerJar != null);
      case '/auth/sign-in/email':
        final b = body();
        final a = accounts[b['email']];
        if (a == null || a.password != b['password']) {
          return json(401, {'code': 'INVALID_EMAIL_OR_PASSWORD'});
        }
        return _signedIn(
          b['email']! as String,
          json,
          tokenMode: headerJar != null,
        );
      case '/auth/token':
        final s = session();
        if (s == null) return json(401, {'error': 'no session'});
        final t = 'token-${_counter++}-abcdefghijklmnopqrstuvwxyz';
        tokens.add(t);
        _tokenUser[t] = _sessionUser[s]!;
        return json(200, {'token': t});
      case '/auth/sign-out':
        final s = session();
        if (s != null) sessions.remove(s);
        return json(200, {'success': true});
      case '/rest/rpc/ai_allowance' when more == null:
        final t = bearer();
        if (t == null || !tokens.contains(t)) return json(401, {});
        return json(200, {
          'plan': serverPlan,
          'used': 0,
          'allowance': serverPlan == 'plus' ? 100 : 0,
          'enabled': true,
        });
      case '/api/feedback':
        final t = bearer();
        if (t != null) {
          if (rejectNextSiteCalls > 0) {
            rejectNextSiteCalls--;
            tokens.remove(t);
            return json(401, {'error': 'not_signed_in'});
          }
          if (!tokens.contains(t)) {
            return json(401, {'error': 'not_signed_in'});
          }
        }
        if (feedbackHold case final hold?) await hold;
        final (status, data) = feedbackAnswer;
        return json(status, data);
      case '/api/ai':
      case '/api/account/delete':
      case '/api/plan/refresh':
        final t = bearer();
        if (rejectNextSiteCalls > 0) {
          rejectNextSiteCalls--;
          tokens.remove(t);
          return json(401, {'error': 'not_signed_in'});
        }
        if (t == null || !tokens.contains(t)) {
          return json(401, {'error': 'not_signed_in'});
        }
        if (r.url.path == '/api/account/delete') {
          if (r.body != '{"confirm":"DELETE MY ACCOUNT"}') {
            return json(400, {'error': 'not_confirmed'});
          }
          deleted = true;
          sessions.clear();
          return json(200, {'ok': true});
        }
        if (r.url.path == '/api/plan/refresh') {
          if (userOf(t) case final user?) onPlanRefresh?.call(user);
          final (status, data) = planRefreshAnswer;
          return json(status, data);
        }
        if (aiHold case final hold?) await hold;
        final (status, data) = aiQueue.isEmpty ? aiAnswer : aiQueue.removeAt(0);
        return json(status, data);
    }
    final extra = more;
    if (extra != null) {
      final t = bearer();
      final user = t != null && tokens.contains(t) ? userOf(t) : null;
      final answer = await extra(r, user);
      if (answer != null) return answer;
    }
    return json(404, {'error': 'not_found'});
  }

  http.Response _signedIn(
    String email,
    http.Response Function(int, Object?, {Map<String, String>? h}) json, {
    bool tokenMode = false,
  }) {
    final s = 'session-${_counter++}';
    sessions.add(s);
    _sessionUser[s] = email;
    final a = accounts[email]!;
    final id = ids[email] ??= 'u${ids.length + 1}';
    return json(
      200,
      {
        'token': 'ignored',
        'user': {'id': id, 'email': email, 'name': a.name},
      },
      h: tokenMode
          ? {
              'x-amplifygen3-set-session': jsonEncode([
                'stale=; Max-Age=0; Path=/; Secure; HttpOnly',
                'session=$s; Path=/; Max-Age=604800; HttpOnly; Secure',
              ]),
            }
          : {
              'set-cookie':
                  'session=$s; Path=/; HttpOnly; Secure; SameSite=Lax; '
                  'Expires=Wed, 21 Oct 2099 07:28:00 GMT,'
                  'session_data=cached; Path=/; Max-Age=300',
            },
    );
  }
}
