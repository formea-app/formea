library;

import 'package:board_core/board_core.dart';

import '../controller.dart';
import '../profile.dart';
import 'page_places.dart';

const String insertSheetsLabel = 'Insert pages';

final class SheetToInsert {
  const SheetToInsert({
    required this.size,
    required this.asset,
    this.assetPage = 0,
    this.data,
  });

  final Vec2 size;

  final String asset;

  final int assetPage;

  final Map<String, String>? data;
}

List<NodeId> insertSheets(EditorController c, List<SheetToInsert> sheets) {
  if (sheets.isEmpty) return const [];
  final pages = c.document.pages;
  final orders = ordersAfterCurrentPage(c, sheets.length);
  final names = <String?>{for (final p in pages) p.name};
  final used = <NodeId>{};
  NodeId fresh() {
    final id = c.newId(exclude: used);
    used.add(id);
    return id;
  }

  final grid = GridKind.fromId(ProfileSpec.notebook.pageDefaults[K.grid]);
  final ids = <NodeId>[];
  final ops = <Op>[];
  for (var i = 0; i < sheets.length; i++) {
    final s = sheets[i];
    final id = fresh();
    final name = freshPageName(names, pages.length + i + 1);
    names.add(name);
    ids.add(id);
    ops
      ..add(
        CreateOp(
          id,
          NodeKind.page,
          Props(
            PageNode.createProps(
              order: orders[i],
              name: name,
              grid: grid,
              paperSize: s.size,
              paperAsset: s.asset,
              paperAssetPage: s.assetPage,
              data: s.data,
            ),
          ),
        ),
      )
      ..add(
        CreateOp(
          fresh(),
          NodeKind.layer,
          Props(
            LayerNode.createProps(
              parent: id,
              order: FractionalIndex.between(null, null),
              name: 'Layer 1',
            ),
          ),
        ),
      );
  }
  c.apply(ops, label: insertSheetsLabel);
  goToPage(c, ids.first);
  return ids;
}
