library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'cloud_account.dart';
import 'session_cookies.dart';
import 'social_protocol.dart';

export 'social_protocol.dart';

final class SocialSignIn implements SocialSigner {
  SocialSignIn({
    required this.account,
    required this.platform,
    Random? random,
    DateTime Function()? now,
  }) : _random = random ?? Random.secure(),
       _now = now ?? DateTime.now;

  final CloudAccount account;

  final SocialSignInPlatform platform;

  final Random _random;
  final DateTime Function() _now;
  Future<SocialOutcome>? _flight;

  static const Duration timeout = Duration(seconds: 20);

  @override
  Future<SocialOutcome> signIn(SocialProvider provider) =>
      _flight ??= _signIn(provider).whenComplete(() => _flight = null);

  Future<SocialOutcome> _signIn(SocialProvider provider) async {
    try {
      if (provider == SocialProvider.apple && platform.hasNativeApple) {
        return await _nativeApple();
      }
      return await _browser(provider);
    } on Object {
      return const SocialFailed(AccountProblem.unavailable);
    }
  }

  Map<String, String> get _headers => {
    'apikey': account.config.publishableKey,
    'Origin': account.config.backendOrigin,
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  Future<http.Response?> _post(
    String path,
    Object body, {
    Map<String, String> extra = const {},
  }) async {
    try {
      return await account.httpClient
          .post(
            account.config.backend.resolve(path),
            headers: {..._headers, ...extra},
            body: jsonEncode(body),
          )
          .timeout(timeout);
    } on Object {
      return null;
    }
  }

  Future<SocialOutcome> _nativeApple() async {
    final nonce = sha256.convert(utf8.encode(randomToken(_random))).toString();
    final AppleIdCredential? credential;
    try {
      credential = await platform.appleCredential(hashedNonce: nonce);
    } on Object {
      return const SocialFailed(AccountProblem.unavailable);
    }
    if (credential == null) return const SocialCancelled();
    final first = credential.givenName?.trim() ?? '';
    final last = credential.familyName?.trim() ?? '';
    final r = await _post('/auth/sign-in/social', {
      'provider': SocialProvider.apple.id,
      'idToken': {
        'token': credential.identityToken,
        'nonce': nonce,
        if (first.isNotEmpty || last.isNotEmpty)
          'user': {
            'name': {'firstName': first, 'lastName': last},
          },
      },
    });
    if (r == null) return const SocialFailed(AccountProblem.network);
    if (r.statusCode != 200) return SocialFailed(problemOf(r));
    final cookies = applySetCookie(
      const {},
      r.headers['set-cookie'],
      now: _now(),
    );
    if (!hasSessionCookie(cookies)) {
      return const SocialFailed(AccountProblem.unavailable);
    }
    final fallback = [first, last].where((s) => s.isNotEmpty).join(' ');
    final profile = profileOf(r.body, fallbackName: fallback);
    if (profile == null) return const SocialFailed(AccountProblem.unavailable);
    await account.adoptSession(cookies, profile);
    return const SocialSignedIn();
  }

  Future<SocialOutcome> _browser(SocialProvider provider) async {
    final verifier = randomToken(_random);
    final state = randomToken(_random);
    final start = await _post(
      '/auth/sign-in/social',
      {
        'provider': provider.id,
        'callbackURL': signInLanding(account.config.site, state).toString(),
        'amplifygen3Resume': true,
      },
      extra: {sessionHeader: '', challengeHeader: pkceChallenge(verifier)},
    );
    if (start == null) return const SocialFailed(AccountProblem.network);
    if (start.statusCode != 200) return SocialFailed(problemOf(start));
    final page = providerPage(start.body, provider);
    if (page == null) return const SocialFailed(AccountProblem.unavailable);
    final flow = applySetSession(
      const {},
      start.headers[setSessionHeader],
      now: _now(),
    );
    final Uri? back;
    try {
      back = await platform.openWebSignIn(
        page,
        callbackScheme: appSignInScheme,
      );
    } on Object {
      return const SocialFailed(AccountProblem.unavailable);
    }
    if (back == null) return const SocialCancelled();
    final answer = parseAppCallback(back, state);
    if (answer == null) return const SocialFailed(AccountProblem.unavailable);
    final http.Response? r;
    if (answer.resume case final handle?) {
      r = await _post(
        '/auth/token-mode/resume',
        {'handle': handle},
        extra: {sessionHeader: cookieHeader(flow) ?? ''},
      );
    } else if (answer.code case final code?) {
      r = await _post(
        '/auth/token-mode/exchange',
        {'code': code, 'verifier': verifier},
        extra: {sessionHeader: ''},
      );
    } else {
      final problem = problemOfOAuthError(answer.error!);
      return problem == null ? const SocialCancelled() : SocialFailed(problem);
    }
    if (r == null) return const SocialFailed(AccountProblem.network);
    if (r.statusCode != 200) return SocialFailed(problemOf(r));
    if (redirectError(r.body) case final error?) {
      final problem = problemOfOAuthError(error);
      return problem == null ? const SocialCancelled() : SocialFailed(problem);
    }
    final jar = Map.of(
      applySetSession(flow, r.headers[setSessionHeader], now: _now()),
    )..removeWhere((k, _) => k.endsWith('.state'));
    if (!hasSessionCookie(jar)) {
      return const SocialFailed(AccountProblem.unavailable);
    }
    return _finish(jar);
  }

  Future<SocialOutcome> _finish(Map<String, String> jar) async {
    final http.Response r;
    try {
      r = await account.httpClient
          .get(
            account.config.backend.resolve('/auth/get-session'),
            headers: {
              'apikey': account.config.publishableKey,
              'Origin': account.config.backendOrigin,
              'Accept': 'application/json',
              'Cookie': ?cookieHeader(jar),
            },
          )
          .timeout(timeout);
    } on Object {
      return const SocialFailed(AccountProblem.network);
    }
    if (r.statusCode != 200) return SocialFailed(problemOf(r));
    final next = applySetCookie(jar, r.headers['set-cookie'], now: _now());
    final profile = profileOf(r.body);
    if (profile == null || !hasSessionCookie(next)) {
      return const SocialFailed(AccountProblem.unavailable);
    }
    await account.adoptSession(next, profile);
    return const SocialSignedIn();
  }

  static Uri? providerPage(String body, SocialProvider provider) {
    try {
      if (jsonDecode(body) case {'url': final String url}) {
        final u = Uri.tryParse(url);
        if (u != null &&
            u.scheme == 'https' &&
            (providerHosts[provider]?.contains(u.host) ?? false)) {
          return u;
        }
      }
    } on FormatException {}
    return null;
  }

  static String? redirectError(String body) {
    try {
      if (jsonDecode(body) case {'redirectTo': final String to}) {
        final error = Uri.tryParse(to)?.queryParameters['error'];
        return error == null || error.isEmpty ? null : error;
      }
    } on FormatException {}
    return null;
  }

  static AccountProfile? profileOf(String body, {String fallbackName = ''}) {
    try {
      if (jsonDecode(body) case {'user': final Map<String, Object?> user}) {
        final id = user['id'], email = user['email'], name = user['name'];
        if (id is String && id.isNotEmpty && email is String) {
          return AccountProfile(
            name: name is String && name.trim().isNotEmpty
                ? name.trim()
                : fallbackName,
            email: email,
            id: id,
          );
        }
      }
    } on FormatException {}
    return null;
  }

  static AccountProblem problemOf(http.Response r) {
    var code = '';
    var message = '';
    try {
      if (jsonDecode(r.body) case final Map<String, Object?> m) {
        if (m['code'] case final String c) code = c;
        if (m['message'] case final String s) message = s;
      }
    } on FormatException {}
    if ('$code $message'.toLowerCase().contains('link')) {
      return AccountProblem.emailTaken;
    }
    return switch (r.statusCode) {
      429 => AccountProblem.slowDown,
      _ => AccountProblem.unavailable,
    };
  }
}
