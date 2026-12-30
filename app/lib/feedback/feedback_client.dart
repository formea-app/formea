library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../cloud/cloud_account.dart';

enum FeedbackKind { bug, idea, other }

enum FeedbackProblem { badText, slowDown, unavailable, network }

const String feedbackAppVersion = String.fromEnvironment(
  'FORMEA_VERSION',
  defaultValue: 'dev',
);

String feedbackPlatform() {
  if (kIsWeb) return 'web';
  return switch (defaultTargetPlatform) {
    TargetPlatform.iOS => 'ios',
    TargetPlatform.android => 'android',
    TargetPlatform.macOS => 'macos',
    TargetPlatform.windows => 'windows',
    TargetPlatform.linux => 'linux',
    TargetPlatform.fuchsia => 'other',
  };
}

final RegExp _version = RegExp(r'^[0-9A-Za-z.+_-]{1,32}$');
final RegExp _locale = RegExp(r'^[A-Za-z]{2,3}(-[A-Za-z0-9]{2,8}){0,3}$');

final class FeedbackClient {
  const FeedbackClient(this.account, {this.appVersion = feedbackAppVersion});

  final CloudAccount account;

  final String appVersion;

  static const int maxChars = 2000;

  static const Duration timeout = Duration(seconds: 20);

  static int lengthOf(String text) => text.runes.length;

  static bool canSend(String text) =>
      text.trim().isNotEmpty && lengthOf(text) <= maxChars;

  Map<String, Object?> bodyOf({
    required FeedbackKind kind,
    required String text,
    required String platform,
    required String locale,
  }) => {
    'kind': kind.name,
    'body': text,
    'app_version': _version.hasMatch(appVersion) ? appVersion : 'dev',
    'platform': platform,
    'locale': _locale.hasMatch(locale) ? locale : 'und',
  };

  Future<FeedbackProblem?> send({
    required FeedbackKind kind,
    required String text,
    required String locale,
    String? platform,
  }) async {
    if (!canSend(text)) return FeedbackProblem.badText;
    final body = jsonEncode(
      bodyOf(
        kind: kind,
        text: text,
        platform: platform ?? feedbackPlatform(),
        locale: locale,
      ),
    );
    final url = account.config.site.resolve('/api/feedback');
    http.Request request([String? bearer]) => http.Request('POST', url)
      ..headers.addAll({
        if (bearer != null) 'Authorization': 'Bearer $bearer',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      })
      ..body = body;
    try {
      if (account.isSignedIn) {
        try {
          final r = await account.authorizedSend(request, timeout: timeout);
          if (r.statusCode != 401) return problemOf(r.statusCode);
        } on CloudException catch (e) {
          if (e.problem != AccountProblem.signedOut) rethrow;
        }
      }
      final r = await account.sendWithoutSession(request, timeout: timeout);
      return problemOf(r.statusCode);
    } on CloudException catch (e) {
      return e.problem == AccountProblem.network
          ? FeedbackProblem.network
          : FeedbackProblem.unavailable;
    }
  }

  static FeedbackProblem? problemOf(int status) => switch (status) {
    200 || 201 => null,
    400 || 413 => FeedbackProblem.badText,
    429 => FeedbackProblem.slowDown,
    _ => FeedbackProblem.unavailable,
  };
}
