import 'dart:convert';
import 'dart:typed_data';

import 'package:board_app/platform/image_normalizer.dart';
import 'package:board_app/platform/system_clipboard.dart';
import 'package:board_app/session/autosave.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/session/document_session.dart';
import 'package:board_app/session/outside_paste.dart' show pasteGap;
import 'package:board_app/session/session_env.dart';
import 'package:board_app/shell/shortcuts.dart';
import 'package:board_app/storage/document_source.dart';
import 'package:board_app/storage/library_store.dart';
import 'package:board_app/storage/storage_fs.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

Future<void> settle() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ManualClock clock;
  late MemoryClipboard clipboard;
  late FakeRenderer renderer;
  late SessionEnv env;

  setUp(() {
    clock = ManualClock();
    clipboard = MemoryClipboard();
    renderer = FakeRenderer();
    env = SessionEnv(
      clock: clock,
      clipboard: clipboard,
      normalizer: const CodecImageNormalizer(),
      renderer: renderer,
      shortcuts: appShortcutTable,
    );
  });

  DocumentSession open(DocumentSource source) => DocumentSession(
    document: Document.blank(profile: BoardProfile.diagram),
    source: source,
    env: env,
  );

  group('autosave', () {
    test('saves once the delay has passed since the last change', () async {
      final source = FlakySource();
      final s = open(source);
      addTearDown(s.dispose);
      s.controller.insertShape('basic.rect');
      expect(s.isDirty, isTrue);
      clock.advance(const Duration(milliseconds: 1000));
      await settle();
      expect(source.writes, 0);
      s.controller.insertShape('basic.ellipse');
      clock.advance(const Duration(milliseconds: 1000));
      await settle();
      expect(source.writes, 0);
      clock.advance(const Duration(milliseconds: 600));
      await settle();
      expect(source.writes, 1);
      expect(s.isDirty, isFalse);
      final saved = BoardCodec.decode(source.bytes!).document;
      expect(documentJson(saved), documentJson(s.document));
    });

    test('a failed save leaves the session dirty and the previous file '
        'intact', () async {
      final source = FlakySource();
      final s = open(source);
      addTearDown(s.dispose);
      s.controller.insertShape('basic.rect');
      expect(await s.save(), isTrue);
      final before = source.bytes!;

      source.failing = StateError('disk full');
      s.controller.insertShape('basic.ellipse');
      expect(await s.save(), isFalse);
      expect(s.isDirty, isTrue);
      expect(s.saveError, isA<StateError>());
      expect(source.bytes, same(before));
      final onDisk = BoardCodec.decode(before).document;
      expect(onDisk.allNodes.whereType<ShapeNode>(), hasLength(1));

      source.failing = null;
      s.controller.insertShape('basic.diamond');
      clock.advance(autosaveDelay);
      await settle();
      expect(s.isDirty, isFalse);
      expect(s.saveError, isNull);
      expect(
        BoardCodec.decode(
          source.bytes!,
        ).document.allNodes.whereType<ShapeNode>(),
        hasLength(3),
      );
    });

    test('an untouched new library document is never written', () async {
      final fs = MemoryStorageFs();
      final store = await LibraryStore.open(fs, '/lib', now: clock.now);
      final s = open(LibrarySource(store, store.newId()));
      addTearDown(s.dispose);
      expect(await s.save(), isTrue);
      expect(await s.close(), isTrue);
      expect(store.documents, isEmpty);
    });

    test('closing saves with a fresh preview', () async {
      final fs = MemoryStorageFs();
      final store = await LibraryStore.open(fs, '/lib', now: clock.now);
      final id = store.newId();
      final s = open(LibrarySource(store, id));
      addTearDown(s.dispose);
      s.controller.insertShape('basic.rect');
      expect(await s.close(), isTrue);
      expect(store.entry(id), isNotNull);
      expect(await store.preview(id), tinyPng);
    });
  });

  group('content from outside', () {
    late DocumentSession s;

    setUp(() => s = open(FlakySource()));
    tearDown(() => s.dispose());

    void expectOneUndoStep(String before) {
      expect(s.controller.canUndo, isTrue);
      s.controller.undo();
      expect(documentJson(s.document), before);
      expect(s.controller.canUndo, isFalse);
    }

    test('pastes our own nodes copied to the clipboard', () async {
      final id = s.controller.insertShape('basic.rect');
      s.controller.select([id]);
      await s.copySelection();
      expect(clipboard.lastWrite, isNotNull);
      expect(clipboard.lastWrite!.plainText, isEmpty);
      s.controller.history.clear();
      final before = documentJson(s.document);

      final r = await s.pasteOutside();
      expect(r.pasted, hasLength(1));
      expect(s.document.allNodes.whereType<ShapeNode>(), hasLength(2));
      expectOneUndoStep(before);
    });

    test('pastes a bitmap as one picture', () async {
      clipboard.setImage(tinyPng);
      final before = documentJson(s.document);
      final r = await s.pasteOutside();
      expect(r.pasted, hasLength(1));
      final image = s.document.allNodes.whereType<ImageNode>().single;
      expect(s.assets[image.asset!]?.bytes, tinyPng);
      expect(s.usedAssets().keys, [image.asset]);
      expectOneUndoStep(before);
    });

    test('pastes plain text as a text', () async {
      clipboard.setText('Hello from elsewhere');
      final before = documentJson(s.document);
      final r = await s.pasteOutside();
      expect(r.pasted, isNotEmpty);
      expect(documentJson(s.document), contains('Hello from elsewhere'));
      expectOneUndoStep(before);
    });

    test('a paste does not land on what is already there', () async {
      final c = s.controller;
      final shape = c.insertShape('basic.rect', center: c.visibleCenter);
      clipboard.setText('Pasted over a shape');
      final r = await s.pasteOutside();
      final pasted = c.scene.boundsOf(r.pasted.single);
      expect(pasted.overlaps(c.scene.boundsOf(shape)), isFalse);
      expect(c.visibleRect.containsRect(pasted), isTrue);
      expect(
        (pasted.center - c.visibleCenter).length,
        lessThan(c.visibleRect.width / 3),
      );
    });

    test('a paste on an empty page lands in the middle', () async {
      final c = s.controller;
      clipboard.setText('Alone');
      final r = await s.pasteOutside();
      final pasted = c.scene.boundsOf(r.pasted.single);
      expect((pasted.center - c.visibleCenter).length, lessThan(1));
    });

    test('paste here by the edge of the view stays inside it', () async {
      final c = s.controller;
      clipboard.setText('Pasted next to the right edge of the screen');
      final v = c.visibleRect;
      final r = await s.pasteOutside(at: Vec2(v.right - 4, v.center.y));
      final pasted = c.scene.boundsOf(r.pasted.single);
      expect(pasted.right, lessThanOrEqualTo(v.right - pasteGap + 0.5));
      expect(pasted.center.y, closeTo(v.center.y, 1));
    });

    test('drops a picture file where it was dropped', () async {
      final before = documentJson(s.document);
      final r = await s.dropOutside(
        OutsideContent(
          items: [
            OutsideItem(
              forms: {'application/octet-stream': tinyPng},
              fileName: 'photo.png',
            ),
          ],
          origin: OutsideOrigin.drop,
        ),
        at: const Vec2(100, 100),
      );
      expect(r.pasted, hasLength(1));
      final image = s.document.allNodes.whereType<ImageNode>().single;
      expect(image.x, closeTo(100, 0.001));
      expect(image.y, closeTo(100, 0.001));
      expectOneUndoStep(before);
    });

    test('a dropped board file is listed to be opened, not pasted', () async {
      final r = await s.dropOutside(
        OutsideContent(
          items: [
            OutsideItem(
              forms: {'application/octet-stream': Uint8List(4)},
              fileName: 'plan.board',
            ),
          ],
          origin: OutsideOrigin.drop,
        ),
        at: Vec2.zero,
      );
      expect(r.pasted, isEmpty);
      expect(r.openAsDocuments.single.fileName, 'plan.board');
    });

    test('text goes to the caret while a text is being edited', () async {
      final id = s.controller.insertShape('basic.rect');
      s.controller.beginTextEdit(id);
      final before = documentJson(s.document);
      clipboard.setText('inline');
      String? inserted;
      final r = await s.pasteOutside(
        insertAtCaret: (text) {
          inserted = text;
          return true;
        },
      );
      expect(r.insertedInline, isTrue);
      expect(inserted, 'inline');
      expect(documentJson(s.document), before);
    });

    test('copying writes the plain text of the selection', () async {
      final id = s.controller.insertShape(
        'basic.rect',
        props: {K.text: RichText.plain('Server').toJson()},
      );
      s.controller.select([id]);
      await s.copySelection();
      expect(clipboard.lastWrite!.plainText, 'Server');
      final own = clipboard.content.items.single.form(OutsideContent.ownType);
      expect(utf8.decode(own!), contains('"nodes"'));
    });
  });
}
