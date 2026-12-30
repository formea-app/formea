library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import 'social_sign_in.dart';

const MethodChannel webSignInChannel = MethodChannel('formea/web_sign_in');

final class DeviceSocialPlatform implements SocialSignInPlatform {
  DeviceSocialPlatform({TargetPlatform? platform})
    : _platform = platform ?? defaultTargetPlatform;

  final TargetPlatform _platform;

  @override
  bool get hasNativeApple => !kIsWeb && _platform == TargetPlatform.iOS;

  @override
  Future<AppleIdCredential?> appleCredential({
    required String hashedNonce,
  }) async {
    try {
      final c = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );
      final token = c.identityToken;
      if (token == null || token.isEmpty) {
        throw StateError('Apple answered without an identity token.');
      }
      return (
        identityToken: token,
        givenName: c.givenName,
        familyName: c.familyName,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) return null;
      rethrow;
    }
  }

  @override
  Future<Uri?> openWebSignIn(Uri url, {required String callbackScheme}) {
    if (_platform == TargetPlatform.android) {
      return _openAndroid(url, callbackScheme);
    }
    return _open(url, callbackScheme);
  }

  Future<Uri?> _open(Uri url, String scheme) async {
    final answer = await webSignInChannel.invokeMethod<String>('open', {
      'url': url.toString(),
      'scheme': scheme,
    });
    return answer == null ? null : Uri.tryParse(answer);
  }

  Future<Uri?> _openAndroid(Uri url, String scheme) async {
    final done = Completer<Uri?>();
    webSignInChannel.setMethodCallHandler((call) async {
      if (done.isCompleted) return;
      switch (call.method) {
        case 'callback' when call.arguments is String:
          done.complete(Uri.tryParse(call.arguments as String));
        case 'cancelled':
          done.complete(null);
        case 'failed':
          done.completeError(StateError('No browser could show the page.'));
      }
    });
    try {
      await webSignInChannel.invokeMethod<void>('open', {
        'url': url.toString(),
        'scheme': scheme,
      });
      return await done.future;
    } finally {
      webSignInChannel.setMethodCallHandler(null);
    }
  }
}
