import 'dart:typed_data';

import 'package:board_app/platform/file_dialogs.dart';
import 'package:board_app/platform/touch_dialogs.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:flutter_test/flutter_test.dart';

final class _Share implements ShareBridge {
  final List<(String, String)> shared = [];
  bool answer = true;

  @override
  Future<bool> shareFile(String path, {required String mimeType}) async {
    shared.add((path, mimeType));
    return answer;
  }
}

final class _Photos implements PhotoBridge {
  @override
  Future<List<PickedFile>> pickPhotos() async => [
    PickedFile(name: 'a.jpg', bytes: Uint8List.fromList([1, 2, 3])),
  ];
}

void main() {
  late MemoryStorageFs fs;
  late _Share share;
  late TouchFileDialogs dialogs;

  setUp(() {
    fs = MemoryStorageFs();
    share = _Share();
    dialogs = TouchFileDialogs(
      fs: fs,
      files: FileSelectorDialogs(fs),
      share: share,
      photos: _Photos(),
      temporaryDirectory: () async => '/tmp',
    );
  });

  test('an export is written and handed to the share sheet', () async {
    final bytes = Uint8List.fromList([9, 8, 7]);
    final ok = await dialogs.saveExport('Physics notes', bytes, FileKind.pdf);

    expect(ok, isTrue);
    expect(share.shared, [('/tmp/share/Physics notes.pdf', 'application/pdf')]);
    expect(await fs.read('/tmp/share/Physics notes.pdf'), bytes);
  });

  test('closing the share sheet reports the export as not saved', () async {
    share.answer = false;
    final ok = await dialogs.saveExport('x', Uint8List(1), FileKind.png);
    expect(ok, isFalse);
  });

  test('a new export replaces the one staged before', () async {
    await dialogs.saveExport('one', Uint8List(1), FileKind.png);
    await dialogs.saveExport('two', Uint8List(1), FileKind.svg);

    expect(await fs.list('/tmp/share'), ['two.svg']);
    expect(share.shared.last, ('/tmp/share/two.svg', 'image/svg+xml'));
  });

  test('a title with slashes still makes one file', () async {
    await dialogs.saveExport(
      'Notes 3/4: "draft"',
      Uint8List(1),
      FileKind.board,
    );
    expect(await fs.list('/tmp/share'), ['Notes 3 4 draft.formea']);
    expect(safeFileName('  ///  '), 'document');
  });

  test('a document cannot pick a save location: it leaves as a copy', () async {
    expect(dialogs.canChooseSaveLocation, isFalse);
    expect(await dialogs.chooseSaveLocation('x'), isNull);
  });

  test('pictures come from the photo picker', () async {
    final picked = await dialogs.openImages();
    expect(picked.single.name, 'a.jpg');
  });

  test('every kind names itself for the iOS and Android pickers', () {
    for (final kind in FileKind.values) {
      expect(kind.uniformTypes, isNotEmpty, reason: kind.name);
      expect(kind.pickerMimeTypes, isNotEmpty, reason: kind.name);
      expect(kind.mimeType, contains('/'), reason: kind.name);
    }
  });
}
