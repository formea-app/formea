library;

import 'package:board_core/board_core.dart';

import '../profile.dart';

Vec2 get defaultNotebookPaperSize {
  final d = ProfileSpec.notebook.pageDefaults;
  final w = d[K.paperW];
  final h = d[K.paperH];
  return Vec2(
    w is num ? w.toDouble() : 595.28,
    h is num ? h.toDouble() : 841.89,
  );
}

Document notebookDocument({
  String? title,
  Vec2? size,
  String? paper,
  bool plainPaper = false,
  ColorValue? background,
  String? cover,
  ColorValue? coverColor,
  IdGenerator? ids,
  String pageName = 'Page 1',
  String layerName = 'Layer 1',
}) {
  final gen = ids ?? RandomIdGenerator();
  final pageId = gen.next();
  var layerId = gen.next();
  while (layerId == pageId) {
    layerId = gen.next();
  }
  final defaults = ProfileSpec.notebook.pageDefaults;
  final template = plainPaper
      ? null
      : paper ??
            switch (defaults[K.paper]) {
              final String s => s,
              _ => null,
            };
  final grid = GridKind.fromId(defaults[K.grid]);
  return Document.fromNodes([
    DocNode(
      NodeId.root,
      Props(
        DocNode.createProps(
          title: title,
          profile: BoardProfile.notebook,
          cover: cover,
          coverColor: coverColor,
        ),
      ),
    ),
    PageNode(
      pageId,
      Props(
        PageNode.createProps(
          order: FractionalIndex.between(null, null),
          name: pageName,
          background: background,
          grid: grid,
          paperSize: size ?? defaultNotebookPaperSize,
          paper: template,
        ),
      ),
    ),
    LayerNode(
      layerId,
      Props(
        LayerNode.createProps(
          parent: pageId,
          order: FractionalIndex.between(null, null),
          name: layerName,
        ),
      ),
    ),
  ], ids: gen);
}
