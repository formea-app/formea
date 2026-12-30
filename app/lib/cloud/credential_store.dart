library;

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class CredentialStore {
  Future<String?> read();

  Future<void> write(String value);

  Future<void> delete();
}

abstract interface class SessionLifetime {
  bool get staysSignedIn;

  Future<void> setStaysSignedIn(bool value);
}

abstract interface class CredentialChanges {
  Stream<void> get changes;
}

final class MemoryCredentialStore implements CredentialStore {
  MemoryCredentialStore([this.value]);

  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String value) async => this.value = value;

  @override
  Future<void> delete() async => value = null;
}

final class KeychainCredentialStore implements CredentialStore {
  const KeychainCredentialStore();

  static const String _key = 'formea.cloud.session';

  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );

  @override
  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } on Object catch (e) {
      debugPrint('cloud: the keychain could not be read (${e.runtimeType})');
      return null;
    }
  }

  @override
  Future<void> write(String value) => _storage.write(key: _key, value: value);

  @override
  Future<void> delete() async {
    try {
      await _storage.delete(key: _key);
    } on Object {}
  }
}
