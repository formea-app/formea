@TestOn('mac-os || linux')
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:board_app/storage/io_storage_fs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('io_fs_'));
  tearDown(() {
    Process.runSync('chmod', ['-R', 'u+w', dir.path]);
    dir.deleteSync(recursive: true);
  });

  test('writes atomically and leaves no temporary file', () async {
    final path = '${dir.path}/a.board';
    await IoStorageFs().writeAtomic(path, Uint8List.fromList([1, 2, 3]));
    expect(File(path).readAsBytesSync(), [1, 2, 3]);
    expect(dir.listSync().map((e) => e.uri.pathSegments.last), ['a.board']);
  });

  test('writes in place when no file can be made next to the target', () async {
    final path = '${dir.path}/picked.png';
    File(path).writeAsBytesSync([0]);
    Process.runSync('chmod', ['a-w', dir.path]);
    await IoStorageFs().writeAtomic(path, Uint8List.fromList([7, 8, 9]));
    expect(File(path).readAsBytesSync(), [7, 8, 9]);
  });
}
