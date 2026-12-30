library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';

import '../container/board_file.dart';
import 'drawio_aws.dart';
import 'drawio_model.dart';
import 'drawio_original.dart';
import 'drawio_style.dart';
import 'import_warning.dart';

abstract final class DrawioImageLimits {
  static const int maxImageBytes = 32 << 20;

  static const int maxTotalBytes = 256 << 20;
}

final class ImportState {
  ImportState({
    required this.shapes,
    required this.ids,
    Iterable<String> iconIds = const [],
  }) : aws = AwsIconNames(iconIds);

  final ShapeRegistry shapes;

  final IdGenerator ids;

  final AwsIconNames aws;

  final WarningSink warnings = WarningSink();

  final Map<String, AssetBlob> assets = {};

  final Map<String, NodeId> pages = {};

  int imageBytes = 0;
}

final class CellBox {
  const CellBox(this.x, this.y, this.w, this.h);

  final double x;

  final double y;

  final double w;

  final double h;

  CellBox child(RawGeometry g, {required bool parentIsVertex}) {
    if (g.relative && parentIsVertex) {
      final o = g.offset ?? Vec2.zero;
      return CellBox(x + g.x * w + o.x, y + g.y * h + o.y, g.width, g.height);
    }
    return CellBox(x + g.x, y + g.y, g.width, g.height);
  }
}

enum CellOutline { box, ellipse, rhombus }

final class Placed {
  Placed({
    required this.node,
    required this.drawioToPage,
    required this.drawioW,
    required this.drawioH,
    required this.ourToPage,
    required this.ourW,
    required this.ourH,
    required this.bindable,
    this.sideways = false,
    this.flipH = false,
    this.flipV = false,
    this.direction = 0,
    this.anchorsTurn = true,
    this.terminals = const [],
    this.aside = false,
    this.follows = false,
    this.outline = CellOutline.box,
  });

  final NodeId node;

  final Affine2 drawioToPage;

  final double drawioW;

  final double drawioH;

  final Affine2 ourToPage;

  final double ourW;

  final double ourH;

  final bool bindable;

  final bool sideways;

  final bool flipH, flipV;

  final int direction;

  final bool anchorsTurn;

  final CellOutline outline;

  final List<Vec2> terminals;

  final bool follows;

  final bool aside;

  CellBox get box {
    final c = center;
    return CellBox(c.x - drawioW / 2, c.y - drawioH / 2, drawioW, drawioH);
  }

  Placed at(CellBox box) => Placed(
    node: node,
    drawioToPage: Affine2.forBox(x: box.x, y: box.y, w: box.w, h: box.h),
    drawioW: box.w,
    drawioH: box.h,
    ourToPage: ourToPage,
    ourW: ourW,
    ourH: ourH,
    bindable: bindable,
  );

  Vec2 get center => drawioToPage.apply(Vec2(drawioW / 2, drawioH / 2));

  Vec2 _connectionPoint(
    double u,
    double v,
    double dx,
    double dy, {
    required bool perimeter,
  }) {
    final upright = direction % 180 == 90;
    final turn = anchorsTurn ? direction : 0;
    final (w, h) = turn % 180 == 90 ? (drawioH, drawioW) : (drawioW, drawioH);
    var x = u * w + dx - w / 2, y = v * h + dy - h / 2;
    if (!perimeter) {
      if (upright ? flipV : flipH) x = -x;
      if (upright ? flipH : flipV) y = -y;
    }
    (x, y) = switch (turn) {
      90 => (-y, x),
      180 => (-x, -y),
      270 => (y, -x),
      _ => (x, y),
    };
    if (perimeter) {
      final a = x.abs() / (drawioW / 2), b = y.abs() / (drawioH / 2);
      final out = switch (outline) {
        CellOutline.box => 1.0,
        CellOutline.ellipse => math.sqrt(a * a + b * b),
        CellOutline.rhombus => a + b,
      };
      if (out.isFinite && out > 0) (x, y) = (x / out, y / out);
    }
    return Vec2(drawioW / 2 + (flipH ? -x : x), drawioH / 2 + (flipV ? -y : y));
  }

  Vec2 pointAt(
    double u,
    double v,
    double dx,
    double dy, {
    bool perimeter = true,
  }) =>
      drawioToPage.apply(_connectionPoint(u, v, dx, dy, perimeter: perimeter));

  ({Anchor anchor, Vec2 point}) fixed(
    double u,
    double v,
    double dx,
    double dy, {
    bool perimeter = true,
  }) => anchorAt(pointAt(u, v, dx, dy, perimeter: perimeter));

  ({Anchor anchor, Vec2 point}) anchorAt(Vec2 p) {
    var local = ourToPage.inverted()?.apply(p);
    if (local == null || ourW <= 0 || ourH <= 0) {
      return (anchor: const AutoAnchor(), point: p);
    }
    if (terminals.isNotEmpty) {
      final near = local;
      local = terminals.reduce(
        (a, b) => (b - near).length < (a - near).length ? b : a,
      );
      p = ourToPage.apply(local);
    }
    double q(double v) => (v * 10000).roundToDouble() / 10000;
    return (
      anchor: FixedAnchor(q(local.x / ourW), q(local.y / ourH)),
      point: p,
    );
  }
}

final class PageContext {
  PageContext(this.state, this.pageName);

  final ImportState state;

  final String? pageName;

  final Map<String, Placed> placed = {};

  final Map<NodeId, List<Map<String, Object?>>> attached = {};

  void attach(NodeId id, Map<String, Object?> props) =>
      (attached[id] ??= []).add(props);

  final Map<String, RawCell> cells = {};

  ShapeRegistry get shapes => state.shapes;

  final Map<RawCell, DrawioStyle> _styles = Map.identity();

  DrawioStyle styleOf(RawCell cell) =>
      _styles[cell] ??= _styleOf(DrawioStyle.parse(cell.style), cell);

  DrawioStyle _styleOf(DrawioStyle own, RawCell cell) {
    Map<String, String>? found;
    for (final key in const ['fillColor', 'strokeColor', 'fontColor']) {
      final wanted = own[key];
      if (wanted != 'inherit' && wanted != 'swimlane') continue;
      RawCell? around = cells[cell.parent];
      for (var i = 0; around != null && i < _maxAround; i++) {
        final s = DrawioStyle.parse(around.style);
        if (wanted == 'inherit' || s.hasName('swimlane')) {
          final color = s[key];
          if (color != 'inherit' && color != 'swimlane') {
            (found ??= {})[key] = color ?? 'default';
            break;
          }
        }
        around = cells[around.parent];
      }
    }
    return found == null ? own : own.copyWith(found);
  }

  NodeId nextId() => state.ids.next();

  void warn(ImportWarningKind kind, {String detail = '', String? cellId}) =>
      state.warnings.add(kind, detail: detail, page: pageName, cellId: cellId);

  Map<String, String> dataOf(RawCell cell) => {
    for (final MapEntry(:key, :value) in cell.attributes.entries)
      if (key != 'link' && !isDrawioKey(key)) key: value,
    pageLinkKey: ?_pageOf(cell)?.value,
  };

  NodeId? _pageOf(RawCell cell) =>
      state.pages[pageInLink(cell.attributes['link'] ?? '')];

  static const int _maxAround = 64;

  static final RegExp _placeholder = RegExp('%([^%{}\\s"\'=;]+)%');

  String labelOf(RawCell cell) {
    if (!cell.placeholders || !cell.value.contains('%')) return cell.value;
    return cell.value.replaceAllMapped(_placeholder, (m) {
      final name = m[1]!;
      RawCell? around = cell;
      for (var i = 0; around != null && i < _maxAround; i++) {
        final value = around.attributes[name];
        if (value != null) return value;
        around = cells[around.parent];
      }
      return name == 'page' ? pageName ?? m[0]! : m[0]!;
    });
  }

  String? linkOf(RawCell cell) {
    final raw = cell.attributes['link'];
    if (raw == null || raw.isEmpty || _pageOf(cell) != null) return null;
    final safe = sanitizeLink(raw);
    if (safe == null) {
      warn(ImportWarningKind.droppedLink, detail: raw, cellId: cell.id);
    }
    return safe;
  }
}

double normalizeDegrees(double degrees) {
  final r = degrees % 360;
  return r < 0 ? r + 360 : r;
}
