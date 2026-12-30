library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_io/board_io.dart';

typedef AssetLookup = StoredAsset? Function(String id);

typedef CaretInserter = bool Function(String text);

final class OutsideResult {
  const OutsideResult({
    this.pasted = const [],
    this.notices = const [],
    this.openAsDocuments = const [],
    this.insertedInline = false,
  });

  static const OutsideResult none = OutsideResult();

  final List<NodeId> pasted;

  final List<OutsideNotice> notices;

  final List<OutsideItem> openAsDocuments;

  final bool insertedInline;
}

OutsideOptions outsideOptions(
  EditorController c, {
  bool plainTextOnly = false,
}) {
  final spec = c.profile;
  final visible = c.visibleRect;
  return OutsideOptions(
    viewportWidth: visible.width,
    viewportHeight: visible.height,
    profile: spec.id,
    plainTextOnly: plainTextOnly,
    textProps: {
      ...spec.style.propsFor(StyleRole.text),
      K.fontSize: spec.style.textFontSize,
    },
    measurer: c.scene.textMeasurer,
  );
}

final class PasteRepeat {
  int _hash = 0;
  Vec2? _anchor;
  int _count = 0;

  Vec2 offsetFor(List<Json> nodes, Vec2 anchor) {
    final h = jsonHash(nodes);
    if (h == _hash && _anchor == anchor) {
      _count++;
    } else {
      _hash = h;
      _anchor = anchor;
      _count = 0;
    }
    return const Vec2(duplicateOffset, duplicateOffset) * _count.toDouble();
  }
}

Vec2 outsideLandingCenter(
  EditorController c,
  List<Json> nodes, {
  required bool drop,
  Vec2? at,
}) {
  final bounds = payloadBounds([for (final j in nodes) ?Node.tryFromJson(j)]);
  if (drop && at != null) {
    return bounds == null ? at : at + bounds.center;
  }
  if (at != null) {
    return bounds == null ? at : keptInView(c, at, bounds.width, bounds.height);
  }
  final pointer = c.lastPointerPage;
  final anchor = pointer != null && c.visibleRect.contains(pointer)
      ? pointer
      : c.visibleCenter;
  if (bounds == null) return anchor;
  return freeSpotNear(c, anchor, bounds.width, bounds.height);
}

Vec2 keptInView(EditorController c, Vec2 center, double w, double h) {
  final v = c.visibleRect.inflate(-pasteGap);
  double along(double p, double size, double lo, double hi) {
    if (size >= hi - lo) return (lo + hi) / 2;
    return p.clamp(lo + size / 2, hi - size / 2);
  }

  return Vec2(
    along(center.x, w, v.left, v.right),
    along(center.y, h, v.top, v.bottom),
  );
}

const double pasteGap = placementGap;

String selectionPlainText(EditorController c, Iterable<NodeId> ids) {
  final found = <(Rect2, String)>[];
  final seen = <NodeId>{};
  for (final root in ids) {
    for (final n in c.document.descendantsOf(root, includeSelf: true)) {
      if (!seen.add(n.id)) continue;
      final texts = switch (n) {
        ShapeNode() => [n.text.plainText],
        ConnectorNode() => [
          n.textStart.plainText,
          n.text.plainText,
          n.textEnd.plainText,
        ],
        _ => const <String>[],
      };
      final joined = texts.where((t) => t.trim().isNotEmpty).join(' ');
      if (joined.isEmpty) continue;
      final b = c.scene.boundsOf(n.id);
      found.add((b, joined));
    }
  }
  found.sort((a, b) {
    final dy = a.$1.top.compareTo(b.$1.top);
    return dy != 0 ? dy : a.$1.left.compareTo(b.$1.left);
  });
  return found.map((e) => e.$2).join('\n');
}
