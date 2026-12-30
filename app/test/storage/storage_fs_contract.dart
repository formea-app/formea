import 'dart:typed_data';

import 'package:board_app/storage/storage_fs.dart';
import 'package:flutter_test/flutter_test.dart';

void storageFsContract(StorageFs Function() make) {
  Uint8List bytes(List<int> v) => Uint8List.fromList(v);

  test('reads back what was written, and null for a missing file', () async {
    final fs = make();
    expect(await fs.read('/app/library/a.board'), isNull);
    await fs.writeAtomic('/app/library/a.board', bytes([1, 2, 3]));
    expect(await fs.read('/app/library/a.board'), [1, 2, 3]);
    expect(await fs.exists('/app/library/a.board'), isTrue);
    expect(await fs.exists('/app/library/b.board'), isFalse);
  });

  test('a write replaces the whole file', () async {
    final fs = make();
    await fs.writeAtomic('/app/settings.json', bytes([1, 2, 3, 4]));
    await fs.writeAtomic('/app/settings.json', bytes([9]));
    expect(await fs.read('/app/settings.json'), [9]);
  });

  test('keeps its own copy of the bytes it was given and returns', () async {
    final fs = make();
    final given = bytes([1, 2, 3]);
    await fs.writeAtomic('/app/x', given);
    given[0] = 42;
    final read = (await fs.read('/app/x'))!;
    expect(read, [1, 2, 3]);
    read[1] = 42;
    expect(await fs.read('/app/x'), [1, 2, 3]);
  });

  test('stores empty and large files', () async {
    final fs = make();
    await fs.writeAtomic('/app/empty', bytes([]));
    expect(await fs.read('/app/empty'), isEmpty);
    expect(await fs.exists('/app/empty'), isTrue);
    final big = Uint8List(3 * 1024 * 1024);
    for (var i = 0; i < big.length; i += 4093) {
      big[i] = i % 251;
    }
    await fs.writeAtomic('/app/big', big);
    expect(await fs.read('/app/big'), big);
  });

  test('moves a file over another, and refuses a missing one', () async {
    final fs = make();
    await fs.writeAtomic('/app/library/a.tmp', bytes([1]));
    await fs.writeAtomic('/app/library/a.board', bytes([0]));
    await fs.move('/app/library/a.tmp', '/app/library/a.board');
    expect(await fs.read('/app/library/a.board'), [1]);
    expect(await fs.exists('/app/library/a.tmp'), isFalse);
    await expectLater(
      fs.move('/app/nope', '/app/library/a.board'),
      throwsA(anything),
    );
    expect(await fs.read('/app/library/a.board'), [1]);
    await fs.move('/app/library/a.board', '/app/trash/a.board');
    expect(await fs.list('/app/trash'), ['a.board']);
  });

  test('deletes, and deleting nothing is fine', () async {
    final fs = make();
    await fs.writeAtomic('/app/a', bytes([1]));
    await fs.delete('/app/a');
    await fs.delete('/app/a');
    expect(await fs.exists('/app/a'), isFalse);
    expect(await fs.read('/app/a'), isNull);
  });

  test('lists the names directly inside a folder, sorted', () async {
    final fs = make();
    await fs.writeAtomic('/app/library/b.board', bytes([1]));
    await fs.writeAtomic('/app/library/a.board', bytes([1]));
    await fs.writeAtomic('/app/library/thumbs/a.png', bytes([1]));
    await fs.writeAtomic('/app/libraryx/c.board', bytes([1]));
    await fs.writeAtomic('/app/settings.json', bytes([1]));
    expect(await fs.list('/app/library'), ['a.board', 'b.board']);
    expect(await fs.list('/app/library/'), ['a.board', 'b.board']);
    expect(await fs.list('/app/library/thumbs'), ['a.png']);
    expect(await fs.list('/app'), ['settings.json']);
    expect(await fs.list('/app/none'), isEmpty);
  });

  test('keeps the order of writes made without waiting', () async {
    final fs = make();
    final writes = [
      for (var i = 0; i < 20; i++) fs.writeAtomic('/app/order', bytes([i])),
    ];
    await Future.wait(writes);
    expect(await fs.read('/app/order'), [19]);
  });
}
