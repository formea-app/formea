import 'dart:convert';

import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/cloud/cloud_config.dart';
import 'package:board_app/cloud/credential_store.dart';
import 'package:board_app/cloud/social_sign_in.dart';
import 'package:board_app/plan/plan_account.dart';
import 'package:board_app/plan/plan_store.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../plan/plan_store_test.dart' show ScriptedBridge;

final CloudConfig _config = CloudConfig(
  backend: Uri.parse('https://backend.test'),
  publishableKey: 'publishable-key',
  site: Uri.parse('https://site.test'),
);

const _session = '__Secure-amplifygen3.session_token';
const _state = '__Secure-amplifygen3.state';

final class _Backend {
  final List<http.Request> requests = [];

  final Map<String, ({String id, String email, String name})> sessions = {};

  final Map<String, ({String challenge, String provider})> flows = {};

  final Map<String, String> handles = {};

  ({String id, String email, String name}) person = (
    id: 'g1',
    email: 'ana@gmail.com',
    name: 'Ana',
  );

  (int, Map<String, Object?>)? idTokenRefusal;

  String? callbackError;

  bool givesSession = true;

  int _n = 0;
  bool deleted = false;

  late final http.Client client = MockClient(_handle);

  List<http.Request> to(String path) => [
    for (final r in requests)
      if (r.url.path == path) r,
  ];

  Uri browse(Uri page, {Uri? landing}) {
    final stateValue = page.queryParameters['flow']!;
    final handle = 'handle-${_n++}-abcdefgh';
    handles[handle] = stateValue;
    final root = landing ?? Uri.parse(page.queryParameters['back']!);
    final ret = utf8.decode(
      base64Url.decode(
        base64Url.normalize(root.queryParameters['amplifygen3_return']!),
      ),
    );
    final appState = Uri.parse(ret).queryParameters['state']!;
    return Uri.parse('formea://signin?state=$appState&resume=$handle');
  }

  http.Response _json(int status, Object? body, [Map<String, String>? h]) =>
      http.Response(
        jsonEncode(body),
        status,
        headers: {'content-type': 'application/json', ...?h},
      );

  String _open(({String id, String email, String name}) who) {
    final s = 'sess-${_n++}';
    sessions[s] = who;
    return s;
  }

  String? _sessionOf(http.Request r) {
    final cookie = r.headers['Cookie'] ?? '';
    final m = RegExp('$_session=([^;]+)').firstMatch(cookie);
    return m != null && sessions.containsKey(m.group(1)) ? m.group(1) : null;
  }

  Future<http.Response> _handle(http.Request r) async {
    requests.add(r);
    final body = r.body.isEmpty
        ? const <String, Object?>{}
        : jsonDecode(r.body) as Map<String, Object?>;
    switch (r.url.path) {
      case '/auth/sign-in/social':
        if (body['idToken'] case final Map<String, Object?> idToken) {
          if (idTokenRefusal case (final status, final data)?) {
            return _json(status, data);
          }
          if (idToken['token'] != 'apple-id-token') {
            return _json(401, {'code': 'INVALID_TOKEN'});
          }
          final s = _open(person);
          return _json(
            200,
            {
              'redirect': false,
              'token': 'ignored',
              'user': {
                'id': person.id,
                'email': person.email,
                'name': person.name,
              },
            },
            {'set-cookie': '$_session=$s; Path=/; HttpOnly; Secure'},
          );
        }
        final challenge = r.headers['X-AmplifyGen3-Code-Challenge'];
        if (r.headers['X-AmplifyGen3-Session'] == null || challenge == null) {
          return _json(400, {'code': 'TOKEN_MODE_REQUIRED'});
        }
        final provider = body['provider']! as String;
        final stateValue = 'st-${_n++}';
        flows[stateValue] = (challenge: challenge, provider: provider);
        final host = provider == 'google'
            ? 'accounts.google.com'
            : 'appleid.apple.com';
        final page = Uri.https(host, '/auth', {
          'flow': stateValue,
          'back': body['callbackURL']! as String,
        });
        return _json(
          200,
          {'url': page.toString(), 'redirect': true},
          {
            'x-amplifygen3-set-session': jsonEncode([
              '$_state=$stateValue; Max-Age=600; Path=/; HttpOnly; Secure',
            ]),
          },
        );
      case '/auth/sign-up/email':
      case '/auth/sign-in/email':
        final email = body['email']! as String;
        final who = (id: 'd-${email.hashCode}', email: email, name: 'Formea');
        return _json(
          200,
          {
            'user': {'id': who.id, 'email': email, 'name': who.name},
          },
          {'set-cookie': '$_session=${_open(who)}; Path=/; HttpOnly; Secure'},
        );
      case '/auth/token-mode/resume':
        final handle = body['handle'];
        final stateValue = handles.remove(handle);
        if (stateValue == null) {
          return _json(401, {'code': 'INVALID_RESUME_HANDLE'});
        }
        final jar = r.headers['X-AmplifyGen3-Session'] ?? '';
        if (!jar.contains('$_state=$stateValue')) {
          return _json(200, {
            'redirectTo':
                'https://backend.test/auth/callback/error?error=state_mismatch',
          });
        }
        flows.remove(stateValue);
        if (callbackError case final e?) {
          return _json(200, {
            'redirectTo': 'https://backend.test/auth/callback/error?error=$e',
          });
        }
        final lines = ['$_state=; Max-Age=0; Path=/'];
        if (givesSession) {
          lines.add('$_session=${_open(person)}; Max-Age=604800; Path=/');
        }
        return _json(
          200,
          {'redirectTo': 'https://site.test/app/signin'},
          {'x-amplifygen3-set-session': jsonEncode(lines)},
        );
      case '/auth/get-session':
        final s = _sessionOf(r);
        if (s == null) return _json(200, null);
        final who = sessions[s]!;
        return _json(200, {
          'session': {'token': 'x'},
          'user': {'id': who.id, 'email': who.email, 'name': who.name},
        });
      case '/auth/token':
        final s = _sessionOf(r);
        if (s == null) return _json(401, {'error': 'no session'});
        return _json(200, {'token': 'jwt-of-${sessions[s]!.id}'});
      case '/auth/sign-out':
        final s = _sessionOf(r);
        if (s != null) sessions.remove(s);
        return _json(200, {'success': true});
      case '/api/account/delete':
        if (r.headers['Authorization'] != 'Bearer jwt-of-${person.id}') {
          return _json(401, {'error': 'auth'});
        }
        deleted = true;
        sessions.clear();
        return _json(200, {'ok': true});
    }
    return _json(404, {'error': 'not_found'});
  }
}

final class _Platform implements SocialSignInPlatform {
  _Platform(this.backend, {this.nativeApple = true});

  final _Backend backend;
  final bool nativeApple;

  AppleIdCredential? Function(String hashedNonce) apple = (_) =>
      (identityToken: 'apple-id-token', givenName: 'Ana', familyName: 'Gómez');

  late Uri? Function(Uri page) browser = backend.browse;

  final List<String> nonces = [];
  final List<Uri> pages = [];

  @override
  bool get hasNativeApple => nativeApple;

  @override
  Future<AppleIdCredential?> appleCredential({
    required String hashedNonce,
  }) async {
    nonces.add(hashedNonce);
    return apple(hashedNonce);
  }

  @override
  Future<Uri?> openWebSignIn(Uri url, {required String callbackScheme}) async {
    expect(callbackScheme, 'formea');
    pages.add(url);
    return browser(url);
  }
}

void main() {
  late _Backend backend;
  late CloudAccount account;
  late _Platform platform;
  late SocialSignIn social;

  setUp(() {
    backend = _Backend();
    account = CloudAccount(
      config: _config,
      store: MemoryCredentialStore(),
      client: backend.client,
    );
    platform = _Platform(backend);
    social = SocialSignIn(account: account, platform: platform);
  });

  group('the order of the buttons', () {
    test('Apple first on Apple platforms, Google first on Android', () {
      for (final p in [TargetPlatform.iOS, TargetPlatform.macOS]) {
        expect(socialProvidersFor(p), [
          SocialProvider.apple,
          SocialProvider.google,
        ]);
      }
      expect(socialProvidersFor(TargetPlatform.android), [
        SocialProvider.google,
        SocialProvider.apple,
      ]);
      for (final p in [
        TargetPlatform.windows,
        TargetPlatform.linux,
        TargetPlatform.fuchsia,
      ]) {
        expect(socialProvidersFor(p), isEmpty);
      }
    });
  });

  group("Apple's own sheet", () {
    test(
      'signs in with the ID token, its nonce and the name Apple gave',
      () async {
        expect(
          await social.signIn(SocialProvider.apple),
          isA<SocialSignedIn>(),
        );
        expect(account.isSignedIn, isTrue);
        expect(account.profile!.id, 'g1');
        expect(account.profile!.email, 'ana@gmail.com');
        final sent = jsonDecode(backend.to('/auth/sign-in/social').single.body);
        final nonce = platform.nonces.single;
        expect(nonce, matches(RegExp(r'^[0-9a-f]{64}$')));
        expect(sent, {
          'provider': 'apple',
          'idToken': {
            'token': 'apple-id-token',
            'nonce': nonce,
            'user': {
              'name': {'firstName': 'Ana', 'lastName': 'Gómez'},
            },
          },
        });
        final r = backend.to('/auth/sign-in/social').single;
        expect(r.headers['apikey'], 'publishable-key');
        expect(r.headers['Origin'], 'https://backend.test');
        expect(r.headers.containsKey('X-AmplifyGen3-Session'), isFalse);
        expect(await account.token(), 'jwt-of-g1');
      },
    );

    test(
      'no name is sent when Apple gives none (not the first time)',
      () async {
        platform.apple = (_) => (
          identityToken: 'apple-id-token',
          givenName: null,
          familyName: null,
        );
        expect(
          await social.signIn(SocialProvider.apple),
          isA<SocialSignedIn>(),
        );
        final sent =
            jsonDecode(backend.to('/auth/sign-in/social').single.body) as Map;
        expect((sent['idToken'] as Map).containsKey('user'), isFalse);
      },
    );

    test('a closed sheet is a cancel, and nothing is sent', () async {
      platform.apple = (_) => null;
      expect(await social.signIn(SocialProvider.apple), isA<SocialCancelled>());
      expect(backend.requests, isEmpty);
      expect(account.isSignedIn, isFalse);
    });

    test('a sheet that fails is a failure', () async {
      platform.apple = (_) => throw StateError('no Apple ID');
      final outcome = await social.signIn(SocialProvider.apple);
      expect((outcome as SocialFailed).problem, AccountProblem.unavailable);
      expect(account.isSignedIn, isFalse);
    });

    test('a token the backend refuses is a failure', () async {
      platform.apple = (_) =>
          (identityToken: 'forged', givenName: null, familyName: null);
      final outcome = await social.signIn(SocialProvider.apple);
      expect((outcome as SocialFailed).problem, AccountProblem.unavailable);
      expect(account.isSignedIn, isFalse);
    });

    test('an address that already has an account says so', () async {
      backend.idTokenRefusal = (
        401,
        {'code': 'ACCOUNT_NOT_LINKED', 'message': 'account not linked'},
      );
      final outcome = await social.signIn(SocialProvider.apple);
      expect((outcome as SocialFailed).problem, AccountProblem.emailTaken);
    });

    test('too many tries is told apart', () async {
      backend.idTokenRefusal = (429, {'code': 'over_request_rate_limit'});
      final outcome = await social.signIn(SocialProvider.apple);
      expect((outcome as SocialFailed).problem, AccountProblem.slowDown);
    });
  });

  group('the browser sheet', () {
    test('Google: token mode with PKCE, a resume bound to the flow, then '
        'the session', () async {
      expect(await social.signIn(SocialProvider.google), isA<SocialSignedIn>());
      expect(account.profile!.id, 'g1');
      expect(account.profile!.name, 'Ana');

      final start = backend.to('/auth/sign-in/social').single;
      expect(start.headers['X-AmplifyGen3-Session'], '');
      final challenge = start.headers['X-AmplifyGen3-Code-Challenge']!;
      expect(challenge, matches(RegExp(r'^[A-Za-z0-9_-]{43}$')));
      final sent = jsonDecode(start.body) as Map<String, Object?>;
      expect(sent['provider'], 'google');
      expect(sent['amplifygen3Resume'], isTrue);
      final landing = Uri.parse(sent['callbackURL']! as String);
      expect(landing.origin, 'https://site.test');
      expect(landing.path, '/');
      expect(landing.queryParameters['amplifygen3_mode'], 'token');
      final ret = utf8.decode(
        base64Url.decode(
          base64Url.normalize(landing.queryParameters['amplifygen3_return']!),
        ),
      );
      expect(ret, matches(RegExp(r'^/app/signin\?state=[A-Za-z0-9_-]{43}$')));

      expect(platform.pages.single.host, 'accounts.google.com');
      final resume = backend.to('/auth/token-mode/resume').single;
      expect(resume.headers['X-AmplifyGen3-Session'], startsWith('$_state='));
      expect(await account.token(), 'jwt-of-g1');
      for (final r in backend.requests) {
        expect(r.url.query, isEmpty);
      }
    });

    test('Apple on Android and the Mac goes through the browser too', () async {
      final web = SocialSignIn(
        account: account,
        platform: _Platform(backend, nativeApple: false),
      );
      expect(await web.signIn(SocialProvider.apple), isA<SocialSignedIn>());
      expect(backend.to('/auth/token-mode/resume'), hasLength(1));
    });

    test('a closed sheet is a cancel, and no session is asked for', () async {
      platform.browser = (_) => null;
      expect(
        await social.signIn(SocialProvider.google),
        isA<SocialCancelled>(),
      );
      expect(backend.to('/auth/token-mode/resume'), isEmpty);
      expect(account.isSignedIn, isFalse);
    });

    test('a person who says no at Google is a cancel', () async {
      backend.callbackError = 'access_denied';
      expect(
        await social.signIn(SocialProvider.google),
        isA<SocialCancelled>(),
      );
      expect(account.isSignedIn, isFalse);
    });

    test('an error handed straight to the app is read too', () async {
      platform.browser = (page) {
        final ok = backend.browse(page);
        final state = ok.queryParameters['state'];
        return Uri.parse(
          'formea://signin?state=$state&error=account_not_linked',
        );
      };
      final outcome = await social.signIn(SocialProvider.google);
      expect((outcome as SocialFailed).problem, AccountProblem.emailTaken);
    });

    test('an answer for another flow is dropped', () async {
      platform.browser = (page) {
        final ok = backend.browse(page);
        return ok.replace(
          queryParameters: {
            ...ok.queryParameters,
            'state': 'somebody-elses-state-value-xxxxxxxxxxxxxxxx',
          },
        );
      };
      final outcome = await social.signIn(SocialProvider.google);
      expect(outcome, isA<SocialFailed>());
      expect(backend.to('/auth/token-mode/resume'), isEmpty);
      expect(account.isSignedIn, isFalse);
    });

    test('an answer at another address is dropped', () async {
      platform.browser = (page) {
        final ok = backend.browse(page);
        return ok.replace(scheme: 'https', host: 'evil.example');
      };
      expect(await social.signIn(SocialProvider.google), isA<SocialFailed>());
      expect(backend.to('/auth/token-mode/resume'), isEmpty);
    });

    test('a provider page on a host that is not the provider is never '
        'opened', () async {
      for (final url in [
        'https://accounts.google.com.evil.example/auth',
        'http://accounts.google.com/auth',
        'https://appleid.apple.com/auth',
      ]) {
        final a = CloudAccount(
          config: _config,
          store: MemoryCredentialStore(),
          client: MockClient(
            (r) async =>
                http.Response(jsonEncode({'url': url, 'redirect': true}), 200),
          ),
        );
        final p = _Platform(backend);
        final outcome = await SocialSignIn(
          account: a,
          platform: p,
        ).signIn(SocialProvider.google);
        expect(outcome, isA<SocialFailed>(), reason: url);
        expect(p.pages, isEmpty, reason: url);
      }
    });

    test('a handle is spent once: a second resume is refused', () async {
      Uri? first;
      platform.browser = (page) => first = backend.browse(page);
      expect(await social.signIn(SocialProvider.google), isA<SocialSignedIn>());
      final handle = first!.queryParameters['resume'];
      final again = await backend.client.post(
        Uri.parse('https://backend.test/auth/token-mode/resume'),
        body: jsonEncode({'handle': handle}),
      );
      expect(again.statusCode, 401);
    });

    test('a resume without a session is a failure', () async {
      backend.givesSession = false;
      final outcome = await social.signIn(SocialProvider.google);
      expect((outcome as SocialFailed).problem, AccountProblem.unavailable);
      expect(account.isSignedIn, isFalse);
    });

    test('no connection is told apart', () async {
      final offline = CloudAccount(
        config: _config,
        store: MemoryCredentialStore(),
        client: MockClient((r) async => throw http.ClientException('off')),
      );
      final outcome = await SocialSignIn(
        account: offline,
        platform: platform,
      ).signIn(SocialProvider.google);
      expect((outcome as SocialFailed).problem, AccountProblem.network);
    });
  });

  group('afterwards it is an ordinary account', () {
    test('the store is told its id, and signing out tells it again', () async {
      final bridge = ScriptedBridge();
      final link = PlanAccountLink(PlanStore.memory(bridge: bridge), account)
        ..start();
      addTearDown(link.dispose);
      await _settle();
      expect(await social.signIn(SocialProvider.google), isA<SocialSignedIn>());
      await _settle();
      expect(bridge.identities, [null, 'g1']);

      await account.signOut();
      await _settle();
      expect(bridge.identities, [null, 'g1', null]);
      expect(backend.sessions, isEmpty);
    });

    test('a device account is kept aside: signing out of Google and '
        'paying again comes back to it', () async {
      expect(await account.ensureDeviceAccount(), isNull);
      final device = account.profile!.email;
      expect(account.isDeviceAccount, isTrue);
      expect(await social.signIn(SocialProvider.google), isA<SocialSignedIn>());
      expect(account.isDeviceAccount, isFalse);
      expect(account.profile!.email, 'ana@gmail.com');
      await account.signOut();
      expect(await account.ensureDeviceAccount(), isNull);
      expect(account.profile!.email, device);
      expect(backend.to('/auth/sign-in/email'), hasLength(1));
    });

    test('deleting the account works as for any account', () async {
      expect(await social.signIn(SocialProvider.apple), isA<SocialSignedIn>());
      expect(await account.deleteAccount(), isNull);
      expect(backend.deleted, isTrue);
      expect(account.isSignedIn, isFalse);
    });

    test('a new launch restores the session', () async {
      final store = MemoryCredentialStore();
      final a = CloudAccount(
        config: _config,
        store: store,
        client: backend.client,
      );
      await SocialSignIn(
        account: a,
        platform: platform,
      ).signIn(SocialProvider.google);
      final again = CloudAccount(
        config: _config,
        store: store,
        client: backend.client,
      );
      await again.restore();
      expect(again.isSignedIn, isTrue);
      expect(again.profile!.id, 'g1');
      expect(await again.token(), 'jwt-of-g1');
    });
  });

  group('helpers', () {
    test('the PKCE challenge is base64url(SHA-256) without padding', () {
      expect(
        pkceChallenge('dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk'),
        'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM',
      );
      expect(sha256.convert(utf8.encode('x')).toString(), hasLength(64));
    });

    test('set-session lines apply in order; an expired cookie goes', () {
      var jar = applySetSession(const {}, jsonEncode(['a=1; Path=/', 'b=2']));
      expect(jar, {'a': '1', 'b': '2'});
      jar = applySetSession(jar, jsonEncode(['a=; Max-Age=0', 'b=3']));
      expect(jar, {'b': '3'});
      expect(applySetSession(jar, 'not json'), jar);
      expect(applySetSession(jar, null), jar);
    });

    test('only formea://signin with the right state is an answer', () {
      const s = 'the-state';
      expect(
        parseAppCallback(Uri.parse('formea://signin?state=$s&resume=h'), s),
        isNotNull,
      );
      expect(
        parseAppCallback(Uri.parse('formea://other?state=$s&resume=h'), s),
        isNull,
      );
      expect(
        parseAppCallback(Uri.parse('evil://signin?state=$s&resume=h'), s),
        isNull,
      );
      expect(
        parseAppCallback(Uri.parse('formea://signin?state=x&resume=h'), s),
        isNull,
      );
      expect(
        parseAppCallback(
          Uri.parse('formea://signin?state=$s&state=$s&resume=h'),
          s,
        ),
        isNull,
      );
      expect(
        parseAppCallback(Uri.parse('formea://signin?state=$s'), s),
        isNull,
      );
    });

    test('OAuth errors: a no is a cancel, a link refusal is taken', () {
      expect(problemOfOAuthError('access_denied'), isNull);
      expect(problemOfOAuthError('user_cancelled_authorize'), isNull);
      expect(
        problemOfOAuthError('account_not_linked'),
        AccountProblem.emailTaken,
      );
      expect(problemOfOAuthError('invalid_code'), AccountProblem.unavailable);
    });
  });
}

Future<void> _settle() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}
