library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../platform/page_session.dart';
import 'cloud_account.dart';
import 'social_sign_in.dart';

const String _key = 'formea.signin';

Uri? _noted;

bool noteSignInReturn(PageSession page) {
  final at = page.location;
  if (parseGoogleLanding(at) == null && parseWebLanding(at) == null) {
    return false;
  }
  if (page.read(_key) == null) return false;
  _noted = at;
  page.replaceAddress(Uri(path: '/'));
  return true;
}

final class WebSocialSignIn implements SocialSigner {
  WebSocialSignIn({
    required this.account,
    required this.page,
    Random? random,
    DateTime Function()? now,
  }) : _random = random ?? Random.secure(),
       _now = now ?? DateTime.now;

  final CloudAccount account;

  final PageSession page;

  final Random _random;
  final DateTime Function() _now;

  static const Duration patience = Duration(minutes: 15);

  Future<http.Response?> _post(
    String path,
    Object body,
    Map<String, String> jar, {
    Map<String, String> extra = const {},
  }) async {
    try {
      return await account.httpClient
          .post(
            account.config.backend.resolve(path),
            headers: {...account.sessionHeaders(jar, json: true), ...extra},
            body: jsonEncode(body),
          )
          .timeout(SocialSignIn.timeout);
    } on Object {
      return null;
    }
  }

  @override
  Future<SocialOutcome> signIn(SocialProvider provider) async {
    try {
      if (provider == SocialProvider.google) return await _leaveForGoogle();
      final verifier = randomToken(_random);
      final state = randomToken(_random);
      final start = await _post(
        '/auth/sign-in/social',
        {
          'provider': provider.id,
          'callbackURL': webSignInLanding(
            account.config.site,
            state,
          ).toString(),
          'amplifygen3Resume': true,
        },
        const {},
        extra: {challengeHeader: pkceChallenge(verifier)},
      );
      if (start == null) return const SocialFailed(AccountProblem.network);
      if (start.statusCode != 200) {
        return SocialFailed(SocialSignIn.problemOf(start));
      }
      final to = SocialSignIn.providerPage(start.body, provider);
      if (to == null) return const SocialFailed(AccountProblem.unavailable);
      final flow = applySetSession(
        const {},
        start.headers[setSessionHeader],
        now: _now(),
      );
      return await _leave(to, provider, {
        'state': state,
        'verifier': verifier,
        'flow': flow,
      });
    } on Object {
      return const SocialFailed(AccountProblem.unavailable);
    }
  }

  Future<SocialOutcome> _leaveForGoogle() {
    final state = randomToken(_random);
    final nonce = randomToken(_random);
    return _leave(
      googleSignInPage(site: account.config.site, state: state, nonce: nonce),
      SocialProvider.google,
      {'state': state, 'verifier': nonce, 'flow': const <String, String>{}},
    );
  }

  Future<SocialOutcome> _leave(
    Uri to,
    SocialProvider provider,
    Map<String, Object?> flow,
  ) async {
    page.write(
      _key,
      jsonEncode({
        ...flow,
        'provider': provider.id,
        'at': _now().millisecondsSinceEpoch,
      }),
    );
    final back = page.restored.first;
    page.leaveTo(to);
    await back;
    page.write(_key, null);
    return const SocialCancelled();
  }

  Future<WebSignInEnd?> complete() {
    final at = _noted ?? page.location;
    _noted = null;
    final google = parseGoogleLanding(at);
    final landing = google == null ? parseWebLanding(at) : null;
    final state = google?.state ?? landing?.state;
    if (state == null) return Future.value();
    page.replaceAddress(Uri(path: '/'));
    final kept = _takeFlow();
    if (kept == null || kept.state != state) return Future.value();
    if ((kept.provider == SocialProvider.google) != (google != null)) {
      return Future.value();
    }
    final trade = google != null
        ? _tradeGoogle(google, kept)
        : _trade(landing!, kept);
    return trade
        .then<WebSignInEnd?>(
          (outcome) => (provider: kept.provider, outcome: outcome),
        )
        .catchError(
          (Object _) => (
            provider: kept.provider,
            outcome: const SocialFailed(AccountProblem.unavailable),
          ),
        );
  }

  Future<SocialOutcome> _trade(WebLanding landing, _Flow kept) async {
    final http.Response? r;
    if (landing.resume case final handle?) {
      r = await _post('/auth/token-mode/resume', {'handle': handle}, kept.flow);
    } else if (landing.code case final code?) {
      r = await _post('/auth/token-mode/exchange', {
        'code': code,
        'verifier': kept.verifier,
      }, const {});
    } else {
      return _ofError(landing.error!);
    }
    return _adopt(r, kept.flow);
  }

  Future<SocialOutcome> _tradeGoogle(GoogleLanding landing, _Flow kept) async {
    final token = landing.idToken;
    if (token == null) return _ofError(landing.error!);
    final r = await _post(
      '/auth/sign-in/social',
      {
        'provider': SocialProvider.google.id,
        'idToken': {'token': token, 'nonce': kept.verifier},
        'callbackURL': webSignInLanding(
          account.config.site,
          kept.state,
        ).toString(),
      },
      const {},
      extra: {challengeHeader: pkceChallenge(randomToken(_random))},
    );
    return _adopt(r, const {});
  }

  Future<SocialOutcome> _adopt(
    http.Response? r,
    Map<String, String> flow,
  ) async {
    if (r == null) return const SocialFailed(AccountProblem.network);
    if (r.statusCode != 200) return SocialFailed(SocialSignIn.problemOf(r));
    if (SocialSignIn.redirectError(r.body) case final error?) {
      return _ofError(error);
    }
    final jar = Map.of(
      applySetSession(flow, r.headers[setSessionHeader], now: _now()),
    )..removeWhere((k, _) => k.endsWith('.state'));
    if (!hasSessionCookie(jar)) {
      return const SocialFailed(AccountProblem.unavailable);
    }
    final http.Response who;
    try {
      who = await account.httpClient
          .get(
            account.config.backend.resolve('/auth/get-session'),
            headers: account.sessionHeaders(jar),
          )
          .timeout(SocialSignIn.timeout);
    } on Object {
      return const SocialFailed(AccountProblem.network);
    }
    if (who.statusCode != 200) {
      return SocialFailed(SocialSignIn.problemOf(who));
    }
    final next = account.cookiesAfter(jar, who);
    final profile = SocialSignIn.profileOf(who.body);
    if (profile == null || !hasSessionCookie(next)) {
      return const SocialFailed(AccountProblem.unavailable);
    }
    await account.adoptSession(next, profile);
    return const SocialSignedIn();
  }

  static SocialOutcome _ofError(String error) {
    final problem = problemOfOAuthError(error);
    return problem == null ? const SocialCancelled() : SocialFailed(problem);
  }

  _Flow? _takeFlow() {
    final raw = page.read(_key);
    if (raw == null) return null;
    page.write(_key, null);
    try {
      if (jsonDecode(raw) case {
        'state': final String state,
        'verifier': final String verifier,
        'flow': final Map<String, Object?> flow,
        'provider': final String providerId,
        'at': final int at,
      }) {
        final provider = SocialProvider.values
            .where((p) => p.id == providerId)
            .firstOrNull;
        if (provider == null) return null;
        final age = _now().millisecondsSinceEpoch - at;
        if (age < 0 || age > patience.inMilliseconds) return null;
        return (
          state: state,
          verifier: verifier,
          provider: provider,
          flow: {
            for (final e in flow.entries)
              if (e.value case final String v) e.key: v,
          },
        );
      }
    } on FormatException {}
    return null;
  }
}

typedef WebSignInEnd = ({SocialProvider provider, SocialOutcome outcome});

typedef _Flow = ({
  String state,
  String verifier,
  SocialProvider provider,
  Map<String, String> flow,
});
