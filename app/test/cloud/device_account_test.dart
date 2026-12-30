import 'dart:convert';
import 'dart:math';

import 'package:board_app/cloud/cloud_account.dart';
import 'package:board_app/cloud/credential_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_cloud.dart';

final RegExp _deviceEmail = RegExp(
  r'^d-[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}'
  r'@device\.formea\.io$',
);

void main() {
  late FakeCloud server;
  late MemoryCredentialStore store;
  late CloudAccount account;

  setUp(() async {
    server = FakeCloud();
    store = MemoryCredentialStore();
    account = server.account(store);
    await account.restore();
  });

  test('credentials: a UUID v4 address and a long random password', () {
    final a = newDeviceCredentials(Random(1));
    final b = newDeviceCredentials(Random(2));
    expect(a.email, matches(_deviceEmail));
    expect(a.password.length, devicePasswordLength);
    expect(devicePasswordLength, greaterThanOrEqualTo(32));
    expect(devicePasswordLength, lessThanOrEqualTo(maxPasswordLength));
    expect(a.email, isNot(b.email));
    expect(a.password, isNot(b.password));
  });

  test('made once, even when asked twice at the same time', () async {
    final answers = await Future.wait([
      account.ensureDeviceAccount(),
      account.ensureDeviceAccount(),
    ]);
    expect(answers, [null, null]);
    expect(server.to('/auth/sign-up/email'), hasLength(1));
    expect(account.isSignedIn, isTrue);
    expect(account.isDeviceAccount, isTrue);
    final email = server.accounts.keys.single;
    expect(email, matches(_deviceEmail));
    expect(server.accounts[email]!.password.length, devicePasswordLength);
    expect(account.profile!.id, server.ids[email]);
    expect(await account.ensureDeviceAccount(), isNull);
    expect(server.requests, hasLength(1));
  });

  test('reused after a restart, with no request', () async {
    await account.ensureDeviceAccount();
    final id = account.profile!.id;
    final again = server.account(store);
    await again.restore();
    expect(again.isSignedIn, isTrue);
    expect(again.isDeviceAccount, isTrue);
    final before = server.requests.length;
    expect(await again.ensureDeviceAccount(), isNull);
    expect(server.requests.length, before);
    expect(again.profile!.id, id);
  });

  test('its ended session is renewed with its own credentials', () async {
    await account.ensureDeviceAccount();
    final id = account.profile!.id;
    server.sessions.clear();
    final token = await account.token(fresh: true);
    expect(server.tokens, contains(token));
    expect(server.to('/auth/sign-up/email'), hasLength(1));
    expect(server.to('/auth/sign-in/email'), hasLength(1));
    expect(account.isDeviceAccount, isTrue);
    expect(account.profile!.id, id);
  });

  test('no connection: a problem, no exception, and it works later', () async {
    server.offline = true;
    expect(await account.ensureDeviceAccount(), AccountProblem.network);
    expect(account.isSignedIn, isFalse);
    expect(store.value, isNull);
    server.offline = false;
    expect(await account.ensureDeviceAccount(), isNull);
    expect(account.isDeviceAccount, isTrue);
  });

  test('a real account whose session ended is asked to sign in, and no '
      'device account is made over it', () async {
    await account.signUp(
      name: 'Ana',
      email: 'ana@example.com',
      password: 'long enough password',
    );
    server.sessions.clear();
    await expectLater(
      account.token(fresh: true),
      throwsA(isA<CloudException>()),
    );
    expect(account.needsSignInAgain, isTrue);
    expect(await account.ensureDeviceAccount(), AccountProblem.signedOut);
    expect(server.to('/auth/sign-up/email'), hasLength(1));
    await account.signIn(
      email: 'ana@example.com',
      password: 'long enough password',
    );
    expect(account.needsSignInAgain, isFalse);
  });

  test('a real account switched to keeps the device account aside', () async {
    await account.ensureDeviceAccount();
    final device = account.profile!.id;
    await account.signUp(
      name: 'Ana',
      email: 'ana@example.com',
      password: 'long enough password',
    );
    expect(account.isDeviceAccount, isFalse);
    expect(account.profile!.email, 'ana@example.com');
    await account.signOut();
    expect(account.needsSignInAgain, isFalse);
    expect(await account.ensureDeviceAccount(), isNull);
    expect(account.profile!.id, device);
    expect(server.to('/auth/sign-up/email'), hasLength(2));
  });

  test('deleting the device account forgets it for good', () async {
    await account.ensureDeviceAccount();
    final first = account.profile!.id;
    expect(await account.deleteAccount(), isNull);
    expect(server.deleted, isTrue);
    expect(account.isSignedIn, isFalse);
    expect(store.value, isNull);
    expect(await account.ensureDeviceAccount(), isNull);
    expect(account.profile!.id, isNot(first));
  });

  test('its password only ever goes to the sign-in endpoints', () async {
    await account.ensureDeviceAccount();
    server.sessions.clear();
    await account.token(fresh: true);
    await account.userId();
    final password = server.accounts.values.single.password;
    for (final r in server.requests) {
      if (r.url.path.startsWith('/auth/sign-')) continue;
      expect(r.body, isNot(contains(password)));
      expect(r.headers.values.join(), isNot(contains(password)));
    }
    expect(
      jsonDecode(store.value!),
      containsPair('device', isA<Map<String, Object?>>()),
    );
  });
}
