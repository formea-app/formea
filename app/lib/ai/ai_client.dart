library;

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../cloud/cloud_account.dart';
import '../sync/cloud_api.dart';

enum AiKind { create, organize, complete, shape }

enum AiProblem {
  signedOut,

  needsPlus,

  limitReached,

  declined,

  incomplete,

  tooLarge,

  slowDown,

  busy,

  unavailable,

  network,

  badAnswer,
}

sealed class AiOutcome {
  const AiOutcome();
}

final class AiAnswer extends AiOutcome {
  const AiAnswer({this.data, this.text, this.remaining});

  final Object? data;

  final String? text;

  final int? remaining;
}

final class AiFailed extends AiOutcome {
  const AiFailed(this.problem, {this.remaining});

  final AiProblem problem;

  final int? remaining;
}

final class AiCancelled extends AiOutcome {
  const AiCancelled();
}

final class AiCancel {
  final Completer<void> _done = Completer<void>();

  bool get isCancelled => _done.isCompleted;

  Future<void> get whenCancelled => _done.future;

  void cancel() {
    if (!_done.isCompleted) _done.complete();
  }
}

final class AiClient {
  const AiClient(this.account);

  final CloudAccount account;

  static const int maxPromptChars = 24000;

  static const Duration timeout = Duration(seconds: 120);

  Future<int?> actionsLeft() async {
    if (!account.isSignedIn) return null;
    try {
      final a = await CloudApi(account).rpc('ai_allowance', const {});
      final allowance = a.map['allowance'], used = a.map['used'];
      if (a.status != 200 || a.map['plan'] != 'plus') return null;
      if (allowance is! num || used is! num) return null;
      return math.max(0, (allowance - used).toInt());
    } on CloudException {
      return null;
    }
  }

  Future<AiOutcome> run(AiKind kind, String prompt, {AiCancel? cancel}) async {
    if (prompt.trim().isEmpty) return const AiFailed(AiProblem.badAnswer);
    if (prompt.length > maxPromptChars) {
      return const AiFailed(AiProblem.tooLarge);
    }
    final abort = cancel ?? AiCancel();
    final call = _call(kind, prompt, abort);
    return Future.any<AiOutcome>([
      call,
      abort.whenCancelled.then((_) => const AiCancelled()),
    ]);
  }

  Future<AiOutcome> _call(AiKind kind, String prompt, AiCancel abort) async {
    final http.Response r;
    try {
      r = await account.authorizedSend(
        (bearer) =>
            http.AbortableRequest(
                'POST',
                account.config.site.resolve('/api/ai'),
                abortTrigger: abort.whenCancelled,
              )
              ..headers.addAll(account.siteHeaders(bearer))
              ..body = jsonEncode({
                'kind': kind.name,
                'prompt': prompt,
                'draws': true,
              }),
        timeout: timeout,
      );
    } on CloudException catch (e) {
      if (abort.isCancelled) return const AiCancelled();
      return AiFailed(switch (e.problem) {
        AccountProblem.signedOut => AiProblem.signedOut,
        AccountProblem.network => AiProblem.network,
        _ => AiProblem.unavailable,
      });
    }
    return outcomeOf(kind, r.statusCode, r.body);
  }

  static AiOutcome outcomeOf(AiKind kind, int status, String body) {
    Object? json;
    try {
      json = jsonDecode(body);
    } on FormatException {
      json = null;
    }
    final map = json is Map<String, Object?> ? json : const <String, Object?>{};
    final remaining = switch (map['remaining']) {
      final num n => n.toInt(),
      _ => null,
    };
    final error = map['error'] is String ? map['error']! as String : '';
    if (status == 200) {
      if (kind == AiKind.complete) {
        final text = map['text'];
        return text is String && text.trim().isNotEmpty
            ? AiAnswer(text: text, remaining: remaining)
            : AiFailed(AiProblem.badAnswer, remaining: remaining);
      }
      final data = map['data'];
      return data is Map<String, Object?>
          ? AiAnswer(data: data, remaining: remaining)
          : AiFailed(AiProblem.badAnswer, remaining: remaining);
    }
    final problem = switch (status) {
      401 => AiProblem.signedOut,
      402 when error == 'limit_reached' => AiProblem.limitReached,
      402 => AiProblem.needsPlus,
      413 => AiProblem.tooLarge,
      422 => AiProblem.declined,
      429 => AiProblem.slowDown,
      502 => AiProblem.incomplete,
      503 when error == 'busy' || error == 'paused' => AiProblem.busy,
      _ => AiProblem.unavailable,
    };
    return AiFailed(problem, remaining: remaining);
  }
}
