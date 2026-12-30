library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../cloud/cloud_account.dart';

final class CloudAnswer {
  const CloudAnswer(this.status, this.json);

  final int status;

  final Object? json;

  Map<String, Object?> get map =>
      json is Map<String, Object?> ? json! as Map<String, Object?> : const {};

  bool get ok => status == 200 && map['ok'] == true;

  String get reason => switch (map) {
    {'reason': final String r} => r,
    {'error': final String e} => e,
    _ => '',
  };
}

final class CloudApi {
  const CloudApi(this.account);

  final CloudAccount account;

  static const Duration timeout = Duration(seconds: 20);

  static const Duration fileTimeout = Duration(minutes: 3);

  Future<CloudAnswer> rpc(String fn, Map<String, Object?> args) => _send(
    (bearer) =>
        http.Request('POST', account.config.backend.resolve('/rest/rpc/$fn'))
          ..headers.addAll(account.backendHeaders(bearer))
          ..body = jsonEncode(args),
  );

  Future<CloudAnswer> select(String pathAndQuery) => _send(
    (bearer) =>
        http.Request('GET', account.config.backend.resolve(pathAndQuery))
          ..headers.addAll(account.backendHeaders(bearer)),
  );

  Future<CloudAnswer> site(String path, Map<String, Object?> body) => _send(
    (bearer) => http.Request('POST', account.config.site.resolve(path))
      ..headers.addAll(account.siteHeaders(bearer))
      ..body = jsonEncode(body),
  );

  Future<int> put(Uri url, Map<String, String> headers, Uint8List bytes) =>
      _plain(
        http.Request('PUT', url)
          ..headers.addAll({
            for (final e in headers.entries)
              if (e.key.toLowerCase() != 'content-length') e.key: e.value,
          })
          ..bodyBytes = bytes,
      ).then((r) => r.statusCode);

  Future<http.Response> get(Uri url) => _plain(http.Request('GET', url));

  Future<CloudAnswer> _send(
    http.BaseRequest Function(String bearer) build,
  ) async {
    final r = await account.authorizedSend(build, timeout: timeout);
    Object? json;
    try {
      json = r.body.isEmpty ? null : jsonDecode(r.body);
    } on FormatException {
      json = null;
    }
    return CloudAnswer(r.statusCode, json);
  }

  Future<http.Response> _plain(http.Request request) async {
    try {
      final streamed = await account.httpClient
          .send(request)
          .timeout(fileTimeout);
      return await http.Response.fromStream(streamed).timeout(fileTimeout);
    } on Object {
      throw const CloudException(AccountProblem.network);
    }
  }
}
