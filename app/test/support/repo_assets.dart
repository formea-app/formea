import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

final class RepoAssetBundle extends CachingAssetBundle {
  RepoAssetBundle() : _root = _findRoot();

  final String _root;

  static String _findRoot() {
    var dir = Directory.current.absolute;
    while (true) {
      final probe = File(
        p.join(dir.path, 'packages', 'board_packs', 'pubspec.yaml'),
      );
      if (probe.existsSync()) return dir.path;
      final parent = dir.parent;
      if (parent.path == dir.path) {
        throw StateError('repository not found above ${Directory.current}');
      }
      dir = parent;
    }
  }

  Uint8List _read(String key) {
    const prefix = 'packages/';
    final rest = key.startsWith(prefix) ? key.substring(prefix.length) : '';
    final slash = rest.indexOf('/');
    final file = slash <= 0
        ? null
        : File(
            p.join(
              _root,
              'packages',
              rest.substring(0, slash),
              rest.substring(slash + 1),
            ),
          );
    if (file == null || !file.existsSync()) {
      throw FlutterError('Unable to load asset: "$key".');
    }
    return file.readAsBytesSync();
  }

  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(_read(key));

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      utf8.decode(_read(key));
}
