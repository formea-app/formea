library;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'credential_store.dart';

CredentialStore platformCredentialStore() => WebCredentialStore();

final class WebCredentialStore
    implements CredentialStore, SessionLifetime, CredentialChanges {
  WebCredentialStore() {
    web.window.addEventListener(
      'storage',
      ((web.Event e) {
        if (e.isA<web.StorageEvent>()) {
          final key = (e as web.StorageEvent).key;
          if (key == null || key == _key) _changes.add(null);
        }
      }).toJS,
    );
  }

  static const String _key = 'formea.cloud.session';
  static const String _tabOnlyKey = 'formea.cloud.tabOnly';

  final StreamController<void> _changes = StreamController.broadcast();
  String? _memory;

  @override
  Stream<void> get changes => _changes.stream;

  static web.Storage? get _local {
    try {
      return web.window.localStorage;
    } on Object {
      return null;
    }
  }

  static web.Storage? get _tab {
    try {
      return web.window.sessionStorage;
    } on Object {
      return null;
    }
  }

  static String? _get(web.Storage? s, String key) {
    try {
      return s?.getItem(key);
    } on Object {
      return null;
    }
  }

  static bool _set(web.Storage? s, String key, String value) {
    if (s == null) return false;
    try {
      s.setItem(key, value);
      return true;
    } on Object {
      return false;
    }
  }

  static void _remove(web.Storage? s, String key) {
    try {
      s?.removeItem(key);
    } on Object {}
  }

  @override
  bool get staysSignedIn => _get(_local, _tabOnlyKey) != '1';

  @override
  Future<void> setStaysSignedIn(bool value) async {
    if (value) {
      _remove(_local, _tabOnlyKey);
    } else {
      _set(_local, _tabOnlyKey, '1');
    }
    final kept = await read();
    if (kept != null) await write(kept);
  }

  @override
  Future<String?> read() async =>
      _get(_tab, _key) ?? _get(_local, _key) ?? _memory;

  @override
  Future<void> write(String value) async {
    final stay = staysSignedIn;
    final kept = _set(stay ? _local : _tab, _key, value);
    _remove(stay ? _tab : _local, _key);
    _memory = kept ? null : value;
  }

  @override
  Future<void> delete() async {
    _remove(_local, _key);
    _remove(_tab, _key);
    _memory = null;
  }
}
