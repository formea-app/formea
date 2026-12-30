library;

import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

Document _doc(List<Map<String, Object?>> pages) => Document.fromNodes([
  DocNode(NodeId.root, Props(DocNode.createProps())),
  for (final (i, p) in pages.indexed)
    PageNode(
      NodeId('page$i'),
      Props({
        ...PageNode.createProps(order: '${i + 1}V', name: 'Page ${i + 1}'),
        ...p,
      }),
    ),
]);

void main() {
  const sheet = {K.paperW: 595, K.paperH: 842};

  test('titles and imported entries, in the order of the pages', () {
    final doc = _doc([
      {...sheet, K.pageTitle: 'Limits'},
      sheet,
      {
        ...sheet,
        K.pageTitle: 'Rules',
        K.data: {
          pageOutlineKey: encodePageOutline([
            (title: 'Rules', depth: 0),
            (title: 'The  chain\nrule', depth: 1),
          ]),
        },
      },
    ]);
    expect(
      [for (final e in documentOutline(doc)) (e.title, e.depth, e.page.value)],
      [
        ('Limits', 0, 'page0'),
        ('Rules', 0, 'page2'),
        ('The chain rule', 1, 'page2'),
      ],
    );
  });

  test('an entry is at most one level under the one before', () {
    final doc = _doc([
      {
        ...sheet,
        K.data: {
          pageOutlineKey: encodePageOutline([
            (title: 'a', depth: 3),
            (title: 'b', depth: 99),
            (title: 'c', depth: -1),
          ]),
        },
      },
    ]);
    expect([for (final e in documentOutline(doc)) e.depth], [0, 1, 0]);
  });

  test('names of canvas pages count only when asked and when several', () {
    final two = _doc([
      const {K.name: 'Plan'},
      const {K.name: 'Detail'},
    ]);
    expect(documentOutline(two), isEmpty);
    expect(
      [for (final e in documentOutline(two, names: true)) e.title],
      ['Plan', 'Detail'],
    );
    expect(documentOutline(_doc([const {}]), names: true), isEmpty);
    expect(documentOutline(_doc([sheet, sheet]), names: true), isEmpty);
  });

  test('what is not an outline reads as none, and limits hold', () {
    for (final raw in ['', '{', '7', '[1,"a",[1],["a",1],[0,""]]']) {
      final doc = _doc([
        {
          ...sheet,
          K.data: {pageOutlineKey: raw},
        },
      ]);
      expect(documentOutline(doc), isEmpty, reason: raw);
    }
    expect(encodePageOutline(const []), isNull);
    final many = _doc([
      {
        ...sheet,
        K.data: {
          pageOutlineKey: encodePageOutline([
            for (var i = 0; i < 500; i++) (title: 'x' * 900, depth: 0),
          ]),
        },
      },
    ]);
    final out = documentOutline(many);
    expect(out, hasLength(outlineEntriesPerPage));
    expect(out.first.title, hasLength(outlineTitleLength));
  });
}
