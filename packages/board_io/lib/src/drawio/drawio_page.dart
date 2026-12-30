library;

import 'dart:convert';

import 'package:board_core/board_core.dart';

import 'drawio_compartments.dart';
import 'drawio_context.dart';
import 'drawio_edges.dart';
import 'drawio_icons.dart';
import 'drawio_images.dart';
import 'drawio_labels.dart';
import 'drawio_lanes.dart';
import 'drawio_model.dart';
import 'drawio_original.dart';
import 'drawio_shapes.dart';
import 'drawio_style.dart';
import 'drawio_vertices.dart';
import 'drawio_walls.dart';
import 'drawio_way.dart';
import 'drawio_xml.dart';
import 'export/drawio_looks.dart';
import 'import_warning.dart';

Map<String, Object?> buildPage(
  RawPage page,
  NodeId pageId,
  ImportState state,
  List<Node> out,
) {
  final builder = _PageBuilder(page, pageId, PageContext(state, page.name))
    ..build(out);
  return builder.pageProps;
}

final class _Entry {
  _Entry(this.id, this.kind, this.props);

  final NodeId id;
  final String kind;
  Map<String, Object?> props;

  RawCell? cell;

  CellBox box = _PageBuilder._origin;
  Vec2 frame = Vec2.zero;

  List<RawCell> merged = const [];

  final List<PassedCell> through = [];

  String? partOf;
  bool isLabel = false;

  bool labelApart = false;
  int pieces = 0;
}

final class _PendingEdge {
  _PendingEdge(this.entry, this.cell, this.origin, this.labels, this.hidden);

  final _Entry entry;
  final RawCell cell;
  final Vec2 origin;
  final List<RawCell> labels;
  final bool hidden;
}

typedef _Work = ({
  RawCell cell,
  NodeId parent,
  CellBox frame,
  bool frameIsVertex,
  bool hidden,
});

final class _PageBuilder {
  _PageBuilder(this.page, this.pageId, this.ctx);

  final RawPage page;
  final NodeId pageId;
  final PageContext ctx;

  final Map<String, List<RawCell>> _children = {};
  final Set<String> _visited = {};
  final Map<NodeId, List<_Entry>> _siblings = {};
  final Map<NodeId, _Entry> _entries = {};
  final List<_PendingEdge> _edges = [];
  final List<_Work> _stack = [];
  NodeId? _firstLayer;

  static const CellBox _origin = CellBox(0, 0, 0, 0);

  void build(List<Node> out) {
    for (final c in page.cells) {
      if (ctx.cells.containsKey(c.id)) {
        ctx.warn(
          ImportWarningKind.misplacedCell,
          detail: 'duplicate id',
          cellId: c.id,
        );
        continue;
      }
      ctx.cells[c.id] = c;
      final p = c.parent;
      if (p != null && p.isNotEmpty) (_children[p] ??= []).add(c);
    }
    RawCell? root;
    for (final c in page.cells) {
      if ((c.parent == null || c.parent!.isEmpty) &&
          !c.vertex &&
          !c.edge &&
          identical(ctx.cells[c.id], c)) {
        root = c;
        break;
      }
    }
    final background = parseDrawioColor(page.modelAttributes['background']);
    final gridOn = page.modelAttributes['grid'] != '0';
    final gridSize = double.tryParse(page.modelAttributes['gridSize'] ?? '');
    _pageProps = {
      if (background.kind == ColorKind.value) K.bg: background.color!.toHex(),
      K.grid: gridOn ? GridKind.lines.id : GridKind.none.id,
      if (gridSize != null &&
          gridSize > 0 &&
          gridSize.isFinite &&
          gridSize != 20)
        K.gridSize: jsonNum(gridSize),
      if (gridOn) K.snap: true,
    };

    if (root != null) {
      _visited.add(root.id);
      final loose = <RawCell>[];
      for (final c in _children[root.id] ?? const <RawCell>[]) {
        if (c.vertex || c.edge) {
          loose.add(c);
          continue;
        }
        final s = ctx.styleOf(c);
        _tellHidden(c);
        final layer = _add(
          pageId,
          NodeKind.layer,
          LayerNode.createProps(
            name: c.value.isEmpty ? null : c.value,
            hidden: !c.visible,
            locked: s.flag('locked'),
            data: ctx.dataOf(c),
          ),
        );
        _entries[layer]!.cell = c;
        _firstLayer ??= layer;
        _visited.add(c.id);
        _push(_children[c.id] ?? const [], layer, _origin, false, false);
        _drain();
      }
      if (loose.isNotEmpty) {
        _push(loose, _layer(), _origin, false, false);
        _drain();
      }
    }
    for (final c in page.cells) {
      if (_visited.contains(c.id) || !identical(ctx.cells[c.id], c)) continue;
      ctx.warn(ImportWarningKind.misplacedCell, detail: 'parent', cellId: c.id);
      _push([c], _layer(), _origin, false, false);
      _drain();
    }
    _layer();

    for (final e in _edges) {
      e.entry.props = edgeProps(
        ctx,
        e.cell,
        e.origin,
        e.labels,
        hidden: e.hidden,
        isEdge: (id) => ctx.cells[id]?.edge ?? false,
      );
    }
    _emit(out);
    _pageProps[K.data] = {
      originalPageKey: OriginalPage(
        diagram: page.attributes,
        model: page.modelAttributes,
        file: page.fileAttributes,
        root: root?.piece?.toString(),
        digests: digestsOf(
          Node.decode(pageId, NodeKind.page, Props(_pageProps)),
        ),
      ).encode(),
    };
  }

  Map<String, Object?> get pageProps => _pageProps;
  Map<String, Object?> _pageProps = {};

  NodeId _layer() =>
      _firstLayer ??= _add(pageId, NodeKind.layer, LayerNode.createProps());

  NodeId _add(NodeId parent, String kind, Map<String, Object?> props) {
    final id = ctx.nextId();
    _put(parent, _Entry(id, kind, props));
    return id;
  }

  void _put(NodeId parent, _Entry entry) {
    (_siblings[parent] ??= []).add(entry);
    _entries[entry.id] = entry;
  }

  void _keep(
    NodeId id,
    _Work w,
    CellBox box, [
    List<RawCell> merged = const [],
  ]) {
    if (_isOurs(w.cell, merged)) return;
    _entries[id]!
      ..cell = w.cell
      ..box = box
      ..frame = Vec2(w.frame.x, w.frame.y)
      ..merged = merged;
  }

  bool _isOurs(RawCell c, List<RawCell> merged) {
    final s = ctx.styleOf(c);
    return s[formeaShapeKey] != null ||
        s[formeaInkKey] != null ||
        s[formeaWayKey] != null && !s.flag(formeaKeptKey) ||
        merged.any((k) => ctx.styleOf(k)[formeaLabelKey] == 'joint');
  }

  void _pass(RawCell c, NodeId holder, CellBox box, {bool labelApart = false}) {
    final to = _entries[holder]!;
    to.through.add((
      xml: '${c.piece ?? ''}',
      x: box.x - to.box.x,
      y: box.y - to.box.y,
      labelApart: labelApart,
      held: _children[c.id]?.isNotEmpty ?? false,
    ));
  }

  void _addPart(
    NodeId parent,
    Map<String, Object?> props,
    RawCell c,
    _Entry? owner, {
    required bool isLabel,
  }) {
    final id = _add(parent, NodeKind.shape, props);
    if (owner != null && owner.cell == null) return;
    _entries[id]!
      ..partOf = c.id
      ..isLabel = isLabel;
    if (isLabel) {
      owner?.labelApart = true;
    } else {
      owner?.pieces++;
    }
  }

  void _push(
    List<RawCell> cells,
    NodeId parent,
    CellBox frame,
    bool frameIsVertex,
    bool hidden,
  ) {
    for (var i = cells.length - 1; i >= 0; i--) {
      final c = cells[i];
      if (!_visited.add(c.id)) continue;
      _stack.add((
        cell: c,
        parent: parent,
        frame: frame,
        frameIsVertex: frameIsVertex,
        hidden: hidden,
      ));
    }
  }

  void _tellHidden(RawCell c) {
    if (!c.visible) ctx.warn(ImportWarningKind.hiddenContent, cellId: c.id);
  }

  void _drain() {
    while (_stack.isNotEmpty) {
      final w = _stack.removeLast();
      final c = w.cell;
      if (!w.hidden) _tellHidden(c);
      if (c.edge) {
        _edge(w);
      } else if (c.vertex) {
        _vertex(w);
      } else {
        _pass(c, w.parent, w.frame);
        _push(
          _children[c.id] ?? const [],
          w.parent,
          w.frame,
          w.frameIsVertex,
          w.hidden,
        );
      }
    }
  }

  void _edge(_Work w) {
    final c = w.cell;
    final labels = <RawCell>[], inside = <RawCell>[];
    for (final k in _children[c.id] ?? const <RawCell>[]) {
      _visited.add(k.id);
      inside.add(k);
      if (k.vertex) {
        labels.add(k);
      } else {
        ctx.warn(
          ImportWarningKind.droppedContent,
          detail: 'edge child',
          cellId: k.id,
        );
      }
    }
    final entry = _Entry(ctx.nextId(), NodeKind.connector, const {});
    _put(w.parent, entry);
    _keep(entry.id, w, _origin, inside);
    _edges.add(
      _PendingEdge(
        entry,
        c,
        Vec2(w.frame.x, w.frame.y),
        labels,
        w.hidden || !c.visible,
      ),
    );
  }

  void _vertex(_Work w) {
    final c = w.cell;
    final s = ctx.styleOf(c);
    final box = w.frame.child(
      c.geometry ?? RawGeometry(),
      parentIsVertex: w.frameIsVertex,
    );
    final kids = _children[c.id] ?? const <RawCell>[];
    final name = ownShapeOf(ctx, s) != null ? 'rectangle' : drawioShapeName(s);
    final hidden = w.hidden || !c.visible;
    final hideKids = c.collapsed && kids.isNotEmpty;
    if (hideKids) {
      ctx.warn(
        ImportWarningKind.unsupportedStyle,
        detail: 'collapsed',
        cellId: c.id,
      );
    }

    if (name == 'group') {
      final label = cellText(ctx, c, s);
      if (kids.isEmpty && label.isEmpty) return _pass(c, w.parent, box);
      final id = _add(
        w.parent,
        NodeKind.group,
        GroupNode.createProps(
          hidden: hidden,
          locked: s.flag('locked'),
          link: ctx.linkOf(c),
          data: ctx.dataOf(c),
        ),
      );
      _placeUnbindable(c, id, box);
      _keep(id, w, box);
      if (!label.isEmpty) {
        final vis = visualOf(ctx, c, s, name);
        _addPart(
          id,
          labelProps(s, vis, label, box, hidden: hideKids),
          c,
          _entries[id],
          isLabel: true,
        );
      }
      _push(kids, id, box, true, hideKids);
      return;
    }
    if (isCorneredWall(ctx, name)) {
      final id = _add(
        w.parent,
        NodeKind.group,
        GroupNode.createProps(
          hidden: hidden,
          locked: s.flag('locked'),
          link: ctx.linkOf(c),
          data: ctx.dataOf(c),
        ),
      );
      _placeUnbindable(c, id, box);
      _keep(id, w, box);
      for (final wall in wallProps(ctx, c, s, name, box, hidden: false)) {
        _addPart(id, wall, c, _entries[id], isLabel: false);
      }
      final label = cellText(ctx, c, s);
      if (!label.isEmpty) {
        final vis = visualOf(ctx, c, s, name);
        _addPart(
          id,
          labelProps(s, vis, label, box),
          c,
          _entries[id],
          isLabel: true,
        );
      }
      _push(kids, id, box, true, hideKids);
      return;
    }
    if (name == 'swimlane' && _isUmlClass(kids)) {
      final id = ctx.nextId();
      _put(
        w.parent,
        _Entry(
          id,
          NodeKind.shape,
          umlClassProps(ctx, c, s, box, id, kids, hidden: hidden),
        ),
      );
      _keep(id, w, box, kids);
      _visited.addAll(kids.map((k) => k.id));
      return;
    }
    if (name == 'image') {
      final strokes = inkIn(s, box);
      if (strokes.isNotEmpty) {
        for (final props in strokes) {
          _add(w.parent, NodeKind.ink, {...props, if (hidden) K.hidden: true});
        }
        _push(kids, w.parent, box, true, hidden || hideKids);
        return;
      }
    }
    if (name == 'image' || name == 'line') {
      final id = ctx.nextId();
      final _Entry entry;
      if (name == 'image') {
        final node = imageNode(ctx, c, s, box, id, hidden: hidden);
        entry = _Entry(id, node.kind, node.props);
      } else {
        entry = _Entry(
          id,
          NodeKind.connector,
          lineProps(ctx, c, s, box, id, hidden: hidden),
        );
      }
      _put(w.parent, entry);
      _keep(id, w, box);
      _attached(c, id, entry.kind == NodeKind.shape ? id : w.parent);
      if (kids.isNotEmpty && entry.kind != NodeKind.shape) {
        ctx.warn(
          ImportWarningKind.misplacedCell,
          detail: 'parent',
          cellId: c.id,
        );
        _push(kids, w.parent, box, true, hidden || hideKids);
        return;
      }
      if (kids.isNotEmpty) _push(kids, id, box, true, hideKids);
      return;
    }
    if (name == 'tableRow' && ctx.placed.containsKey(c.parent)) {
      final table = ctx.placed[c.parent]!;
      final id = table.node;
      ctx.placed[c.id] = table.at(box);
      final title = titleProps(ctx, c, s, name, box, hidden: hidden);
      _pass(c, id, box, labelApart: title != null);
      if (title != null) _addPart(id, title, c, null, isLabel: true);
      _push(kids, id, box, true, hidden || hideKids);
      return;
    }
    final id = ctx.nextId();
    final rows = name == 'table' ? entityRows(ctx, c, s, _childrenOf) : null;
    final props = rows != null
        ? entityProps(ctx, c, s, box, id, rows, hidden: hidden)
        : name == 'swimlane' || name == 'table'
        ? laneProps(
            ctx,
            c,
            s,
            name,
            box,
            id,
            hidden: hidden,
            inLane: _isLane(ctx.cells[c.parent]),
          )
        : vertexProps(ctx, c, s, name, box, id, hidden: hidden);
    _put(w.parent, _Entry(id, NodeKind.shape, props));
    _keep(id, w, box, [
      for (final (:row, :cells) in rows ?? const <TableRow>[]) ...[
        row,
        ...cells,
      ],
    ]);
    _attached(c, id, id);
    if (rows != null) {
      for (final (:row, :cells) in rows) {
        _visited.add(row.id);
        _visited.addAll(cells.map((k) => k.id));
      }
      return;
    }
    final corner = frameCornerProps(ctx, c, s, name, box, hidden: hideKids);
    if (corner != null) _addPart(id, corner, c, _entries[id], isLabel: false);
    _push(kids, id, box, true, hideKids);
  }

  void _attached(RawCell c, NodeId id, NodeId parent) {
    for (final props
        in ctx.attached.remove(id) ?? const <Map<String, Object?>>[]) {
      _addPart(parent, props, c, _entries[id], isLabel: true);
    }
  }

  bool _isLane(RawCell? c) =>
      c != null && drawioShapeName(ctx.styleOf(c)) == 'swimlane';

  List<RawCell> _childrenOf(String id) => _children[id] ?? const [];

  bool _isUmlClass(List<RawCell> kids) {
    if (kids.isEmpty || !ctx.shapes.has('uml.class')) return false;
    var anyText = false;
    for (final k in kids) {
      if (!k.vertex || k.edge || (_children[k.id]?.isNotEmpty ?? false)) {
        return false;
      }
      final n = drawioShapeName(ctx.styleOf(k));
      if (n == 'text') {
        anyText = true;
      } else if (n != 'line') {
        return false;
      }
    }
    return anyText;
  }

  void _placeUnbindable(RawCell c, NodeId id, CellBox box) {
    final t = Affine2.forBox(x: box.x, y: box.y, w: box.w, h: box.h);
    ctx.placed[c.id] = Placed(
      node: id,
      drawioToPage: t,
      drawioW: box.w,
      drawioH: box.h,
      ourToPage: t,
      ourW: box.w,
      ourH: box.h,
      bindable: false,
    );
  }

  void _emit(List<Node> out) {
    for (final MapEntry(key: parent, value: entries) in _siblings.entries) {
      final orders = FractionalIndex.nBetween(null, null, entries.length);
      for (var i = 0; i < entries.length; i++) {
        final e = entries[i];
        final props = {...e.props, K.parent: parent.value, K.order: orders[i]};
        final node = Node.decode(e.id, e.kind, Props(props));
        final record = _recordOf(e, node);
        out.add(
          record == null
              ? node
              : Node.decode(
                  e.id,
                  e.kind,
                  Props({
                    ...props,
                    K.data: {...node.data, record.$1: record.$2},
                  }),
                ),
        );
      }
    }
  }

  (String, String)? _recordOf(_Entry e, Node node) {
    if (e.partOf case final cell?) {
      final part = OriginalPart(
        cell: cell,
        isLabel: e.isLabel,
        node: nodeBoxOf(node),
        digests: digestsOf(node),
      );
      return (originalPartKey, part.encode());
    }
    final c = e.cell;
    if (c == null && e.through.isEmpty) {
      return e.kind == NodeKind.layer && page.cells.isNotEmpty
          ? (originalCellKey, const OriginalCell(id: '').encode())
          : null;
    }
    final piece = c?.piece;
    final record = OriginalCell(
      id: c?.id ?? '',
      xml: piece == null ? null : '${_withoutPicture(piece, node)}',
      box: c == null || !c.vertex
          ? const []
          : [e.box.x, e.box.y, e.box.w, e.box.h],
      frame: [e.frame.x, e.frame.y],
      node: nodeBoxOf(node),
      digests: digestsOf(node),
      way: node is ConnectorNode
          ? wayDigest(
              node,
              c != null && c.vertex ? _startOf(node) : e.frame,
              (id) => _entries[id]?.cell?.id ?? id.value,
            )
          : null,
      merged: [for (final k in e.merged) '${k.piece ?? ''}'],
      through: e.through,
      labelApart: e.labelApart,
      pieces: e.pieces,
    );
    return (originalCellKey, record.encode());
  }

  static Vec2 _startOf(ConnectorNode n) => switch (n.from) {
    FreeEndpoint(:final point) => point,
    BoundEndpoint() => Vec2.zero,
  };

  XmlPiece _withoutPicture(XmlPiece piece, Node node) {
    final blob = node is ImageNode ? ctx.state.assets[node.asset] : null;
    final cell = cellIn(piece);
    final style = cell?.attributes['style'];
    if (blob == null || style == null) return piece;
    final image = StyleText.parse(style)['image'] ?? '';
    final bytes = image.substring(image.indexOf(',') + 1);
    if (bytes.isEmpty || bytes != base64.encode(blob.bytes)) return piece;
    cell!.attributes['style'] = style.replaceFirst(bytes, assetInStyle);
    return piece;
  }
}
