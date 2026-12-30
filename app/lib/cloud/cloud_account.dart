library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'cloud_config.dart';
import 'credential_store.dart';
import 'session_cookies.dart';

enum AccountProblem {
  network,

  badCredentials,

  emailTaken,

  badEmail,

  badPassword,

  slowDown,

  signedOut,

  unavailable,
}

final class CloudException implements Exception {
  const CloudException(this.problem);

  final AccountProblem problem;

  @override
  String toString() => 'CloudException(${problem.name})';
}

@immutable
final class AccountProfile {
  const AccountProfile({required this.name, required this.email, this.id});

  final String name;

  final String email;

  final String? id;
}

const String accountDeleteConfirmation = 'DELETE MY ACCOUNT';

const int minPasswordLength = 10, maxPasswordLength = 128;

const String deviceAccountDomain = 'device.formea.io';

const int devicePasswordLength = 48;

const String deviceAccountName = 'Formea';

typedef DeviceCredentials = ({String email, String password});

DeviceCredentials newDeviceCredentials([Random? random]) {
  final r = random ?? Random.secure();
  final bytes = List<int>.generate(16, (_) => r.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')];
  final uuid = [
    hex.sublist(0, 4).join(),
    hex.sublist(4, 6).join(),
    hex.sublist(6, 8).join(),
    hex.sublist(8, 10).join(),
    hex.sublist(10).join(),
  ].join('-');
  const alphabet =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
  final password = String.fromCharCodes([
    for (var i = 0; i < devicePasswordLength; i++)
      alphabet.codeUnitAt(r.nextInt(alphabet.length)),
  ]);
  return (email: 'd-$uuid@$deviceAccountDomain', password: password);
}

final class CloudAccount extends ChangeNotifier {
  CloudAccount({
    required this.config,
    required CredentialStore store,
    http.Client? client,
    DateTime Function()? now,
    this.headerSession = false,
    this.makesDeviceAccounts = true,
  }) : _store = store,
       _client = client ?? http.Client(),
       _now = now ?? DateTime.now {
    if (store case final CredentialChanges other) {
      _storeChanges = other.changes.listen((_) => unawaited(reload()));
    }
  }

  final CloudConfig config;

  final bool headerSession;

  final bool makesDeviceAccounts;

  final CredentialStore _store;
  StreamSubscription<void>? _storeChanges;
  final http.Client _client;
  final DateTime Function() _now;

  static const Duration tokenReuse = Duration(minutes: 12);

  static const Duration authTimeout = Duration(seconds: 20);

  Map<String, String> _cookies = const {};
  AccountProfile? _profile;
  DeviceCredentials? _device;
  bool _ended = false;
  Future<AccountProblem?>? _deviceFlight;
  bool _restored = false;
  String? _token;
  DateTime? _tokenAt;
  Future<String>? _tokenFetch;
  bool _disposed = false;

  AccountProfile? get profile => _profile;

  bool get isSignedIn => _cookies.isNotEmpty && _profile != null;

  bool get isDeviceAccount {
    final d = _device;
    return isSignedIn && d != null && _profile!.email == d.email;
  }

  bool get needsSignInAgain => !isSignedIn && _ended;

  Future<AccountProblem?> ensureDeviceAccount() {
    if (isSignedIn) return Future.value();
    if (!makesDeviceAccounts) return Future.value(AccountProblem.signedOut);
    return _deviceFlight ??= _ensureDevice().whenComplete(
      () => _deviceFlight = null,
    );
  }

  Future<AccountProblem?> _ensureDevice() async {
    if (!_restored) await restore();
    if (isSignedIn) return null;
    if (_ended) return AccountProblem.signedOut;
    final known = _device;
    if (known != null) {
      final problem = await _signInDevice(known);
      if (problem != AccountProblem.badCredentials) return problem;
    }
    final fresh = newDeviceCredentials();
    return _signIn(
      '/auth/sign-up/email',
      {
        'email': fresh.email,
        'password': fresh.password,
        'name': deviceAccountName,
      },
      fallback: AccountProfile(name: deviceAccountName, email: fresh.email),
      device: fresh,
    );
  }

  Future<AccountProblem?> _signInDevice(DeviceCredentials d) => _signIn(
    '/auth/sign-in/email',
    {'email': d.email, 'password': d.password},
    fallback: AccountProfile(name: deviceAccountName, email: d.email),
    device: d,
  );

  bool get isRestored => _restored;

  Future<void> restore() async {
    final raw = await _store.read();
    if (raw != null) {
      try {
        final json = jsonDecode(raw);
        if (json case {
          'device': {
            'email': final String email,
            'password': final String password,
          },
        }) {
          _device = (email: email, password: password);
        }
        if (json case {'ended': true}) _ended = true;
        if (json case {
          'cookies': final Map<String, Object?> cookies,
          'name': final String name,
          'email': final String email,
        }) {
          _cookies = {
            for (final e in cookies.entries)
              if (e.value case final String v) e.key: v,
          };
          final id = json['id'];
          _profile = AccountProfile(
            name: name,
            email: email,
            id: id is String && id.isNotEmpty ? id : null,
          );
        }
      } on FormatException {}
    }
    _restored = true;
    _changed();
  }

  Future<void> reload() async {
    final before = _profile;
    final had = _cookies;
    _cookies = const {};
    _profile = null;
    _device = null;
    _ended = false;
    await restore();
    final same = before?.email == _profile?.email && mapEquals(had, _cookies);
    if (!same) _dropToken();
  }

  SessionLifetime? get sessionLifetime => switch (_store) {
    final SessionLifetime s => s,
    _ => null,
  };

  Future<AccountProblem?> signUp({
    required String name,
    required String email,
    required String password,
  }) => _signIn(
    '/auth/sign-up/email',
    {'email': email.trim(), 'password': password, 'name': name.trim()},
    fallback: AccountProfile(name: name.trim(), email: email.trim()),
  );

  Future<AccountProblem?> signIn({
    required String email,
    required String password,
  }) => _signIn('/auth/sign-in/email', {
    'email': email.trim(),
    'password': password,
  }, fallback: AccountProfile(name: '', email: email.trim()));

  Future<void> adoptSession(
    Map<String, String> cookies,
    AccountProfile profile,
  ) async {
    if (cookies.isEmpty) return;
    _cookies = Map.unmodifiable(cookies);
    _profile = profile;
    _ended = false;
    _dropToken();
    await _save();
    _changed();
  }

  Future<AccountProblem?> _signIn(
    String path,
    Map<String, Object?> body, {
    required AccountProfile fallback,
    DeviceCredentials? device,
  }) async {
    final http.Response r;
    try {
      r = await _client
          .post(
            config.backend.resolve(path),
            headers: _backendHeaders(json: true, cookies: false),
            body: jsonEncode(body),
          )
          .timeout(authTimeout);
    } on Object {
      return AccountProblem.network;
    }
    if (r.statusCode != 200) return _problemOf(r);
    final cookies = cookiesAfter(const {}, r);
    if (cookies.isEmpty) return AccountProblem.unavailable;
    var profile = fallback;
    try {
      if (jsonDecode(r.body) case {'user': final Map<String, Object?> user}) {
        final id = user['id'];
        profile = AccountProfile(
          name: user['name'] is String
              ? user['name']! as String
              : fallback.name,
          email: user['email'] is String
              ? user['email']! as String
              : fallback.email,
          id: id is String && id.isNotEmpty ? id : null,
        );
      }
    } on FormatException {}
    _cookies = cookies;
    _profile = profile;
    if (device != null) _device = device;
    _ended = false;
    _dropToken();
    await _save();
    _changed();
    return null;
  }

  Future<void> signOut() async {
    if (_cookies.isNotEmpty) {
      try {
        await _client
            .post(
              config.backend.resolve('/auth/sign-out'),
              headers: _backendHeaders(json: true),
              body: '{}',
            )
            .timeout(authTimeout);
      } on Object {}
    }
    await _forget(ended: false);
  }

  Future<AccountProblem?> deleteAccount() async {
    final http.Response r;
    try {
      r = await authorizedSend(
        (bearer) =>
            http.Request('POST', config.site.resolve('/api/account/delete'))
              ..headers.addAll(siteHeaders(bearer))
              ..body = jsonEncode({'confirm': accountDeleteConfirmation}),
        timeout: authTimeout,
      );
    } on CloudException catch (e) {
      return e.problem;
    }
    if (r.statusCode != 200) {
      return r.statusCode == 429
          ? AccountProblem.slowDown
          : AccountProblem.unavailable;
    }
    await _forget(ended: false, dropDevice: isDeviceAccount);
    return null;
  }

  http.Client get httpClient => _client;

  Future<String?> userId() async {
    final p = _profile;
    if (p == null || _cookies.isEmpty) return null;
    if (p.id != null) return p.id;
    final http.Response r;
    try {
      r = await authorizedSend(
        (bearer) => http.Request('POST', config.backend.resolve('/rest/rpc/me'))
          ..headers.addAll(backendHeaders(bearer))
          ..body = '{}',
      );
    } on CloudException {
      return null;
    }
    if (r.statusCode != 200) return null;
    final Object? json;
    try {
      json = jsonDecode(r.body);
    } on FormatException {
      return null;
    }
    if (json is! String || json.isEmpty) return null;
    final now = _profile;
    if (now == null || now.email != p.email) return null;
    _profile = AccountProfile(name: now.name, email: now.email, id: json);
    await _save();
    _changed();
    return json;
  }

  Map<String, String> backendHeaders(String bearer) => {
    'apikey': config.publishableKey,
    'Authorization': 'Bearer $bearer',
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Map<String, String> siteHeaders(String bearer) => {
    'Authorization': 'Bearer $bearer',
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Future<String> token({bool fresh = false}) {
    if (_cookies.isEmpty) {
      return Future.error(const CloudException(AccountProblem.signedOut));
    }
    final at = _tokenAt;
    final cached = _token;
    if (!fresh &&
        cached != null &&
        at != null &&
        _now().difference(at) < tokenReuse) {
      return Future.value(cached);
    }
    return _tokenFetch ??= _fetchToken().whenComplete(() => _tokenFetch = null);
  }

  Future<String> _fetchToken({bool renewed = false}) async {
    final http.Response r;
    try {
      r = await _client
          .get(
            config.backend.resolve('/auth/token'),
            headers: _backendHeaders(),
          )
          .timeout(authTimeout);
    } on Object {
      throw const CloudException(AccountProblem.network);
    }
    if (r.statusCode == 401 || r.statusCode == 403) {
      final device = _device;
      if (!renewed && device != null && isDeviceAccount) {
        final problem = await _signInDevice(device);
        if (problem == null) return _fetchToken(renewed: true);
        if (problem == AccountProblem.network) {
          throw const CloudException(AccountProblem.network);
        }
        await _forget(ended: false);
        throw const CloudException(AccountProblem.signedOut);
      }
      await _forget(ended: !isDeviceAccount);
      throw const CloudException(AccountProblem.signedOut);
    }
    if (r.statusCode != 200) {
      throw const CloudException(AccountProblem.unavailable);
    }
    final next = cookiesAfter(_cookies, r);
    if (!mapEquals(next, _cookies) && next.isNotEmpty) {
      _cookies = next;
      await _save();
    }
    final Object? json;
    try {
      json = jsonDecode(r.body);
    } on FormatException {
      throw const CloudException(AccountProblem.unavailable);
    }
    if (json case {'token': final String t} when t.isNotEmpty) {
      _token = t;
      _tokenAt = _now();
      return t;
    }
    throw const CloudException(AccountProblem.unavailable);
  }

  Future<http.Response> authorizedSend(
    http.BaseRequest Function(String bearer) build, {
    Duration timeout = authTimeout,
  }) async {
    Future<http.Response> once(String bearer) async {
      try {
        final streamed = await _client.send(build(bearer)).timeout(timeout);
        return await http.Response.fromStream(streamed).timeout(timeout);
      } on Object {
        throw const CloudException(AccountProblem.network);
      }
    }

    var r = await once(await token());
    if (r.statusCode == 401) {
      _dropToken();
      r = await once(await token(fresh: true));
    }
    return r;
  }

  Future<http.Response> sendWithoutSession(
    http.BaseRequest Function() build, {
    Duration timeout = authTimeout,
  }) async {
    try {
      final streamed = await _client.send(build()).timeout(timeout);
      return await http.Response.fromStream(streamed).timeout(timeout);
    } on Object {
      throw const CloudException(AccountProblem.network);
    }
  }

  Map<String, String> _backendHeaders({
    bool json = false,
    bool cookies = true,
  }) => sessionHeaders(cookies ? _cookies : const {}, json: json);

  Map<String, String> sessionHeaders(
    Map<String, String> jar, {
    bool json = false,
  }) {
    if (headerSession) {
      return {
        'apikey': config.publishableKey,
        'Accept': 'application/json',
        if (json) 'Content-Type': 'application/json',
        sessionHeader: cookieHeader(jar) ?? '',
      };
    }
    final cookie = cookieHeader(jar);
    return {
      'apikey': config.publishableKey,
      'Origin': config.backendOrigin,
      'Accept': 'application/json',
      if (json) 'Content-Type': 'application/json',
      'Cookie': ?cookie,
    };
  }

  Map<String, String> cookiesAfter(Map<String, String> jar, http.Response r) =>
      headerSession
      ? applySetSession(jar, r.headers[setSessionHeader], now: _now())
      : applySetCookie(jar, r.headers['set-cookie'], now: _now());

  static AccountProblem _problemOf(http.Response r) {
    var code = '';
    try {
      if (jsonDecode(r.body) case {'code': final String c}) code = c;
    } on FormatException {}
    if (code.contains('ALREADY_EXISTS')) return AccountProblem.emailTaken;
    if (code.contains('INVALID_EMAIL_OR_PASSWORD')) {
      return AccountProblem.badCredentials;
    }
    if (code.contains('INVALID_EMAIL')) return AccountProblem.badEmail;
    if (code.contains('PASSWORD')) return AccountProblem.badPassword;
    return switch (r.statusCode) {
      401 || 403 => AccountProblem.badCredentials,
      429 => AccountProblem.slowDown,
      _ => AccountProblem.unavailable,
    };
  }

  void _dropToken() {
    _token = null;
    _tokenAt = null;
  }

  Future<void> _forget({required bool ended, bool dropDevice = false}) async {
    final had = _cookies.isNotEmpty || _profile != null;
    _cookies = const {};
    _profile = null;
    _ended = ended;
    if (dropDevice) _device = null;
    _dropToken();
    if (_device == null && !_ended) {
      await _store.delete();
    } else {
      await _save();
    }
    if (had) _changed();
  }

  Future<void> _save() async {
    final p = _profile;
    final d = _device;
    final signedIn = p != null && _cookies.isNotEmpty;
    try {
      await _store.write(
        jsonEncode({
          if (signedIn) ...{
            'cookies': _cookies,
            'name': p.name,
            'email': p.email,
            'id': ?p.id,
          },
          if (d != null) 'device': {'email': d.email, 'password': d.password},
          if (_ended) 'ended': true,
        }),
      );
    } on Object {}
  }

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_storeChanges?.cancel());
    _client.close();
    super.dispose();
  }
}
