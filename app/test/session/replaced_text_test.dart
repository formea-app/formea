import 'dart:convert';
import 'dart:typed_data';

import 'package:board_app/platform/file_dialogs.dart' show joinPieces;
import 'package:board_app/platform/image_normalizer.dart';
import 'package:board_app/platform/system_clipboard.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/session/document_session.dart';
import 'package:board_app/session/session_env.dart';
import 'package:board_app/shell/shortcuts.dart';
import 'package:board_app/storage/document_source.dart';
import 'package:board_app/storage/library_backup.dart';
import 'package:board_app/storage/library_store.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_app/sync/board_ops.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

const String _word = 'hunter2';

const String _diagram =
    '<mxfile><diagram id="p" name="One"><mxGraphModel><root>'
    '<mxCell id="0"/><mxCell id="1" parent="0"/>'
    '<mxCell id="a" value="$_word" style="rounded=1;" vertex="1" parent="1">'
    '<mxGeometry width="120" height="60" as="geometry"/></mxCell>'
    '</root></mxGraphModel></diagram></mxfile>';

bool _says(Uint8List file) {
  final dir = ZipDirectory.parse(
    file,
    maxEntries: BoardCodec.maxEntries,
    maxTotalSize: BoardCodec.maxUncompressedSize,
  );
  return dir.entries.values.any((e) {
    final bytes = dir.read(e);
    return latin1.decode(bytes).contains(_word) ||
        (bytes.length > 4 && bytes[0] == 0x50 && bytes[1] == 0x4B) &&
            _says(bytes);
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'a word typed over is in nothing that leaves, and undo has it',
    () async {
      final clock = ManualClock();
      final clipboard = MemoryClipboard();
      final store = await LibraryStore.open(
        MemoryStorageFs(),
        '/lib',
        now: clock.now,
      );
      final id = store.newId();
      final s = DocumentSession(
        document: DrawioImporter.import(
          _diagram,
          shapes: StandardShapes.registry(),
        ).document,
        source: LibrarySource(store, id),
        env: SessionEnv(
          clock: clock,
          clipboard: clipboard,
          normalizer: const CodecImageNormalizer(),
          renderer: FakeRenderer(),
          shortcuts: appShortcutTable,
        ),
        needsSave: true,
      );
      addTearDown(s.dispose);
      final c = s.controller;
      Future<List<bool>> leaves() async {
        expect(await s.save(), isTrue);
        c.run('edit.selectAll');
        await s.copySelection();
        return [
          _says((await store.read(id))!),
          _says(await joinPieces(LibraryBackupWriter(store).bytes())),
          clipboard.lastWrite!.payload.toJsonString().contains(_word),
          jsonEncode([
            for (final batch in uploadBatches(s.document))
              for (final op in batch) op.toJson(),
          ]).contains(_word),
        ];
      }

      expect(await leaves(), everyElement(isTrue));
      final node = s.document.allNodes.whereType<ShapeNode>().single;
      c.apply([
        UpdateOp(node.id, {K.text: RichText.plain('changed').toJson()}),
      ], label: 'Text');
      expect(await leaves(), everyElement(isFalse));
      final version = (await store.versionsOf(id)).single;
      expect(
        (await store.readVersion(
          id,
          version.at,
        ))!.document.allNodes.whereType<ShapeNode>().single.text.plainText,
        _word,
      );
      c.undo();
      expect(await leaves(), everyElement(isTrue));
    },
  );
}
