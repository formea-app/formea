import 'dart:convert';

import 'package:board_app/feedback/feedback_client.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_cloud.dart';

void main() {
  late FakeCloud cloud;
  setUp(() => cloud = FakeCloud());

  test('signed out: the five fields, no token and nothing else', () async {
    final client = FeedbackClient(cloud.account(), appVersion: '1.2.0+34');
    final problem = await client.send(
      kind: FeedbackKind.idea,
      text: 'Dark paper, please.',
      locale: 'es-CO',
      platform: 'ios',
    );
    expect(problem, isNull);
    final sent = cloud.to('/api/feedback').single;
    expect(sent.method, 'POST');
    expect(sent.url.toString(), 'https://site.test/api/feedback');
    expect(
      sent.headers.keys.map((k) => k.toLowerCase()),
      isNot(contains('authorization')),
    );
    expect(
      sent.headers.keys.map((k) => k.toLowerCase()),
      isNot(contains('cookie')),
    );
    expect(jsonDecode(sent.body), {
      'kind': 'idea',
      'body': 'Dark paper, please.',
      'app_version': '1.2.0+34',
      'platform': 'ios',
      'locale': 'es-CO',
    });
  });

  test('signed in: the token goes with it', () async {
    final account = cloud.account();
    await account.signUp(
      name: 'Ana',
      email: 'ana@example.com',
      password: 'long enough password',
    );
    final problem = await FeedbackClient(
      account,
    ).send(kind: FeedbackKind.bug, text: 'It crashed', locale: 'en');
    expect(problem, isNull);
    final sent = cloud.to('/api/feedback').single;
    expect(cloud.userOf(_bearer(sent.headers)), 'u1');
  });

  test('a session the site refuses is sent without the account', () async {
    final account = cloud.account();
    await account.signUp(
      name: 'Ana',
      email: 'ana@example.com',
      password: 'long enough password',
    );
    cloud.rejectNextSiteCalls = 2;
    final problem = await FeedbackClient(
      account,
    ).send(kind: FeedbackKind.bug, text: 'It crashed', locale: 'en');
    expect(problem, isNull);
    final calls = cloud.to('/api/feedback');
    expect(calls, hasLength(3));
    expect(_bearer(calls.last.headers), isNull);
  });

  test('every answer has its problem', () async {
    expect(FeedbackClient.problemOf(201), isNull);
    expect(FeedbackClient.problemOf(400), FeedbackProblem.badText);
    expect(FeedbackClient.problemOf(413), FeedbackProblem.badText);
    expect(FeedbackClient.problemOf(429), FeedbackProblem.slowDown);
    expect(FeedbackClient.problemOf(503), FeedbackProblem.unavailable);
    expect(FeedbackClient.problemOf(500), FeedbackProblem.unavailable);

    final client = FeedbackClient(cloud.account());
    cloud.feedbackAnswer = (429, {'error': 'slow_down'});
    expect(
      await client.send(kind: FeedbackKind.bug, text: 'x', locale: 'en'),
      FeedbackProblem.slowDown,
    );
    cloud.offline = true;
    expect(
      await client.send(kind: FeedbackKind.bug, text: 'x', locale: 'en'),
      FeedbackProblem.network,
    );
  });

  test(
    'empty or too long text is never sent; length counts code points',
    () async {
      final client = FeedbackClient(cloud.account());
      for (final text in ['', '   \n ', 'x' * 2001, '😀' * 2001]) {
        expect(
          await client.send(kind: FeedbackKind.bug, text: text, locale: 'en'),
          FeedbackProblem.badText,
        );
      }
      expect(cloud.to('/api/feedback'), isEmpty);
      expect(FeedbackClient.canSend('😀' * 2000), isTrue);
    },
  );

  test('a version or a language the server would refuse is replaced', () {
    final body = FeedbackClient(cloud.account(), appVersion: 'v 1 <x>').bodyOf(
      kind: FeedbackKind.other,
      text: 'hi',
      platform: 'linux',
      locale: 'not a locale',
    );
    expect(body['app_version'], 'dev');
    expect(body['locale'], 'und');
  });
}

String? _bearer(Map<String, String> headers) {
  for (final e in headers.entries) {
    if (e.key.toLowerCase() == 'authorization') {
      return RegExp(r'^Bearer (.+)$').firstMatch(e.value)?.group(1);
    }
  }
  return null;
}
