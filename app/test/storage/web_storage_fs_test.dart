@TestOn('browser')
library;

import 'dart:typed_data';

import 'package:board_app/storage/web_storage_fs.dart';
import 'package:flutter_test/flutter_test.dart';

import 'storage_fs_contract.dart';

void main() {
  var serial = 0;
  final stamp = DateTime.now().microsecondsSinceEpoch;
  String fresh() => 'formea-test-$stamp-${serial++}';

  group(
    'contract',
    () => storageFsContract(() => WebStorageFs(databaseName: fresh())),
  );

  test('a new instance over the same database sees the files', () async {
    final name = fresh();
    await WebStorageFs(
      databaseName: name,
    ).writeAtomic('/app/library/a.board', Uint8List.fromList([4, 5, 6]));
    final again = WebStorageFs(databaseName: name);
    expect(await again.read('/app/library/a.board'), [4, 5, 6]);
    expect(await again.list('/app/library'), ['a.board']);
  });
}
