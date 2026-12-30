library;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart' show customShapeAssetOf;

import 'board_file.dart';

Iterable<String> nodeAssetIds(Node node) sync* {
  switch (node) {
    case ImageNode(:final asset?):
      yield asset;
    case PageNode(:final paperAsset, :final recordings):
      if (paperAsset != null) yield paperAsset;
      for (final r in recordings) {
        yield r.asset;
      }
    case ShapeNode(:final shape):
      if (customShapeAssetOf(shape) case final asset?) yield asset;
    default:
  }
}

List<String> referencedAssetIds(Document document) {
  final out = <String>{};
  for (final n in document.allNodes) {
    for (final id in nodeAssetIds(n)) {
      if (isAssetId(id)) out.add(id);
    }
  }
  return out.toList(growable: false)..sort();
}

Map<String, AssetBlob> usedAssetBlobs(
  Document document,
  Map<String, AssetBlob> assets,
) => {for (final id in referencedAssetIds(document)) id: ?assets[id]};
