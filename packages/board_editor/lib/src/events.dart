library;

import 'package:board_core/board_core.dart';

import 'clipboard.dart';

extension type const EditorChange(int bits) implements Object {
  static const EditorChange none = EditorChange(0);

  static const EditorChange document = EditorChange(1);

  static const EditorChange selection = EditorChange(2);

  static const EditorChange camera = EditorChange(4);

  static const EditorChange tool = EditorChange(8);

  static const EditorChange overlay = EditorChange(16);

  static const EditorChange settings = EditorChange(32);

  static const EditorChange textEdit = EditorChange(64);

  static const EditorChange page = EditorChange(128);

  static const EditorChange pointerKind = EditorChange(256);

  static const EditorChange all = EditorChange(511);

  bool has(EditorChange other) => bits & other.bits != 0;

  EditorChange operator |(EditorChange other) =>
      EditorChange(bits | other.bits);

  bool get isEmpty => bits == 0;
}

sealed class EditorRequest {
  const EditorRequest();
}

final class ContextMenuRequest extends EditorRequest {
  const ContextMenuRequest({
    required this.screenPosition,
    required this.pagePosition,
    this.target,
  });

  final Vec2 screenPosition;

  final Vec2 pagePosition;

  final NodeId? target;
}

final class OpenLinkRequest extends EditorRequest {
  const OpenLinkRequest(this.url);

  final String url;
}

final class ClipboardWriteRequest extends EditorRequest {
  const ClipboardWriteRequest(this.payload);

  final ClipboardPayload payload;
}

final class HistoryNoticeRequest extends EditorRequest {
  const HistoryNoticeRequest(this.drop);

  final HistoryDrop drop;

  bool get isUndo => drop.isUndo;
}

final class ContentsDeletedRequest extends EditorRequest {
  const ContentsDeletedRequest(this.count);

  final int count;
}

const String deleteWithContentsLabel = 'Delete with contents';

final class QuickInsertRequest extends EditorRequest {
  const QuickInsertRequest({
    required this.screenPosition,
    required this.pagePosition,
    this.from,
  });

  final Vec2 screenPosition;

  final Vec2 pagePosition;

  final Endpoint? from;

  bool get withConnector => from != null;
}

enum HapticKind { snap, menu }

final class PenPaletteRequest extends EditorRequest {
  const PenPaletteRequest();
}

final class RestHandRequest extends EditorRequest {
  const RestHandRequest();
}

final class HapticRequest extends EditorRequest {
  const HapticRequest(this.kind);

  final HapticKind kind;
}
