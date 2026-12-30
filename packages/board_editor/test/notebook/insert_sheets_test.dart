import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:test/test.dart';

import '../support/notebook_rig.dart';
import '../support/test_rig.dart';

List<NodeId> pageIds(EditorController c) => [
  for (final p in c.document.pages) p.id,
];

List<SheetToInsert> pdf(int pages) => [
  for (var i = 0; i < pages; i++)
    SheetToInsert(size: const Vec2(612, 792), asset: 'sha', assetPage: i),
];

void main() {
  test(
    'sheets go in after the current page, in order, and the first shows',
    () {
      final c = notebookRig().c..pageId = rigSheets[1];
      final ids = insertSheets(c, pdf(30));
      expect(ids, hasLength(30));
      expect(pageIds(c), [rigSheets[0], rigSheets[1], ...ids, rigSheets[2]]);
      expect(c.pageId, ids.first);
      for (var i = 0; i < ids.length; i++) {
        final p = c.document.node(ids[i])! as PageNode;
        expect(p.paperSize, const Vec2(612, 792));
        expect((p.paperAsset, p.paperAssetPage), ('sha', i));
        expect(p.paper, isNull);
        expect(
          c.document.childrenOf(p.id).whereType<LayerNode>(),
          hasLength(1),
        );
      }
    },
  );

  test('one undo takes them all out, and one redo brings them back', () {
    final c = notebookRig().c..pageId = rigSheets[1];
    final before = pageIds(c);
    final ids = insertSheets(c, pdf(4));
    c.undo();
    expect(pageIds(c), before);
    expect(before, contains(c.pageId));
    c.redo();
    expect(pageIds(c), hasLength(before.length + 4));
    expect(pageIds(c), containsAll(ids));
  });

  test('every page has a name of its own', () {
    final c = notebookRig().c;
    insertSheets(c, pdf(3));
    insertSheets(c, pdf(3));
    final names = [for (final p in c.document.pages) p.name];
    expect(names.toSet(), hasLength(names.length), reason: '$names');
  });

  test('pages whose orders cannot be told apart get the sheets at the end', () {
    final c = notebookRig().c;
    c
      ..apply([
        for (final id in rigSheets) UpdateOp(id, {K.order: 'V'}),
      ])
      ..pageId = c.document.pages.first.id;
    final ids = insertSheets(c, pdf(3));
    expect(pageIds(c).sublist(3), ids);
  });

  test('nothing to insert changes nothing', () {
    final c = notebookRig().c;
    final revision = c.document.revision;
    expect(insertSheets(c, const []), isEmpty);
    expect(c.document.revision, revision);
  });

  test('a canvas page gets them too, and the first is shown to read', () {
    final c = TestRig().c;
    final canvas = c.pageId;
    final ids = insertSheets(c, pdf(2));
    expect(pageIds(c), [canvas, ...ids]);
    expect(c.strip, isNotNull);
  });
}
