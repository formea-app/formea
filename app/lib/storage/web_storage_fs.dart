library;

import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:path/path.dart' as p;
import 'package:web/web.dart' as web;

import 'storage_fs.dart';

StorageFs? platformStorageFs() => WebStorageFs();

final class WebStorageFs implements StorageFs {
  WebStorageFs({this.databaseName = 'formea'});

  final String databaseName;

  static const String _store = 'files';
  static const int _version = 1;

  Future<web.IDBDatabase?>? _opening;

  final MemoryStorageFs _memory = MemoryStorageFs();

  Future<web.IDBDatabase?> _db() => _opening ??= _open();

  Future<web.IDBDatabase?> _open() {
    final done = Completer<web.IDBDatabase?>();
    void refuse(String why) {
      if (done.isCompleted) return;
      debugPrint(
        'storage: browser storage unavailable ($why); keeping files in memory',
      );
      done.complete(null);
    }

    try {
      final request = web.window.indexedDB.open(databaseName, _version);
      request.onupgradeneeded = ((web.Event _) {
        final db = request.result! as web.IDBDatabase;
        if (!db.objectStoreNames.contains(_store)) db.createObjectStore(_store);
      }).toJS;
      request.onsuccess = ((web.Event _) {
        final db = request.result! as web.IDBDatabase;
        db.onversionchange = ((web.Event _) => db.close()).toJS;
        done.complete(db);
        _askToPersist();
      }).toJS;
      request.onerror = ((web.Event e) {
        e.preventDefault();
        refuse(request.error?.name ?? 'error');
      }).toJS;
    } on Object catch (e) {
      refuse('${e.runtimeType}');
    }
    return done.future;
  }

  static void _askToPersist() {
    try {
      unawaited(
        web.window.navigator.storage.persist().toDart.then(
          (_) {},
          onError: (_) {},
        ),
      );
    } on Object {}
  }

  Future<T> _transact<T>(
    web.IDBDatabase db,
    String mode,
    void Function(web.IDBObjectStore store, _Outcome<T> outcome) body,
  ) {
    final done = Completer<T>();
    final outcome = _Outcome<T>();
    final web.IDBTransaction tx;
    try {
      tx = db.transaction(_store.toJS, mode);
    } on Object catch (e) {
      return Future.error(e);
    }
    void failed(web.Event e) {
      e.preventDefault();
      if (done.isCompleted) return;
      final error = tx.error;
      done.completeError(
        outcome.failure ??
            StateError(
              'browser storage: ${error?.name ?? 'aborted'} ${error?.message ?? ''}'
                  .trim(),
            ),
      );
    }

    tx.oncomplete = ((web.Event _) {
      if (!done.isCompleted) done.complete(outcome.result as T);
    }).toJS;
    tx.onerror = failed.toJS;
    tx.onabort = failed.toJS;
    try {
      body(tx.objectStore(_store), outcome);
    } on Object catch (e) {
      outcome.failure ??= e;
      try {
        tx.abort();
      } on Object {}
    }
    return done.future;
  }

  @override
  Future<Uint8List?> read(String path) async {
    final db = await _db();
    if (db == null) return _memory.read(path);
    return _transact<Uint8List?>(db, 'readonly', (store, outcome) {
      final request = store.get(path.toJS);
      request.onsuccess = ((web.Event _) {
        final value = request.result;
        outcome.result = value.isUndefinedOrNull
            ? null
            : Uint8List.fromList((value! as JSUint8Array).toDart);
      }).toJS;
    });
  }

  @override
  Future<void> writeAtomic(String path, Uint8List bytes) async {
    final db = await _db();
    if (db == null) return _memory.writeAtomic(path, bytes);
    final copy = Uint8List.fromList(bytes);
    await _transact<void>(db, 'readwrite', (store, outcome) {
      store.put(copy.toJS, path.toJS);
    });
  }

  @override
  Future<void> move(String from, String to) async {
    final db = await _db();
    if (db == null) return _memory.move(from, to);
    await _transact<void>(db, 'readwrite', (store, outcome) {
      final request = store.get(from.toJS);
      request.onsuccess = ((web.Event _) {
        final value = request.result;
        if (value.isUndefinedOrNull) {
          outcome.failure = StateError('no file at $from');
          request.transaction?.abort();
          return;
        }
        if (from == to) return;
        store.put(value, to.toJS);
        store.delete(from.toJS);
      }).toJS;
    });
  }

  @override
  Future<void> delete(String path) async {
    final db = await _db();
    if (db == null) return _memory.delete(path);
    await _transact<void>(db, 'readwrite', (store, outcome) {
      store.delete(path.toJS);
    });
  }

  @override
  Future<bool> exists(String path) async {
    final db = await _db();
    if (db == null) return _memory.exists(path);
    return _transact<bool>(db, 'readonly', (store, outcome) {
      outcome.result = false;
      final request = store.count(path.toJS);
      request.onsuccess = ((web.Event _) {
        outcome.result = (request.result! as JSNumber).toDartInt > 0;
      }).toJS;
    });
  }

  @override
  Future<List<String>> list(String directory) async {
    final db = await _db();
    if (db == null) return _memory.list(directory);
    final dir = p.normalize(directory);
    final prefix = dir.endsWith('/') ? dir : '$dir/';
    return _transact<List<String>>(db, 'readonly', (store, outcome) {
      outcome.result = const <String>[];
      final request = store.getAllKeys(
        web.IDBKeyRange.bound(prefix.toJS, '$prefix￿'.toJS),
      );
      request.onsuccess = ((web.Event _) {
        final keys = (request.result! as JSArray<JSString>).toDart;
        outcome.result = [
          for (final key in keys.map((k) => k.toDart))
            if (p.normalize(p.dirname(key)) == dir) p.basename(key),
        ]..sort();
      }).toJS;
    });
  }
}

final class _Outcome<T> {
  Object? result;
  Object? failure;
}
