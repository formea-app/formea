library;

import 'package:board_core/board_core.dart';

import '../commands/command.dart';
import '../controller.dart';
import 'page_places.dart';
import 'paper_fit.dart';

const List<String> paperKeys = [
  K.paperW,
  K.paperH,
  K.paper,
  K.bg,
  K.paperAsset,
  K.paperAssetPage,
];

const String pageDeleteLabel = 'Delete page';

const int pageNameLength = 80;

void registerPageCommands(CommandRegistry r) {
  void add(
    String id,
    bool Function(EditorController c) enabled,
    void Function(EditorController c, Object? arg) run,
  ) => r.register(Command(id: id, isEnabled: enabled, run: run));

  bool always(EditorController c) => true;
  bool onSheet(EditorController c) => c.strip != null;
  bool paperish(EditorController c) =>
      c.strip != null || c.profile.id == BoardProfile.notebook;

  add('page.add', always, _addPage);
  add('page.duplicate', paperish, (c, _) => _duplicatePage(c));
  add('page.delete', (c) => c.document.pages.length > 1, (c, _) {
    final pages = c.document.pages;
    final i = c.pageIndex;
    final target = pages[i > 0 ? i - 1 : 1].id;
    final doomed = c.pageId;
    c
      ..pageId = target
      ..apply([DeleteOp(doomed)], label: pageDeleteLabel);
  });
  add('page.clear', (c) => pageClearIds(c).isNotEmpty, (c, _) {
    final doomed = pageClearIds(c);
    if (doomed.isEmpty) return;
    c.apply([for (final id in doomed) DeleteOp(id)], label: pageClearLabel);
  });
  add('page.move', (c) => c.document.pages.length > 1, _movePage);
  add('page.rename', always, _renamePage);
  add('page.setTitle', onSheet, _setTitle);
  add('page.setPaper', paperish, _setPaper);
  add('page.goTo', (c) => c.document.pages.length > 1, (c, arg) {
    final pages = c.document.pages;
    final NodeId? id = switch (arg) {
      final int i when i >= 0 && i < pages.length => pages[i].id,
      final String s when c.document.node(NodeId(s)) is PageNode => NodeId(s),
      _ => null,
    };
    if (id != null) goToPage(c, id);
  });
  add('page.goToLinked', (c) => linkedPageOf(c) != null, (c, _) {
    if (linkedPageOf(c) case final id?) goToPage(c, id);
  });
  add('page.next', (c) => c.pageIndex < c.document.pages.length - 1, (c, _) {
    goToPage(c, c.document.pages[c.pageIndex + 1].id);
  });
  add('page.previous', (c) => c.pageIndex > 0, (c, _) {
    goToPage(c, c.document.pages[c.pageIndex - 1].id);
  });
  add('view.fitWidth', onSheet, (c, _) => c.fitWidth());
  add('view.fitPage', onSheet, (c, _) => c.fitPage());
}

Object? _paperValue(Object? v) => v is ColorValue ? v.toHex() : v;

void _addPage(EditorController c, Object? arg) {
  final doc = c.document;
  final pages = doc.pages;
  final cur = pages[c.pageIndex];
  final d = c.profile.pageDefaults;
  final paper = <String, Object?>{
    if (cur.paperSize != null)
      ...cur.paperProps
    else
      for (final k in paperKeys)
        if (d[k] != null) k: d[k],
  };
  if (arg is Map) {
    for (final k in paperKeys) {
      if (!arg.containsKey(k)) continue;
      final v = _paperValue(arg[k]);
      if (v == null) {
        paper.remove(k);
      } else {
        paper[k] = v;
      }
    }
  }
  final gs = d[K.gridSize];
  final pageId = c.newId();
  final layerId = c.newId(exclude: {pageId});
  c.apply([
    CreateOp(
      pageId,
      NodeKind.page,
      Props({
        ...PageNode.createProps(
          order: ordersAfterCurrentPage(c, 1).single,
          name: freshPageName({
            for (final p in pages) p.name,
          }, pages.length + 1),
          grid: GridKind.fromId(d[K.grid]),
          gridSize: gs is num ? gs.toDouble() : 20,
          snap: d[K.snap] == true,
        ),
        ...paper,
      }),
    ),
    CreateOp(
      layerId,
      NodeKind.layer,
      Props(
        LayerNode.createProps(
          parent: pageId,
          order: FractionalIndex.between(null, null),
          name: 'Layer 1',
        ),
      ),
    ),
  ], label: 'Add page');
  goToPage(c, pageId);
}

void _renamePage(EditorController c, Object? arg) {
  final page = c.document.node(c.pageId);
  if (arg is! String || page is! PageNode) return;
  final name = _oneLine(arg);
  if (name.isEmpty || name == page.name) return;
  c.apply([
    UpdateOp(page.id, {K.name: name}),
  ], label: 'Rename page');
}

void _setTitle(EditorController c, Object? arg) {
  final page = c.document.node(c.pageId);
  if (arg is! String || page is! PageNode) return;
  final title = _oneLine(arg);
  if (title == (page.title ?? '')) return;
  c.apply([
    UpdateOp(page.id, {K.pageTitle: title.isEmpty ? null : title}),
  ], label: 'Page title');
}

String _oneLine(String text) {
  final line = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  return line.length <= pageNameLength
      ? line
      : String.fromCharCodes(line.runes.take(pageNameLength)).trimRight();
}

void _duplicatePage(EditorController c) {
  final doc = c.document;
  final nodes = doc.descendantsOf(c.pageId, includeSelf: true).toList();
  final used = <NodeId>{};
  final remap = <NodeId, NodeId>{};
  for (final n in nodes) {
    final id = c.newId(exclude: used);
    used.add(id);
    remap[n.id] = id;
  }
  Endpoint end(Endpoint e) => switch (e) {
    BoundEndpoint(:final node, :final anchor, :final fallback)
        when remap[node] != null =>
      BoundEndpoint(remap[node]!, anchor: anchor, fallback: fallback),
    _ => e,
  };
  final order = ordersAfterCurrentPage(c, 1).single;
  final ops = <Op>[
    for (final n in nodes)
      CreateOp(
        remap[n.id]!,
        n.kind,
        Props({
          ...n.props.toJson(),
          if (n.id == c.pageId)
            K.order: order
          else if (remap[n.parent] case final p?)
            K.parent: p.value,
          if (n is ConnectorNode) ...{
            K.from: end(n.from).toJson(),
            K.to: end(n.to).toJson(),
          },
        }),
      ),
  ];
  c.apply(ops, label: 'Duplicate page');
  goToPage(c, remap[c.pageId]!);
}

void _movePage(EditorController c, Object? arg) {
  if (arg is! int) return;
  final pages = c.document.pages;
  final i = c.pageIndex;
  final k = arg.clamp(0, pages.length - 1);
  if (k == i) return;
  final others = [...pages]..removeAt(i);
  final before = k > 0 ? others[k - 1].order : null;
  final after = k < others.length ? others[k].order : null;
  final valid =
      (before == null || FractionalIndex.isValid(before)) &&
      (after == null || FractionalIndex.isValid(after)) &&
      (before == null || after == null || before.compareTo(after) < 0);
  if (!valid) return;
  c.apply([
    UpdateOp(c.pageId, {K.order: FractionalIndex.between(before, after)}),
  ], label: 'Move page');
}

void _setPaper(EditorController c, Object? arg) {
  if (arg is! Map) return;
  final patch = <String, Object?>{
    for (final k in paperKeys)
      if (arg.containsKey(k)) k: _paperValue(arg[k]),
  };
  if (patch.isEmpty) return;
  final wasSheet = c.strip != null;
  final page = c.document.node(c.pageId);
  final ops = <Op>[UpdateOp(c.pageId, patch)];
  if (page is PageNode && page.paperSize == null) {
    final paper = _paperSizeAfter(page, patch);
    if (paper != null) ops.addAll(paperFitOps(c, page.id, paper));
  }
  c.apply(ops, label: 'Change paper');
  if (!wasSheet && c.strip != null) c.showPage(c.pageId, fit: true);
}

Vec2? _paperSizeAfter(PageNode page, Map<String, Object?> patch) =>
    PageNode(page.id, page.props.merged(patch)).paperSize;

const String pageClearLabel = 'Clear page';

List<NodeId> pageClearIds(EditorController c) {
  final doc = c.document;
  final page = doc.node(c.pageId);
  if (page is! PageNode) return const [];
  final out = <NodeId>[];
  void take(Node n) {
    if (!doc.isLocked(n.id) && !doc.isHidden(n.id)) out.add(n.id);
  }

  for (final child in doc.childrenOf(page.id)) {
    if (child is LayerNode) {
      if (doc.isLocked(child.id) || doc.isHidden(child.id)) continue;
      doc.childrenOf(child.id).forEach(take);
    } else {
      take(child);
    }
  }
  return out;
}
