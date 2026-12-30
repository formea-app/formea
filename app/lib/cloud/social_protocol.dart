library;

import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import 'cloud_account.dart';
import 'cloud_config.dart';
export 'session_cookies.dart'
    show applySetSession, sessionHeader, setSessionHeader;

enum SocialProvider {
  apple,

  google;

  String get id => name;
}

List<SocialProvider> socialProvidersFor(TargetPlatform platform) =>
    switch (platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => const [
        SocialProvider.apple,
        SocialProvider.google,
      ],
      TargetPlatform.android => const [
        SocialProvider.google,
        SocialProvider.apple,
      ],
      _ => const [],
    };

sealed class SocialOutcome {
  const SocialOutcome();
}

final class SocialSignedIn extends SocialOutcome {
  const SocialSignedIn();
}

final class SocialCancelled extends SocialOutcome {
  const SocialCancelled();
}

final class SocialFailed extends SocialOutcome {
  const SocialFailed(this.problem);

  final AccountProblem problem;
}

abstract interface class SocialSigner {
  Future<SocialOutcome> signIn(SocialProvider provider);
}

typedef AppleIdCredential = ({
  String identityToken,
  String? givenName,
  String? familyName,
});

abstract interface class SocialSignInPlatform {
  bool get hasNativeApple;

  Future<AppleIdCredential?> appleCredential({required String hashedNonce});

  Future<Uri?> openWebSignIn(Uri url, {required String callbackScheme});
}

const String appSignInScheme = 'formea';

const String appSignInHost = 'signin';

const String appSignInPath = '/app/signin';

const Map<SocialProvider, Set<String>> providerHosts = {
  SocialProvider.google: {'accounts.google.com'},
  SocialProvider.apple: {'appleid.apple.com'},
};

const String challengeHeader = 'X-AmplifyGen3-Code-Challenge';

String randomToken(Random random, [int bytes = 32]) => base64Url
    .encode(List<int>.generate(bytes, (_) => random.nextInt(256)))
    .replaceAll('=', '');

String pkceChallenge(String verifier) => base64Url
    .encode(sha256.convert(ascii.encode(verifier)).bytes)
    .replaceAll('=', '');

Uri signInLanding(Uri site, String state) {
  final path = '$appSignInPath?state=$state';
  final encoded = base64Url.encode(utf8.encode(path)).replaceAll('=', '');
  return Uri.parse(
    '${site.origin}/?amplifygen3_mode=token&amplifygen3_return=$encoded',
  );
}

const List<SocialProvider> webSocialProviders = [
  SocialProvider.google,
  SocialProvider.apple,
];

const String webSignInPath = '/web/signin';

Uri webSignInLanding(Uri site, String state) {
  final path = '$webSignInPath?state=$state';
  final encoded = base64Url.encode(utf8.encode(path)).replaceAll('=', '');
  return Uri.parse(
    '${site.origin}/?amplifygen3_mode=token&amplifygen3_return=$encoded',
  );
}

typedef WebLanding = ({
  String state,
  String? resume,
  String? code,
  String? error,
});

WebLanding? parseWebLanding(Uri page) {
  final q = page.queryParametersAll;
  String? one(String k) => q[k]?.length == 1 ? q[k]!.single : null;
  final encoded = one('amplifygen3_return');
  if (encoded == null || !RegExp(r'^[A-Za-z0-9_-]{1,512}$').hasMatch(encoded)) {
    return null;
  }
  final Uri target;
  try {
    target = Uri.parse(
      utf8.decode(base64Url.decode(base64Url.normalize(encoded))),
    );
  } on FormatException {
    return null;
  }
  if (target.hasScheme || target.hasAuthority || target.path != webSignInPath) {
    return null;
  }
  final states = target.queryParametersAll['state'];
  if (states == null || states.length != 1) return null;
  final state = states.single;
  if (!RegExp(r'^[A-Za-z0-9_-]{32,128}$').hasMatch(state)) return null;
  final resume = one('amplifygen3_resume');
  final code = one('amplifygen3_code');
  final error = one('error');
  final handle = RegExp(r'^[A-Za-z0-9._~-]{8,512}$');
  if (resume != null && handle.hasMatch(resume)) {
    return (state: state, resume: resume, code: null, error: null);
  }
  if (code != null && handle.hasMatch(code)) {
    return (state: state, resume: null, code: code, error: null);
  }
  final known =
      error != null && RegExp(r'^[A-Za-z0-9_.-]{1,64}$').hasMatch(error);
  return (
    state: state,
    resume: null,
    code: null,
    error: known ? error : 'incomplete',
  );
}

Uri googleReturn(Uri site) => Uri.parse('${site.origin}/');

Uri googleSignInPage({
  required Uri site,
  required String state,
  required String nonce,
}) => Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
  'client_id': googleClientId,
  'redirect_uri': googleReturn(site).toString(),
  'response_type': 'id_token',
  'scope': 'openid email profile',
  'state': state,
  'nonce': nonce,
});

typedef GoogleLanding = ({String state, String? idToken, String? error});

GoogleLanding? parseGoogleLanding(Uri page) {
  if (page.path.isNotEmpty && page.path != '/') return null;
  if (!page.fragment.contains('state=')) return null;
  final Map<String, List<String>> q;
  try {
    q = Uri(query: page.fragment).queryParametersAll;
  } on Object {
    return null;
  }
  String? one(String k) => q[k]?.length == 1 ? q[k]!.single : null;
  final state = one('state'), token = one('id_token'), error = one('error');
  if (state == null || !RegExp(r'^[A-Za-z0-9_-]{32,128}$').hasMatch(state)) {
    return null;
  }
  if (token == null && error == null) return null;
  final jwt = RegExp(r'^[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+$');
  if (error == null && token!.length <= 8192 && jwt.hasMatch(token)) {
    return (state: state, idToken: token, error: null);
  }
  final known =
      error != null && RegExp(r'^[A-Za-z0-9_.-]{1,64}$').hasMatch(error);
  return (state: state, idToken: null, error: known ? error : 'incomplete');
}

typedef AppCallback = ({String? resume, String? code, String? error});

AppCallback? parseAppCallback(Uri back, String state) {
  if (back.scheme != appSignInScheme || back.host != appSignInHost) {
    return null;
  }
  final q = back.queryParametersAll;
  String? one(String k) => q[k]?.length == 1 ? q[k]!.single : null;
  if (one('state') != state) return null;
  final resume = one('resume'), code = one('code'), error = one('error');
  if (resume == null && code == null && error == null) return null;
  return (resume: resume, code: code, error: error);
}

bool hasSessionCookie(Map<String, String> jar) =>
    jar.keys.any((k) => k.endsWith('.session_token'));

AccountProblem? problemOfOAuthError(String error) {
  final e = error.toLowerCase();
  if (e == 'access_denied' ||
      e.startsWith('user_cancel') ||
      e == 'cancelled' ||
      e == 'canceled') {
    return null;
  }
  if (e.contains('link')) return AccountProblem.emailTaken;
  return AccountProblem.unavailable;
}
