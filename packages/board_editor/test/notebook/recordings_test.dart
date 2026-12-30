import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import '../support/notebook_rig.dart';

StoredAsset sound(String id) => StoredAsset(
  id: id,
  bytes: Uint8List.fromList([1, 2, 3]),
  mime: 'audio/mp4',
);

void main() {
  test('a recording is kept with its page in one undo step', () {
    final c = notebookRig().c;
    final page = c.pageId;
    expect(
      addPageRecording(c, page, sound('s1'), durationMs: 4200, startedAtMs: 99),
      isTrue,
    );
    PageNode node() => c.document.node(page)! as PageNode;
    expect(node().recordings, [
      const PageRecording(asset: 's1', durationMs: 4200, startedAtMs: 99),
    ]);
    expect(c.assets.contains('s1'), isTrue);

    c.undo();
    expect(node().recordings, isEmpty);
    expect(c.assets.contains('s1'), isTrue, reason: 'redo needs the bytes');
    c.redo();
    expect(node().recordings.single.asset, 's1');
  });

  test('the same sound is not added twice, nor to something else', () {
    final c = notebookRig().c;
    final page = c.pageId;
    addPageRecording(c, page, sound('s1'), durationMs: 1, startedAtMs: 1);
    expect(
      addPageRecording(c, page, sound('s1'), durationMs: 1, startedAtMs: 1),
      isFalse,
    );
    final layer = c.document.childrenOf(page).first.id;
    expect(
      addPageRecording(c, layer, sound('s2'), durationMs: 1, startedAtMs: 1),
      isFalse,
    );
    expect(c.assets.contains('s2'), isFalse);
  });

  test('removing a recording is undoable and leaves the others', () {
    final c = notebookRig().c;
    final page = c.pageId;
    addPageRecording(c, page, sound('s1'), durationMs: 1, startedAtMs: 1);
    addPageRecording(c, page, sound('s2'), durationMs: 2, startedAtMs: 2);
    PageNode node() => c.document.node(page)! as PageNode;

    expect(removePageRecording(c, page, 's1'), isTrue);
    expect([for (final r in node().recordings) r.asset], ['s2']);
    expect(removePageRecording(c, page, 'nope'), isFalse);
    expect(removePageRecording(c, page, 's2'), isTrue);
    expect(node().props.has(K.recordings), isFalse);

    c
      ..undo()
      ..undo();
    expect([for (final r in node().recordings) r.asset], ['s1', 's2']);
  });

  test('a new or duplicated page does not inherit the recordings', () {
    final c = notebookRig().c;
    addPageRecording(c, c.pageId, sound('s1'), durationMs: 1, startedAtMs: 1);
    c.run('page.add');
    expect((c.document.node(c.pageId)! as PageNode).recordings, isEmpty);
  });
}
