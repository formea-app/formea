library;

import 'package:board_core/board_core.dart';

import '../container/board_file.dart';
import 'node_json.dart';
import 'outside_content.dart';
import 'outside_limits.dart';
import 'outside_notice.dart';
import 'outside_plan.dart';
import 'plan_layout.dart';
import 'remote.dart';

final class PlanPiece {
  const PlanPiece({required this.nodes, required this.size, this.text});

  final List<Json> nodes;

  final PieceSize size;

  final String? text;
}

final class PlanBuilder {
  PlanBuilder({required this.options, required this.shapes});

  final OutsideOptions options;

  final ShapeRegistry shapes;

  final NoticeSink notices = NoticeSink();

  final List<PlanPiece> _pieces = [];
  final Map<String, AssetBlob> _assets = {};
  final Set<String> _borrowed = {};
  final List<RemoteImage> _remote = [];
  final List<OutsideItem> _documents = [];

  final Set<String> _placedIds = {};

  final Set<String> _reservedIds = {};
  int _nextId = 0;
  int _pictures = 0;
  int _storedBytes = 0;

  String newId() {
    String id;
    do {
      id = 'outside${++_nextId}';
    } while (_placedIds.contains(id) || _reservedIds.contains(id));
    _reservedIds.add(id);
    return id;
  }

  bool takePicture() {
    if (_pictures >= OutsideLimits.maxPictures) {
      notices.add(OutsideNoticeKind.tooManyPictures);
      return false;
    }
    _pictures++;
    return true;
  }

  bool addAsset(AssetBlob asset) {
    if (_assets.containsKey(asset.id)) return true;
    if (_storedBytes + asset.bytes.length > OutsideLimits.maxPasteBytes) {
      notices.add(OutsideNoticeKind.pasteTooLarge);
      return false;
    }
    _storedBytes += asset.bytes.length;
    _assets[asset.id] = asset;
    return true;
  }

  void borrowAssets(Iterable<String> ids) => _borrowed.addAll(ids);

  void addRemote(RemoteImage image) => _remote.add(image);

  void openAsDocument(OutsideItem item) => _documents.add(item);

  void addPiece(PlanPiece piece) {
    if (piece.nodes.isEmpty) return;
    final renames = <String, String>{};
    for (final n in piece.nodes) {
      final id = n[K.id];
      if (id is String && _placedIds.contains(id) && !renames.containsKey(id)) {
        renames[id] = newId();
      }
    }
    final nodes = [for (final n in piece.nodes) renameNodeJson(n, renames)];
    for (final n in nodes) {
      if (n[K.id] case final String id) _placedIds.add(id);
    }
    _pieces.add(PlanPiece(nodes: nodes, size: piece.size, text: piece.text));
  }

  List<PlanPiece> get pieces => List.unmodifiable(_pieces);

  OutsidePlan build(List<OutsideDecision> decisions) {
    final offsets = layoutBlocks(
      [for (final p in _pieces) PlanBlock.single(p.size)],
      rowWidth: effectiveMaxTextWidth(options) * 2,
      gap: OutsideLimits.pieceGap,
    );
    final nodes = <Json>[
      for (var i = 0; i < _pieces.length; i++)
        for (final n in _pieces[i].nodes)
          if (cleanJson(translateNodeJson(n, offsets[i].x, offsets[i].y))
              case final Json clean)
            clean,
    ];
    final texts = [for (final p in _pieces) p.text];
    final textOnly =
        texts.isNotEmpty &&
        texts.every((t) => t != null) &&
        _remote.isEmpty &&
        _documents.isEmpty;
    final ids = _assets.keys.toList()..sort();
    final borrowed = _borrowed.where((id) => !_assets.containsKey(id)).toList()
      ..sort();
    return OutsidePlan(
      nodes: nodes,
      assets: {for (final id in ids) id: _assets[id]!},
      borrowedAssets: borrowed,
      remote: _remote,
      openAsDocuments: _documents,
      inlineText: textOnly ? RichText.plain(texts.join('\n')) : null,
      notices: notices.toList(),
      decisions: decisions,
    );
  }
}

double effectiveMaxTextWidth(OutsideOptions options) {
  final w = options.maxTextWidth;
  return w.isFinite && w > 0 ? w : OutsideLimits.defaultMaxTextWidth;
}
