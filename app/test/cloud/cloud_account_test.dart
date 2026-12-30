import 'dart:convert';

import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/cloud/credential_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../support/fake_cloud.dart';

void main() {
  late FakeCloud server;
  late MemoryCredentialStore store;
  late CloudAccount account;

  setUp(() {
    server = FakeCloud();
    store = MemoryCredentialStore();
    account = server.account(store);
  });

  Future<void> signUp() async {
    expect(
      await account.signUp(
        name: 'Ana',
        email: 'ana@example.com',
        password: 'long enough',
      ),
      isNull,
    );
  }

  test('signing up keeps the cookies in the store and the profile', () async {
    await signUp();
    expect(account.isSignedIn, isTrue);
    expect(account.profile!.name, 'Ana');
    expect(account.profile!.email, 'ana@example.com');
    final kept = jsonDecode(store.value!) as Map<String, Object?>;
    expect((kept['cookies']! as Map).keys, {'session', 'session_data'});
    final r = server.to('/auth/sign-up/email').single;
    expect(r.headers['apikey'], 'publishable-key');
    expect(r.headers['Origin'], 'https://backend.test');
  });

  test('a new launch restores the session from the store', () async {
    await signUp();
    final again = server.account(store);
    expect(again.isSignedIn, isFalse);
    await again.restore();
    expect(again.isSignedIn, isTrue);
    expect(await again.token(), startsWith('token-'));
  });

  test('wrong password, taken e-mail and no network are told apart', () async {
    await signUp();
    await account.signOut();
    expect(
      await account.signIn(email: 'ana@example.com', password: 'wrong one!'),
      AccountProblem.badCredentials,
    );
    expect(
      await account.signUp(
        name: 'Ana',
        email: 'ana@example.com',
        password: 'long enough',
      ),
      AccountProblem.emailTaken,
    );
    final offline = CloudAccount(
      config: fakeCloudConfig,
      store: MemoryCredentialStore(),
      client: _ThrowingClient(),
    );
    expect(
      await offline.signIn(email: 'a@b.co', password: 'whatever12'),
      AccountProblem.network,
    );
    expect(account.isSignedIn, isFalse);
  });

  test('a token is reused, and a 401 fetches one fresh token and retries '
      'once', () async {
    await signUp();
    final first = await account.token();
    expect(await account.token(), first);
    expect(server.to('/auth/token'), hasLength(1));

    server.rejectNextSiteCalls = 1;
    final r = await account.authorizedSend(
      (bearer) => http.Request('POST', fakeCloudConfig.site.resolve('/api/ai'))
        ..headers.addAll(account.siteHeaders(bearer))
        ..body = '{"kind":"complete","prompt":"x"}',
    );
    expect(r.statusCode, 200);
    final ai = server.to('/api/ai');
    expect(ai, hasLength(2));
    expect(ai[0].headers['Authorization'], 'Bearer $first');
    expect(ai[1].headers['Authorization'], isNot('Bearer $first'));
    expect(server.to('/auth/token'), hasLength(2));
  });

  test('a second 401 is handed back, never a loop', () async {
    await signUp();
    server.rejectNextSiteCalls = 5;
    final r = await account.authorizedSend(
      (bearer) =>
          http.Request('POST', fakeCloudConfig.site.resolve('/api/ai'))
            ..headers.addAll(account.siteHeaders(bearer)),
    );
    expect(r.statusCode, 401);
    expect(server.to('/api/ai'), hasLength(2));
  });

  test('a session the server ended signs the person out here', () async {
    await signUp();
    server.sessions.clear();
    await expectLater(
      account.token(),
      throwsA(
        isA<CloudException>().having(
          (e) => e.problem,
          'problem',
          AccountProblem.signedOut,
        ),
      ),
    );
    expect(account.isSignedIn, isFalse);
    expect(jsonDecode(store.value!), {'ended': true});
    expect(account.needsSignInAgain, isTrue);
  });

  test('signing out clears the store, on the server too', () async {
    await signUp();
    await account.signOut();
    expect(account.isSignedIn, isFalse);
    expect(store.value, isNull);
    expect(server.sessions, isEmpty);
    expect(
      server.to('/auth/sign-out').single.headers['Cookie'],
      contains('session='),
    );
  });

  test('signing out works offline', () async {
    final offline = CloudAccount(
      config: fakeCloudConfig,
      store: MemoryCredentialStore(
        jsonEncode({
          'cookies': {'session': 'x'},
          'name': 'Ana',
          'email': 'ana@example.com',
        }),
      ),
      client: _ThrowingClient(),
    );
    await offline.restore();
    expect(offline.isSignedIn, isTrue);
    await offline.signOut();
    expect(offline.isSignedIn, isFalse);
  });

  test(
    'deleting sends the exact confirmation and forgets the session',
    () async {
      await signUp();
      expect(await account.deleteAccount(), isNull);
      expect(server.deleted, isTrue);
      final r = server.to('/api/account/delete').single;
      expect(r.body, '{"confirm":"DELETE MY ACCOUNT"}');
      expect(r.headers['Authorization'], startsWith('Bearer token-'));
      expect(account.isSignedIn, isFalse);
      expect(store.value, isNull);
    },
  );

  test('no request ever carries the password after signing in', () async {
    await signUp();
    await account.token();
    await account.deleteAccount();
    for (final r in server.requests.skip(1)) {
      expect(r.body, isNot(contains('long enough')));
    }
  });
}

final class _ThrowingClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      Future.error(http.ClientException('offline'));
}
