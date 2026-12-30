library;

import 'dart:typed_data';

import 'package:board_core/board_core.dart';

import '../container/asset_refs.dart';
import '../container/board_codec.dart';
import '../container/board_file.dart';
import '../outside/sniff/sniff_image.dart';
import '../svg/export_options.dart';

final DateTime _noTime = DateTime.utc(2000);

Uint8List? carriedPage(
  SceneGeometry scene,
  NodeId page, {
  Map<String, AssetBlob> assets = const {},
  Map<BackdropRef, Uint8List> backdrops = const {},
  Set<String> without = const {},
}) {
  final doc = scene.document;
  final from = doc.node(page);
  if (from is! PageNode) return null;
  final area = from.paperRect ?? scene.boundsOf(page);
  final kept = <NodeId>{page};
  for (final id in scene.nodesInRect(page, area)) {
    for (Node? n = doc.node(id); n != null && kept.add(n.id);) {
      n = n.parent == null ? null : doc.node(n.parent!);
    }
  }
  if (kept.length == 1 && from.paperRect == null) return null;
  kept.remove(NodeId.root);
  for (final n in doc.childrenOf(page)) {
    if ((n is LayerNode || n is SceneNode) && !doc.isHidden(n.id)) {
      kept.add(n.id);
    }
  }

  final all = {...assets};
  final file = Document.fromNodes([
    Node.decode(
      NodeId.root,
      NodeKind.doc,
      Props(DocNode.createProps(profile: doc.root.profile)),
    ),
    for (final id in kept)
      switch (doc.node(id)!) {
        final PageNode n => _page(n, backdrops, all),
        final ConnectorNode n => _connector(n, scene, kept),
        final n => n,
      },
  ]);
  return BoardCodec.encode(
    file,
    assets: {
      for (final e in usedAssetBlobs(file, all).entries)
        if (!without.contains(e.key))
          e.key: AssetBlob(id: e.key, mime: e.value.mime, bytes: e.value.bytes),
    },
    modifiedAt: _noTime,
  );
}

PageNode _page(
  PageNode n,
  Map<BackdropRef, Uint8List> backdrops,
  Map<String, AssetBlob> assets,
) {
  final asset = n.paperAsset;
  final picture = asset == null
      ? null
      : backdrops[BackdropRef(asset, n.paperAssetPage)];
  AssetBlob? blob;
  if (picture != null) {
    blob = AssetBlob.fromBytes(
      picture,
      mime: sniffImage(picture)?.type.mime ?? 'image/png',
    );
    assets[blob.id] = blob;
  }
  return n.patched({
        K.recordings: null,
        K.paperAsset: blob?.id,
        K.paperAssetPage: null,
      })
      as PageNode;
}

ConnectorNode _connector(
  ConnectorNode n,
  SceneGeometry scene,
  Set<NodeId> kept,
) {
  Object? end(Endpoint e, {required bool start}) =>
      e is BoundEndpoint && !kept.contains(e.node)
      ? FreeEndpoint(scene.endpointPosition(n.id, start: start)).toJson()
      : n.props[start ? K.from : K.to];
  return n.patched({
        K.from: end(n.from, start: true),
        K.to: end(n.to, start: false),
      })
      as ConnectorNode;
}
