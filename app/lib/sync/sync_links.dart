library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_sync/board_sync.dart';
import 'package:path/path.dart' as p;

import '../storage/library_entry.dart' show isValidLibraryId;
import '../storage/storage_fs.dart';

enum CloudRole {
  owner,

  editor,

  viewer;

  static CloudRole parse(Object? name) => switch (name) {
    'owner' => owner,
    'editor' => editor,
    _ => viewer,
  };
}

final class CloudLink {
  const CloudLink({
    required this.board,
    required this.role,
    this.files = const {},
  });

  final String board;

  final CloudRole role;

  final Set<String> files;

  CloudLink copyWith({CloudRole? role, Set<String>? files}) => CloudLink(
    board: board,
    role: role ?? this.role,
    files: files ?? this.files,
  );

  Map<String, Object?> _toJson() => {
    'board': board,
    'role': role.name,
    if (files.isNotEmpty) 'files': files.toList()..sort(),
  };

  static CloudLink? _fromJson(Object? json) {
    if (json case {'board': final String board} when board.isNotEmpty) {
      final files = json['files'];
      return CloudLink(
        board: board,
        role: CloudRole.parse(json['role']),
        files: {if (files is List) ...files.whereType<String>()},
      );
    }
    return null;
  }
}

final class SyncLinks {
  SyncLinks._(this._fs, this.directory, this.clientId);

  static Future<SyncLinks> open(StorageFs fs, String directory) async {
    Object? json;
    try {
      final bytes = await fs.read(p.join(directory, 'state.json'));
      if (bytes != null) json = jsonDecode(utf8.decode(bytes));
    } on FormatException {
      json = null;
    }
    final map = json is Map<String, Object?> ? json : const <String, Object?>{};
    final client = map['client'];
    final links = SyncLinks._(
      fs,
      directory,
      client is String && NodeId.isValid(client)
          ? client
          : RandomIdGenerator().next().value,
    );
    final account = map['account'];
    links._account = account is String ? account : null;
    links._ownDevice = map['ownDevice'] == true;
    if (map['links'] case final Map<String, Object?> raw) {
      for (final e in raw.entries) {
        final link = CloudLink._fromJson(e.value);
        if (link != null && isValidLibraryId(e.key)) links._links[e.key] = link;
      }
    }
    if (map['ignored'] case final List<Object?> raw) {
      links._ignored.addAll(raw.whereType<String>());
    }
    if (map['localOnly'] case final List<Object?> raw) {
      links._localOnly.addAll(raw.whereType<String>());
    }
    if (client is! String) await links._write();
    return links;
  }

  final StorageFs _fs;

  final String directory;

  final String clientId;

  final Map<String, CloudLink> _links = {};
  final Set<String> _ignored = {};
  final Set<String> _localOnly = {};
  String? _account;
  bool _ownDevice = false;
  Future<void> _queue = Future.value();

  String? get account => _account;

  Map<String, CloudLink> get links => Map.unmodifiable(_links);

  CloudLink? link(String id) => _links[id];

  String? documentOf(String board) {
    for (final e in _links.entries) {
      if (e.value.board == board) return e.key;
    }
    return null;
  }

  bool isIgnored(String board) => _ignored.contains(board);

  bool isLocalOnly(String id) => _localOnly.contains(id);

  Future<void> adoptAccount(String userId, {bool ownDevice = false}) =>
      _serial(() async {
        if (_account == userId) {
          if (_ownDevice == ownDevice) return;
          _ownDevice = ownDevice;
          return _write();
        }
        if (_account != null) {
          if (!_ownDevice) _localOnly.addAll(_links.keys);
          for (final id in _links.keys) {
            await _fs.delete(_queuePath(id));
          }
          _links.clear();
          _ignored.clear();
        }
        _account = userId;
        _ownDevice = ownDevice;
        await _write();
      });

  Future<void> setLink(String id, CloudLink link) => _serial(() async {
    _links[id] = link;
    _localOnly.remove(id);
    _ignored.remove(link.board);
    await _write();
  });

  Future<void> addFiles(String id, Iterable<String> ids) => _serial(() async {
    final l = _links[id];
    if (l == null) return;
    final more = {...l.files, ...ids};
    if (more.length == l.files.length) return;
    _links[id] = l.copyWith(files: more);
    await _write();
  });

  Future<void> unlink(String id, {bool keepInCloud = false}) =>
      _serial(() async {
        final l = _links.remove(id);
        if (l != null) _ignored.add(l.board);
        if (!keepInCloud) _localOnly.add(id);
        await _fs.delete(_queuePath(id));
        await _write();
      });

  Future<void> setLocalOnly(String id, bool value) => _serial(() async {
    final changed = value ? _localOnly.add(id) : _localOnly.remove(id);
    if (changed) await _write();
  });

  Future<void> ignore(String board) => _serial(() async {
    if (_ignored.add(board)) await _write();
  });

  Future<void> unignore(String board) => _serial(() async {
    if (_ignored.remove(board)) await _write();
  });

  Future<SyncQueueState?> readQueue(String id) async {
    try {
      final bytes = await _fs.read(_queuePath(id));
      if (bytes == null) return null;
      final json = jsonDecode(utf8.decode(bytes));
      return json is Map<String, Object?>
          ? SyncQueueState.fromJson(json)
          : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> writeQueue(String id, SyncQueueState state) => _serial(
    () => _fs.writeAtomic(
      _queuePath(id),
      Uint8List.fromList(utf8.encode(jsonEncode(state.toJson()))),
    ),
  );

  String _queuePath(String id) => p.join(directory, 'queues', '$id.json');

  Future<T> _serial<T>(Future<T> Function() body) {
    final run = _queue.then((_) => body());
    _queue = run.then<void>((_) {}, onError: (Object _) {});
    return run;
  }

  Future<void> _write() => _fs.writeAtomic(
    p.join(directory, 'state.json'),
    Uint8List.fromList(
      utf8.encode(
        const JsonEncoder.withIndent('  ').convert({
          'version': 1,
          'client': clientId,
          'account': ?_account,
          if (_ownDevice) 'ownDevice': true,
          'links': {for (final e in _links.entries) e.key: e.value._toJson()},
          if (_ignored.isNotEmpty) 'ignored': _ignored.toList()..sort(),
          if (_localOnly.isNotEmpty) 'localOnly': _localOnly.toList()..sort(),
        }),
      ),
    ),
  );
}
