import 'dart:convert';

import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/cloud/cloud_config.dart';
import 'package:board_app/cloud/credential_store.dart';
import 'package:board_app/cloud/invite_arrival.dart';
import 'package:board_app/cloud/social_sign_in.dart';
import 'package:board_app/cloud/web_social_sign_in.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../support/memory_page.dart';

final CloudConfig _config = CloudConfig(
  backend: Uri.parse('https://backend.test'),
  publishableKey: 'publishable-key',
  site: Uri.parse('https://site.test'),
);

const _session = '__Host-amplifygen3.session_token';
const _state = '__Host-amplifygen3.state';

final class _Backend {
  final List<http.Request> requests = [];
  final Map<String, String> flows = {};
  final Map<String, String> handles = {};
  String? callbackError;
  int _n = 0;

  late final http.Client client = MockClient(_handle);

  List<http.Request> to(String path) => [
    for (final r in requests)
      if (r.url.path == path) r,
  ];

  Uri landingOf(Uri providerPage) {
    final flow = providerPage.queryParameters['flow']!;
    final handle = 'handle-${_n++}-abcdefgh';
    handles[handle] = flow;
    final back = Uri.parse(providerPage.queryParameters['back']!);
    return back.replace(
      queryParameters: {
        'amplifygen3_return': back.queryParameters['amplifygen3_return'],
        'amplifygen3_resume': handle,
      },
    );
  }

  http.Response _json(int status, Object? body, [List<String>? session]) =>
      http.Response(
        jsonEncode(body),
        status,
        headers: {
          'content-type': 'application/json',
          'x-amplifygen3-set-session': ?session == null
              ? null
              : jsonEncode(session),
        },
      );

  Future<http.Response> _handle(http.Request r) async {
    requests.add(r);
    final jar = r.headers['X-AmplifyGen3-Session'] ?? '';
    final body = r.body.isEmpty
        ? const <String, Object?>{}
        : jsonDecode(r.body) as Map<String, Object?>;
    switch (r.url.path) {
      case '/auth/sign-in/social' when body['idToken'] != null:
        if (r.headers['X-AmplifyGen3-Code-Challenge']?.length != 43 ||
            !'${body['callbackURL']}'.contains('amplifygen3_mode=token')) {
          return _json(400, {'code': 'CODE_CHALLENGE_REQUIRED'});
        }
        final given = body['idToken']! as Map<String, Object?>;
        final claims = jsonDecode(
          utf8.decode(
            base64Url.decode(
              base64Url.normalize((given['token']! as String).split('.')[1]),
            ),
          ),
        );
        if (callbackError case final e?) return _json(401, {'code': e});
        if ((claims as Map)['nonce'] != given['nonce']) {
          return _json(401, {'code': 'INVALID_TOKEN'});
        }
        return _json(
          200,
          {'redirect': false},
          ['$_session=sess-1; Max-Age=604800; Path=/; HttpOnly; Secure'],
        );
      case '/auth/sign-in/social':
        final flow = 'flow-${_n++}';
        flows[flow] = r.headers['X-AmplifyGen3-Code-Challenge'] ?? '';
        final host = body['provider'] == 'apple'
            ? 'appleid.apple.com'
            : 'accounts.google.com';
        final page = Uri.https(host, '/o', {
          'flow': flow,
          'back': body['callbackURL'],
        });
        return _json(
          200,
          {'url': page.toString(), 'redirect': true},
          ['$_state=$flow; Max-Age=300; Path=/; HttpOnly; Secure'],
        );
      case '/auth/token-mode/resume':
        final flow = handles.remove(body['handle']);
        if (flow == null || !jar.contains('$_state=$flow')) {
          return _json(400, {'code': 'INVALID_HANDLE'});
        }
        if (callbackError case final e?) {
          return _json(200, {'redirectTo': 'https://site.test/?error=$e'});
        }
        return _json(
          200,
          {'redirectTo': 'https://site.test/'},
          [
            '$_state=; Max-Age=0; Path=/',
            '$_session=sess-1; Max-Age=604800; Path=/; HttpOnly; Secure',
          ],
        );
      case '/auth/get-session':
        if (!jar.contains('$_session=sess-1')) return _json(200, null);
        return _json(200, {
          'session': {'id': 's'},
          'user': {'id': 'g1', 'email': 'ana@gmail.com', 'name': 'Ana'},
        });
    }
    return _json(404, {'path': r.url.path});
  }
}

void main() {
  late _Backend backend;
  late MemoryCredentialStore store;
  late CloudAccount account;

  setUp(() async {
    backend = _Backend();
    store = MemoryCredentialStore();
    account = CloudAccount(
      config: _config,
      store: store,
      client: backend.client,
      headerSession: true,
      makesDeviceAccounts: false,
    );
    await account.restore();
  });

  WebSocialSignIn signer(MemoryPage page, {DateTime Function()? now}) =>
      WebSocialSignIn(account: account, page: page, now: now);

  Future<Uri> leave(MemoryPage page, SocialProvider provider) async {
    final pending = signer(page).signIn(provider);
    await pumpEventQueue();
    expect(page.left, hasLength(1));
    pending.ignore();
    return backend.landingOf(page.left.single);
  }

  test('leaves for the provider and signs in on the way back', () async {
    final page = MemoryPage('https://site.test/');
    final landing = await leave(page, SocialProvider.apple);

    final start = backend.to('/auth/sign-in/social').single;
    expect(start.headers['X-AmplifyGen3-Session'], '');
    expect(start.headers.containsKey('Cookie'), isFalse);
    expect(start.headers.containsKey('Origin'), isFalse);
    expect(start.headers['X-AmplifyGen3-Code-Challenge'], isNotEmpty);
    final callback = Uri.parse(
      (jsonDecode(start.body) as Map<String, Object?>)['callbackURL']!
          as String,
    );
    expect(callback.origin, 'https://site.test');
    expect(callback.queryParameters['amplifygen3_mode'], 'token');
    final ret = utf8.decode(
      base64Url.decode(
        base64Url.normalize(callback.queryParameters['amplifygen3_return']!),
      ),
    );
    expect(ret, startsWith('/web/signin?state='));
    expect(page.left.single.host, 'appleid.apple.com');
    expect(page.kept.values.single, isNot(contains(_session)));

    page.location = landing;
    final end = await signer(page).complete();
    expect(end?.provider, SocialProvider.apple);
    expect(end?.outcome, isA<SocialSignedIn>());
    expect(account.isSignedIn, isTrue);
    expect(account.profile?.email, 'ana@gmail.com');
    expect(page.location.toString(), 'https://site.test/');
    expect(page.kept, isEmpty);
    expect(await store.read(), contains('sess-1'));
  });

  test('a landing is used once', () async {
    final page = MemoryPage('https://site.test/');
    final landing = await leave(page, SocialProvider.apple);
    expect(page.left.single.host, 'appleid.apple.com');
    page.location = landing;
    expect((await signer(page).complete())?.outcome, isA<SocialSignedIn>());
    await account.signOut();
    page.location = landing;
    expect(await signer(page).complete(), isNull);
    expect(account.isSignedIn, isFalse);
  });

  test('a landing this tab did not start signs nobody in', () async {
    final mine = MemoryPage('https://site.test/');
    final landing = await leave(mine, SocialProvider.apple);
    final other = MemoryPage(landing.toString());
    expect(await signer(other).complete(), isNull);
    expect(other.location.toString(), 'https://site.test/');
    expect(backend.to('/auth/token-mode/resume'), isEmpty);
    expect(account.isSignedIn, isFalse);
  });

  test('a landing with another state is dropped', () async {
    final page = MemoryPage('https://site.test/');
    final landing = await leave(page, SocialProvider.apple);
    final other = base64Url
        .encode(utf8.encode('/web/signin?state=${'x' * 43}'))
        .replaceAll('=', '');
    page.location = landing.replace(
      queryParameters: {
        ...landing.queryParameters,
        'amplifygen3_return': other,
      },
    );
    expect(await signer(page).complete(), isNull);
    expect(backend.to('/auth/token-mode/resume'), isEmpty);
    expect(page.kept, isEmpty);
  });

  test('a flow older than its patience is dropped', () async {
    final page = MemoryPage('https://site.test/');
    final landing = await leave(page, SocialProvider.apple);
    page.location = landing;
    final late = DateTime.now().add(const Duration(minutes: 16));
    expect(await signer(page, now: () => late).complete(), isNull);
    expect(account.isSignedIn, isFalse);
  });

  test('a refusal at the provider is a cancelled sign-in', () async {
    final page = MemoryPage('https://site.test/');
    final landing = await leave(page, SocialProvider.apple);
    page.location = landing.replace(
      queryParameters: {
        'amplifygen3_return': landing.queryParameters['amplifygen3_return'],
        'error': 'access_denied',
      },
    );
    final end = await signer(page).complete();
    expect(end?.outcome, isA<SocialCancelled>());
    expect(page.location.toString(), 'https://site.test/');
  });

  test('an address that has an account already says so', () async {
    final page = MemoryPage('https://site.test/');
    final landing = await leave(page, SocialProvider.apple);
    backend.callbackError = 'account_not_linked';
    page.location = landing;
    final end = await signer(page).complete();
    expect(
      end?.outcome,
      isA<SocialFailed>().having(
        (f) => f.problem,
        'problem',
        AccountProblem.emailTaken,
      ),
    );
    expect(account.isSignedIn, isFalse);
  });

  test('Back from the provider is a cancelled sign-in', () async {
    final page = MemoryPage('https://site.test/');
    final pending = signer(page).signIn(SocialProvider.apple);
    await pumpEventQueue();
    page.comeBack();
    expect(await pending, isA<SocialCancelled>());
    expect(page.kept, isEmpty);
  });

  test('a page that is not a landing is left alone', () async {
    for (final address in [
      'https://site.test/',
      'https://site.test/?amplifygen3_resume=handle-abcdefgh',
      'https://site.test/?amplifygen3_return=${base64Url.encode(utf8.encode('/app/signin?state=${'a' * 43}')).replaceAll('=', '')}&amplifygen3_resume=handle-abcdefgh',
      'https://site.test/?amplifygen3_return=${base64Url.encode(utf8.encode('https://evil.example/web/signin?state=${'a' * 43}')).replaceAll('=', '')}',
    ]) {
      final page = MemoryPage(address);
      expect(parseWebLanding(page.location), isNull, reason: address);
      expect(await signer(page).complete(), isNull);
      expect(page.location.toString(), address);
    }
    final ret = base64Url
        .encode(utf8.encode('/web/signin?state=${'a' * 43}'))
        .replaceAll('=', '');
    expect(
      parseWebLanding(
        Uri.parse(
          'https://site.test/?amplifygen3_return=$ret&amplifygen3_return=$ret',
        ),
      ),
      isNull,
    );
    expect(
      parseWebLanding(
        Uri.parse('https://site.test/?amplifygen3_return=$ret'),
      )?.error,
      'incomplete',
    );
  });

  group('Google', () {
    Uri answer(Uri page, {String? nonce, String? state, String? error}) {
      final q = page.queryParameters;
      final claims = base64Url
          .encode(utf8.encode(jsonEncode({'nonce': nonce ?? q['nonce']})))
          .replaceAll('=', '');
      return Uri.parse(
        '${q['redirect_uri']}#state=${state ?? q['state']}&'
        '${error == null ? 'id_token=aaaa.$claims.cccc' : 'error=$error'}'
        '&authuser=0&prompt=none',
      );
    }

    Future<Uri> leaveForGoogle(MemoryPage page) async {
      signer(page).signIn(SocialProvider.google).ignore();
      await pumpEventQueue();
      return page.left.single;
    }

    test('answers the site itself and signs in on the way back', () async {
      final page = MemoryPage('https://site.test/');
      final google = await leaveForGoogle(page);
      expect(google.origin, 'https://accounts.google.com');
      expect(google.queryParameters['redirect_uri'], 'https://site.test/');
      expect(google.queryParameters['response_type'], 'id_token');
      expect(google.queryParameters['client_id'], googleClientId);
      expect(backend.requests, isEmpty);

      page.location = answer(google);
      final pending = signer(page).complete();
      expect(page.location.toString(), 'https://site.test/');
      final end = await pending;
      expect(end?.provider, SocialProvider.google);
      expect(end?.outcome, isA<SocialSignedIn>());
      expect(account.profile?.email, 'ana@gmail.com');
      expect(page.kept, isEmpty);
      final r = backend.to('/auth/sign-in/social').single;
      expect(r.headers['X-AmplifyGen3-Session'], '');
      expect(await store.read(), contains('sess-1'));
    });

    test('the answer outlives the waiting page of a second tab', () async {
      final page = MemoryPage('https://site.test/');
      page.location = answer(await leaveForGoogle(page));
      expect(noteSignInReturn(page), isTrue);
      expect(page.location.toString(), 'https://site.test/');
      page.location = Uri.parse('https://site.test/#/');
      expect((await signer(page).complete())?.outcome, isA<SocialSignedIn>());
      expect(account.isSignedIn, isTrue);
      expect(noteSignInReturn(page), isFalse);
    });

    test('an answer this tab did not ask for takes nothing over', () async {
      final landing = answer(
        await leaveForGoogle(MemoryPage('https://site.test/')),
      );
      expect(noteSignInReturn(MemoryPage(landing.toString())), isFalse);
      expect(noteSignInReturn(MemoryPage('https://site.test/')), isFalse);
    });

    test('an answer is used once, and only by the tab that asked', () async {
      final page = MemoryPage('https://site.test/');
      final landing = answer(await leaveForGoogle(page));
      final other = MemoryPage(landing.toString());
      expect(await signer(other).complete(), isNull);
      expect(other.location.toString(), 'https://site.test/');
      page.location = landing;
      expect((await signer(page).complete())?.outcome, isA<SocialSignedIn>());
      await account.signOut();
      page.location = landing;
      expect(await signer(page).complete(), isNull);
      expect(account.isSignedIn, isFalse);
    });

    test('another state, another nonce or a late answer do not', () async {
      final a = MemoryPage('https://site.test/');
      a.location = answer(await leaveForGoogle(a), state: 'x' * 43);
      expect(await signer(a).complete(), isNull);
      final b = MemoryPage('https://site.test/');
      b.location = answer(await leaveForGoogle(b), nonce: 'other');
      expect((await signer(b).complete())?.outcome, isA<SocialFailed>());
      final c = MemoryPage('https://site.test/');
      c.location = answer(await leaveForGoogle(c));
      final late = DateTime.now().add(const Duration(minutes: 16));
      expect(await signer(c, now: () => late).complete(), isNull);
      expect(account.isSignedIn, isFalse);
    });

    test('a refusal is a cancelled sign-in', () async {
      final page = MemoryPage('https://site.test/');
      page.location = answer(
        await leaveForGoogle(page),
        error: 'access_denied',
      );
      expect((await signer(page).complete())?.outcome, isA<SocialCancelled>());
      expect(backend.requests, isEmpty);
    });

    test('an address that has an account already says so', () async {
      final page = MemoryPage('https://site.test/');
      page.location = answer(await leaveForGoogle(page));
      backend.callbackError = 'account_not_linked';
      expect(
        (await signer(page).complete())?.outcome,
        isA<SocialFailed>().having(
          (f) => f.problem,
          'problem',
          AccountProblem.emailTaken,
        ),
      );
    });

    test('an answer never ends an Apple flow', () async {
      final page = MemoryPage('https://site.test/');
      await leave(page, SocialProvider.apple);
      final kept = jsonDecode(page.kept.values.single) as Map;
      page.location = Uri.parse(
        'https://site.test/#state=${kept['state']}&id_token=a.b.c',
      );
      expect(await signer(page).complete(), isNull);
      expect(account.isSignedIn, isFalse);
    });

    test('other fragments are left alone', () {
      for (final address in [
        'https://site.test/#hello',
        'https://site.test/#state=short&id_token=a.b.c',
        'https://site.test/#state=${'a' * 43}',
        'https://site.test/join/#state=${'a' * 43}&id_token=a.b.c',
        'https://site.test/#%ZZstate=${'a' * 43}&id_token=a.b.c',
      ]) {
        final Uri page;
        try {
          page = Uri.parse(address);
        } on FormatException {
          continue;
        }
        expect(parseGoogleLanding(page), isNull, reason: address);
      }
      expect(
        parseGoogleLanding(
          Uri.parse('https://site.test/#state=${'a' * 43}&id_token=nope'),
        )?.error,
        'incomplete',
      );
    });
  });

  group('an invitation link opened in the browser', () {
    final token = 'ab' * 32;

    test('is kept for the tab and leaves the address bar', () {
      final page = MemoryPage('https://site.test/join/#$token');
      expect(pendingInvite(page), token);
      expect(page.location.toString(), 'https://site.test/');
      expect(pendingInvite(page), token);
      clearInvite(page);
      expect(pendingInvite(page), isNull);
    });

    test('without the slash too', () {
      final page = MemoryPage('https://site.test/join#$token');
      expect(pendingInvite(page), token);
    });

    test('is nothing on another page or without a token', () {
      expect(pendingInvite(MemoryPage('https://site.test/#$token')), isNull);
      final page = MemoryPage('https://site.test/join/#hello');
      expect(pendingInvite(page), isNull);
      expect(page.location.toString(), 'https://site.test/');
    });
  });
}
