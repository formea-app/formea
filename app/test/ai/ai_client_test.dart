import 'dart:async';
import 'dart:convert';

import 'package:board_app/ai/ai_client.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_cloud.dart';

void main() {
  AiOutcome outcome(int status, Object body) =>
      AiClient.outcomeOf(AiKind.create, status, jsonEncode(body));

  test('a 200 is an answer with the remaining count', () {
    final o = outcome(200, {
      'data': {
        'nodes': [
          {'id': 'a', 'label': 'A'},
        ],
      },
      'remaining': 7,
    });
    expect(o, isA<AiAnswer>());
    expect((o as AiAnswer).remaining, 7);
    expect(o.data, isA<Map<String, Object?>>());
  });

  test('every refusal of the server has its own problem', () {
    AiProblem? p(int status, [Object body = const {}]) =>
        switch (outcome(status, body)) {
          AiFailed(:final problem) => problem,
          _ => null,
        };
    expect(p(401), AiProblem.signedOut);
    expect(p(402, {'error': 'needs_plus'}), AiProblem.needsPlus);
    expect(p(402, {'error': 'limit_reached'}), AiProblem.limitReached);
    expect(p(413), AiProblem.tooLarge);
    expect(p(422, {'error': 'declined'}), AiProblem.declined);
    expect(p(429), AiProblem.slowDown);
    expect(p(502, {'error': 'incomplete'}), AiProblem.incomplete);
    expect(p(503, {'error': 'busy'}), AiProblem.busy);
    expect(p(503, {'error': 'paused'}), AiProblem.busy);
    expect(p(503, {'error': 'unavailable'}), AiProblem.unavailable);
    expect(
      AiClient.outcomeOf(AiKind.create, 200, 'not json'),
      isA<AiFailed>().having((f) => f.problem, 'problem', AiProblem.badAnswer),
    );
  });

  test('an empty or oversized prompt is never sent', () async {
    final cloud = FakeCloud();
    final account = cloud.account();
    await account.signUp(
      name: 'Ana',
      email: 'ana@example.com',
      password: 'long enough password',
    );
    final ai = AiClient(account);
    final before = cloud.requests.length;
    expect(
      await ai.run(AiKind.create, '   '),
      isA<AiFailed>().having((f) => f.problem, 'p', AiProblem.badAnswer),
    );
    expect(
      await ai.run(AiKind.create, 'x' * (AiClient.maxPromptChars + 1)),
      isA<AiFailed>().having((f) => f.problem, 'p', AiProblem.tooLarge),
    );
    expect(cloud.requests.length, before);
  });

  test('the request carries the kind and the prompt, with the token', () async {
    final cloud = FakeCloud();
    final account = cloud.account();
    await account.signUp(
      name: 'Ana',
      email: 'ana@example.com',
      password: 'long enough password',
    );
    cloud.aiAnswer = (200, {'text': 'more', 'remaining': 3});
    final o = await AiClient(account).run(AiKind.complete, 'Once upon');
    expect(o, isA<AiAnswer>().having((a) => a.text, 'text', 'more'));
    final sent = cloud.requests.lastWhere((r) => r.url.path == '/api/ai');
    expect(jsonDecode(sent.body), {
      'kind': 'complete',
      'prompt': 'Once upon',
      'draws': true,
    });
    expect(sent.headers['Authorization'], startsWith('Bearer '));
  });

  test('Cancel ends the wait at once', () async {
    final cloud = FakeCloud();
    final account = cloud.account();
    await account.signUp(
      name: 'Ana',
      email: 'ana@example.com',
      password: 'long enough password',
    );
    final hold = Completer<void>();
    cloud.aiHold = hold.future;
    final cancel = AiCancel();
    final pending = AiClient(
      account,
    ).run(AiKind.create, 'a flow chart', cancel: cancel);
    await Future<void>.delayed(Duration.zero);
    cancel.cancel();
    expect(await pending, isA<AiCancelled>());
    hold.complete();
  });

  test('the actions left are asked without spending one', () async {
    final cloud = FakeCloud();
    final account = cloud.account();
    final ai = AiClient(account);
    expect(await ai.actionsLeft(), isNull, reason: 'signed out');
    await account.signUp(
      name: 'Ana',
      email: 'ana@example.com',
      password: 'long enough password',
    );
    cloud.serverPlan = 'free';
    expect(await ai.actionsLeft(), isNull, reason: 'no plan, no allowance');
    cloud.serverPlan = 'plus';
    expect(await ai.actionsLeft(), 100);
    expect(cloud.requests.where((r) => r.url.path == '/api/ai'), isEmpty);
    cloud.offline = true;
    expect(await ai.actionsLeft(), isNull, reason: 'no answer');
  });
}
