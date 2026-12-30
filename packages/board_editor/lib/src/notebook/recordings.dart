library;

import 'package:board_core/board_core.dart';

import '../assets.dart';
import '../controller.dart';

bool addPageRecording(
  EditorController c,
  NodeId pageId,
  StoredAsset sound, {
  required int durationMs,
  required int startedAtMs,
}) {
  final page = c.document.node(pageId);
  if (page is! PageNode) return false;
  final next = PageRecording.withAdded(
    page.props[K.recordings],
    PageRecording(
      asset: sound.id,
      durationMs: durationMs < 0 ? 0 : durationMs,
      startedAtMs: startedAtMs,
    ),
  );
  if (next == null) return false;
  c.assets.put(sound);
  c.apply([
    UpdateOp(pageId, {K.recordings: next}),
  ], label: 'Add recording');
  return true;
}

bool removePageRecording(EditorController c, NodeId pageId, String asset) {
  final page = c.document.node(pageId);
  if (page is! PageNode) return false;
  final stored = page.props[K.recordings];
  final next = PageRecording.withRemoved(stored, asset);
  if (identical(next, stored)) return false;
  c.apply([
    UpdateOp(pageId, {K.recordings: next}),
  ], label: 'Delete recording');
  return true;
}
