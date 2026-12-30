library;

import 'package:board_core/board_core.dart';

import '../controller.dart';

void goToPage(EditorController c, NodeId id) {
  final p = c.document.node(id);
  if (p is! PageNode) return;
  if (p.paperSize == null) {
    c.pageId = id;
    return;
  }
  c.showPage(id, fit: c.strip == null);
}

String? webLinkOf(EditorController c) => c.selection.ids.length == 1
    ? c.document.node(c.selection.ids.first)?.link
    : null;

NodeId? linkedPageOf(EditorController c, [NodeId? id]) {
  final node =
      id ?? (c.selection.ids.length == 1 ? c.selection.ids.first : null);
  final page = node == null ? null : c.document.node(node)?.linkedPage;
  return page != null && c.document.node(page) is PageNode ? page : null;
}

List<String> ordersAfterCurrentPage(EditorController c, int count) {
  final pages = c.document.pages;
  final i = c.pageIndex;
  final next = i + 1 < pages.length ? pages[i + 1].order : null;
  final cur = pages[i].order;
  final room =
      FractionalIndex.isValid(cur) &&
      (next == null ||
          (FractionalIndex.isValid(next) && cur.compareTo(next) < 0));
  if (room) return FractionalIndex.nBetween(cur, next, count);
  final first = c.document.orderAtEnd(NodeId.root);
  return [first, ...FractionalIndex.nBetween(first, null, count - 1)];
}

String freshPageName(Set<String?> taken, int from) {
  var n = from;
  while (taken.contains('Page $n')) {
    n++;
  }
  return 'Page $n';
}
