library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:board_core/board_core.dart';

import '../../container/board_file.dart';
import '../../svg/export_options.dart';
import '../../svg/svg_exporter.dart';
import '../../svg/svg_markup.dart';
import '../drawio_aws.dart' show awsBandShare;
import '../drawio_original.dart';
import '../drawio_replaced.dart';
import '../drawio_way.dart';
import '../drawio_xml.dart';
import 'drawio_kept.dart';
import 'drawio_looks.dart';

abstract final class DrawioExporter {
  static String export(
    SceneGeometry scene, {
    Map<String, AssetBlob> assets = const {},
    Map<BackdropRef, Uint8List> backdrops = const {},
  }) {
    scene = sceneWithoutReplaced(scene);
    final doc = scene.document;
    final pages = [
      for (final p in doc.pages)
        if (!doc.isHidden(p.id)) p,
    ];
    final was = {for (final p in pages) p.id: OriginalPage.of(p)};
    final names = <NodeId, String>{}, taken = <String>{};
    for (final p in pages) {
      final id = was[p.id]?.diagram['id'] ?? p.id.value;
      names[p.id] = taken.add(id) ? id : p.id.value;
    }
    final file = XmlPiece('mxfile', {
      'host': 'Formea',
      ...?was.values.map((p) => p?.file).nonNulls.firstOrNull,
      'compressed': 'false',
    })..attributes.remove('pages');
    final open = '$file';
    final out = StringBuffer('${open.substring(0, open.length - 2)}>');
    for (final (i, page) in pages.indexed) {
      _PageWriter(scene, page, assets, names, out).write(
        page.name ?? was[page.id]?.diagram['name'] ?? 'Page-${i + 1}',
        backdrops[page.paperAsset == null
            ? null
            : BackdropRef(page.paperAsset!, page.paperAssetPage)],
      );
    }
    out.write('</mxfile>');
    return out.toString();
  }
}

const String _root = '0';

final class _PageWriter {
  _PageWriter(this.scene, this.page, this.assets, this.pages, this.out);

  final SceneGeometry scene;
  final PageNode page;
  final Map<String, AssetBlob> assets;

  final Map<NodeId, String> pages;
  final StringBuffer out;

  Document get doc => scene.document;

  final Set<NodeId> _cells = {};

  final List<Node> _written = [];

  late final KeptPage _kept = KeptPage(
    scene,
    page,
    _written,
    assets: assets,
    pictureOf: (n) => _svg(_pictureOf(n)),
    linkOf: _linkOf,
  );

  final Set<NodeId> _opened = {};

  String? _linkOf(Node n) =>
      n.link ??
      switch (pages[n.linkedPage]) {
        final String id => linkToPage(id),
        null => null,
      };

  late final SceneGeometry _bare = _bareScene();

  void write(String name, Uint8List? backdrop) {
    _collect();
    final bg = page.background;
    final paper = page.paperSize;
    final was = _kept.original;
    final now = digestsOf(page);
    bool changed(String side) => was == null || was.digests[side] != now[side];
    _tag('diagram', {...?was?.diagram, 'id': pages[page.id]!, 'name': name});
    _tag('mxGraphModel', {
      'grid': '1',
      'gridSize': '10',
      'guides': '1',
      'tooltips': '1',
      'connect': '1',
      'arrows': '1',
      'fold': '1',
      'math': '0',
      if (was == null) 'page': paper == null ? '0' : '1',
      if (paper != null) ...{
        'pageWidth': drawioNumber(paper.x),
        'pageHeight': drawioNumber(paper.y),
      },
      ...?was?.model,
      if (changed('Q')) ...{
        'grid': page.grid == GridKind.none ? '0' : '1',
        'gridSize': drawioNumber(page.gridSize),
      },
      if (changed('G'))
        'background': bg == null
            ? 'none'
            : fillStyle(SolidFill(bg))['fillColor']!,
    });
    out.write('<root>${was?.root ?? '<mxCell id="$_root"/>'}');
    if (backdrop != null && paper != null) _backdrop(backdrop, paper);
    for (final layer in doc.childrenOf(page.id)) {
      if (layer is! LayerNode || !_cells.contains(layer.id)) continue;
      if (_kept[layer.id]?.isSpare != true) _layer(layer.id);
      _children(layer.id, Vec2.zero);
      _leftOver(layer.id);
    }
    out.write('</root></mxGraphModel></diagram>');
  }

  void _tag(String name, Map<String, String> attributes) {
    final tag = '${XmlPiece(name, attributes)}';
    out.write('${tag.substring(0, tag.length - 2)}>');
  }

  void _layer(NodeId id) {
    final layer = doc.node(id);
    if (layer is! LayerNode || !_opened.add(id)) return;
    final kept = _kept[id];
    if (kept != null && !kept.isSpare) {
      _kept.finish(kept, _kept.root).write(out);
      return;
    }
    _open(layer, _kept.root, label: xmlAttr(layer.name ?? ''), {
      if (layer.locked) 'locked': '1',
    });
    out.write('/>');
    _close(layer);
  }

  ({String parent, Vec2 origin, bool same}) _place(Node n, Vec2 corner) {
    final at = _kept.placeOf(n, corner);
    final holder = _kept[n.parent!];
    if (at.inside case final inside? when holder != null) {
      for (final piece in _kept.open(holder, inside)) {
        piece.write(out);
      }
    } else if (!at.same) {
      _layer(n.parent!);
    }
    return (parent: at.parent, origin: at.origin, same: at.same);
  }

  void _leftOver(NodeId id) {
    final kept = _kept[id];
    for (final t in [...?kept?.through]) {
      if (t.held) continue;
      for (final piece in _kept.open(kept!, t)) {
        piece.write(out);
      }
    }
  }

  void _collect() {
    final open = <Node>[
      for (final n in doc.childrenOf(page.id).toList().reversed)
        if (n is LayerNode) n,
    ];
    while (open.isNotEmpty) {
      final n = open.removeLast();
      if (_staysOut(n)) continue;
      if (n is! InkNode && n is! UnknownNode) _cells.add(n.id);
      _written.add(n);
      open.addAll(doc.childrenOf(n.id).toList().reversed);
    }
  }

  static bool _staysOut(Node n) {
    if (!n.hidden) return false;
    final was = OriginalCell.of(n)?.digests ?? OriginalPart.of(n)?.digests;
    return was == null || !was.containsKey('H');
  }

  void _children(NodeId parent, Vec2 origin) {
    final ink = <InkNode>[];
    void flush() {
      if (ink.isNotEmpty) _ink([...ink], parent, origin);
      ink.clear();
    }

    for (final n in doc.childrenOf(parent)) {
      if (_staysOut(n) || _kept.folded.contains(n.id)) continue;
      if (n is InkNode) {
        ink.add(n);
        continue;
      }
      flush();
      if (_kept[n.id] case final kept?) {
        _asItWas(kept, origin);
        continue;
      }
      switch (n) {
        case ShapeNode():
          _shape(n, parent, origin);
        case ImageNode():
          _image(n, parent, origin);
        case GroupNode():
          _group(n, parent, origin);
        case ConnectorNode():
          _edge(n, parent, origin);
        default:
          break;
      }
    }
    flush();
  }

  void _asItWas(KeptCell kept, Vec2 corner) {
    final n = kept.node;
    final (:parent, :origin, :same) = _place(n, corner);
    if (n is ConnectorNode && kept.cell.attributes['edge'] == '1') {
      _way(kept, n, origin);
    } else {
      _kept.setGeometry(kept, origin, same: same);
    }
    _kept.finish(kept, parent).write(out);
    for (final piece in _kept.mergedOf(kept)) {
      piece.write(out);
    }
    if (n is ConnectorNode &&
        (kept.changed.contains('E') || kept.changed.contains('T'))) {
      _endLabels(n, kept.id, _wayOf(n, origin).way);
    }
    _children(n.id, kept.corner);
    _leftOver(n.id);
  }

  void _way(KeptCell kept, ConnectorNode n, Vec2 origin) {
    final cell = kept.cell;
    var changed =
        kept.changed.contains('R') ||
        kept.record.way != wayDigest(n, origin, _kept.originalId);
    final ends = <String, String>{};
    for (final (side, end) in [('source', n.from), ('target', n.to)]) {
      final was = cell.attributes[side];
      if (was == null) continue;
      final id = _kept.terminal(was, end);
      if (id == null) changed = true;
      ends[side] = id ?? was;
    }
    if (!changed) {
      cell.attributes.addAll(ends);
      return;
    }
    final (:way, :cells, :points) = _wayOf(n, origin);
    cell.attributes
      ..remove('source')
      ..remove('target')
      ..addAll(cells);
    kept.restyle(
      {
        ...routeStyle(n),
        ..._portStyle('exit', way.exit),
        ..._portStyle('entry', way.entry),
        formeaWayKey: ?way.record,
        if (way.record != null) formeaKeptKey: '1',
      },
      {
        'edgeStyle',
        'curved',
        'elbow',
        'arcSize',
        formeaWayKey,
        for (final port in const ['exit', 'entry'])
          for (final key in const ['X', 'Y', 'Dx', 'Dy', 'Perimeter'])
            '$port$key',
      },
    );
    var geometry = cell.child('mxGeometry');
    if (geometry == null) {
      geometry = XmlPiece('mxGeometry', {'relative': '1', 'as': 'geometry'});
      cell.content.add(geometry);
    }
    geometry.content
      ..removeWhere(
        (e) =>
            e is XmlPiece &&
            const {
              'points',
              'sourcePoint',
              'targetPoint',
            }.contains(e.attributes['as']),
      )
      ..insertAll(0, XmlPiece.parse('<g>$points</g>')!.content);
  }

  void _shape(ShapeNode n, NodeId parent, Vec2 corner) {
    final (parent: holder, :origin, same: _) = _place(n, corner);
    final def = scene.shapes.resolve(n.shape);
    final holds = def.isContainer || doc.childrenOf(n.id).isNotEmpty;
    final geometry = scene.shapeGeometry(n);
    final art = _artOf(n);
    final known = art == null ? drawioLooks[n.shape] : drawioLookOver(n.shape);
    final params = [
      for (final e in n.params.entries) '${e.key}:${drawioNumber(e.value)}',
    ];
    final painted = known?.contains('fillColor=') ?? false;
    final layout = scene.textLayout(n);
    final sections =
        layout != null &&
        layout.turns == 0 &&
        layout.result.ruleOffsets.isNotEmpty;
    _open(
      n,
      holder,
      label: xmlAttr(
        sections
            ? sectionsHtml(n, layout, def.sectionStyles)
            : labelHtml(n.text),
      ),
      {
        ..._bareNames(known ?? 'shape=image;imageAspect=0'),
        ...measureStyle(n),
        if (known == null) 'image': _svg(_pictureOf(n)),
        if (sections)
          'overflow': 'fill'
        else if (known == null ||
            known.startsWith('rounded=0') ||
            drawioTextAnywhere.contains(n.shape))
          ..._inset(geometry.textBox, n),
        'html': '1',
        'whiteSpace': 'wrap',
        if (!painted) ...{
          ...fillStyle(n.fill),
          ...strokeStyle(n.stroke, n.opacity),
        } else if (n.opacity != 1)
          'opacity': drawioNumber(n.opacity * 100),
        if (n.shadow) 'shadow': '1',
        ...fontStyle(
          n.textFit == TextFit.shrink
              ? layout?.request.style ?? n.textStyle
              : n.textStyle,
        ),
        'align': n.textAlign == HAlign.justify ? 'left' : n.textAlign.id,
        'verticalAlign': n.textVAlign.id,
        'spacing': drawioNumber(n.textPadding),
        if (art != null) ...roomStyle(n, art, geometry.textBox),
        ..._turned(n),
        if (holds) ...{
          'container': '1',
          'collapsible': '0',
          'pointerEvents': '0',
        },
        formeaShapeKey: n.shape,
        if (params.isNotEmpty) formeaParamsKey: params.join(','),
      },
      vertex: true,
    );
    final box = _cellOf(n, art);
    _box(box.left, box.top, box.width, box.height, origin);
    _close(n);
    _children(n.id, Vec2(n.x, n.y));
  }

  Rect2? _artOf(ShapeNode n) {
    if (n.flipV ||
        drawioLookOver(n.shape) == null ||
        doc.childrenOf(n.id).isNotEmpty) {
      return null;
    }
    if (n.shape == 'uml.actor') {
      final art = scene.shapeGeometry(n).outline.bounds;
      return art.isEmpty ? null : art;
    }
    final band = n.h * awsBandShare;
    final side = math.min(n.w, n.h - band);
    return side <= 0
        ? null
        : Rect2.fromLTWH((n.w - side) / 2, (n.h - band - side) / 2, side, side);
  }

  Rect2 _cellOf(ShapeNode n, Rect2? art) {
    final box = Rect2.fromLTWH(n.x, n.y, n.w, n.h);
    return art == null
        ? box
        : partOnPage(
            box,
            art,
            degrees: n.rotation,
            flipH: n.flipH,
            flipV: n.flipV,
          );
  }

  Map<String, String> _inset(Rect2 text, ShapeNode n) => {
    for (final (side, v) in [
      ('Left', text.left),
      ('Top', text.top),
      ('Right', n.w - text.right),
      ('Bottom', n.h - text.bottom),
    ])
      if (v >= 0.5) 'spacing$side': drawioNumber(v),
  };

  Map<String, String> _turned(BoxedNode n) => {
    if (n.rotation != 0) 'rotation': drawioNumber(n.rotation),
    if (n.flipH) 'flipH': '1',
    if (n.flipV) 'flipV': '1',
    if ((n as Node).locked) 'locked': '1',
  };

  void _image(ImageNode n, NodeId parent, Vec2 corner) {
    final (parent: holder, :origin, same: _) = _place(n, corner);
    final asset = assets[n.asset];
    final whole = n.crop == ImageNode.fullCrop && n.corner == 0;
    _open(n, holder, label: '', {
      'shape': 'image',
      'imageAspect': '0',
      'image': whole && asset != null
          ? 'data:${asset.mime},${base64.encode(asset.bytes)}'
          : _svg(_pictureOf(n)),
      if (n.opacity != 1) 'opacity': drawioNumber(n.opacity * 100),
      ..._turned(n),
    }, vertex: true);
    _box(n.x, n.y, n.w, n.h, origin);
    _close(n);
  }

  void _ink(List<InkNode> strokes, NodeId parent, Vec2 corner) {
    final ids = [for (final s in strokes) s.id];
    const left = {K.parent, K.order, K.name};
    final area = scene.boundsOfAll(ids);
    if (area == null || area.isEmpty) return;
    final (parent: holder, :origin, same: _) = _place(strokes.first, corner);
    _open(strokes.first, holder, label: '', {
      'shape': 'image',
      'imageAspect': '0',
      'image': _svg(
        SvgExporter.export(
          scene,
          page.id,
          area: area,
          only: ids,
          background: false,
        ),
      ),
      formeaInkKey: base64.encode(
        utf8.encode(
          jsonEncode([
            for (final s in strokes)
              {
                for (final e in s.props.toJson().entries)
                  if (!left.contains(e.key)) e.key: e.value,
                K.x: jsonNum(s.x - area.left),
                K.y: jsonNum(s.y - area.top),
              },
          ]),
        ),
      ),
      formeaInkSizeKey:
          'w:${drawioNumber(area.width)},h:${drawioNumber(area.height)}',
    }, vertex: true);
    _box(area.left, area.top, area.width, area.height, origin);
    _close(strokes.first);
  }

  void _group(GroupNode n, NodeId parent, Vec2 corner) {
    final f = scene.frameOf(n.id);
    if (f.isEmpty) return;
    final (parent: holder, :origin, same: _) = _place(n, corner);
    _open(n, holder, label: '', {
      'group': '',
      if (n.locked) 'locked': '1',
    }, vertex: true);
    _box(f.left, f.top, f.width, f.height, origin);
    _close(n);
    _children(n.id, Vec2(f.left, f.top));
  }

  void _backdrop(Uint8List bytes, Vec2 paper) {
    final id = xmlAttr('${page.id.value}-paper');
    final mime = bytes.length > 1 && bytes[0] == 0xFF
        ? 'image/jpeg'
        : 'image/png';
    out
      ..write('<mxCell id="$id" parent="$_root" style="locked=1;"/>')
      ..write('<mxCell id="$id-picture" parent="$id" vertex="1" value="" ')
      ..write('style="shape=image;imageAspect=0;locked=1;')
      ..write('image=data:$mime,${base64.encode(bytes)};"');
    _box(0, 0, paper.x, paper.y, Vec2.zero);
  }

  NodeBox? _boxFor(NodeId id) {
    if (_kept[id] case final kept?) return _kept.anchorsOf(kept);
    final n = doc.node(id);
    if (n is ShapeNode &&
        n.flipH != n.flipV &&
        (drawioLooks[n.shape]?.contains('direction=north') ?? false)) {
      return NodeBox(
        Affine2.forBox(
          x: n.x,
          y: n.y,
          w: n.w,
          h: n.h,
          rotationDegrees: n.rotation,
          flipH: n.flipV,
          flipV: n.flipH,
        ),
        n.w,
        n.h,
      );
    }
    if (n is ShapeNode) {
      if (_artOf(n) case final art?) {
        final cell = _cellOf(n, art);
        return NodeBox(
          Affine2.forBox(
            x: cell.left,
            y: cell.top,
            w: cell.width,
            h: cell.height,
            rotationDegrees: n.rotation,
            flipH: n.flipH,
            flipV: n.flipV,
          ),
          cell.width,
          cell.height,
        );
      }
    }
    return scene.boxOf(id);
  }

  late final Map<NodeId, List<WireJoint>> _joints = () {
    final out = <NodeId, List<WireJoint>>{};
    for (final j in scene.wireJoints(page.id)) {
      if (j.showsWith(_cells.contains)) {
        (out[j.wires.lastWhere(_cells.contains)] ??= []).add(j);
      }
    }
    return out;
  }();

  ({LineWay way, Map<String, String> cells, String points}) _wayOf(
    ConnectorNode n,
    Vec2 origin,
  ) {
    final points = StringBuffer();
    final cells = <String, String>{};
    NodeBox? end(Endpoint e, String side, {required bool start}) {
      if (e is BoundEndpoint && _cells.contains(e.node)) {
        if (_boxFor(e.node) case final box?) {
          cells[side] = _kept.idOf(e.node);
          return box;
        }
      }
      _point(
        points,
        scene.endpointPosition(n.id, start: start) - origin,
        '${side}Point',
      );
      return null;
    }

    final way = LineWay.of(
      scene,
      n,
      source: end(n.from, 'source', start: true),
      target: end(n.to, 'target', start: false),
      origin: origin,
    );
    if (way.bends.isNotEmpty) {
      points.write('<Array as="points">');
      for (final p in way.bends) {
        _point(points, p - origin);
      }
      points.write('</Array>');
    }
    return (way: way, cells: cells, points: '$points');
  }

  void _edge(ConnectorNode n, NodeId parent, Vec2 corner) {
    final (parent: holder, :origin, same: _) = _place(n, corner);
    final (:way, :cells, :points) = _wayOf(n, origin);
    final labels = {for (final l in scene.labelsOf(n.id)) l.slot: l.center};
    final middle = labels[ConnectorLabelSlot.main];
    final place = middle == null ? null : way.placeOf(middle);
    _open(n, holder, label: xmlAttr(labelHtml(n.text)), {
      ...routeStyle(n),
      'html': '1',
      ...strokeStyle(n.stroke, n.opacity),
      ...arrowStyle(n.startMarker, start: true),
      ...arrowStyle(n.endMarker, start: false),
      ...fontStyle(n.textStyle),
      'labelBackgroundColor': fillStyle(
        SolidFill(page.background ?? ColorValue.white),
      )['fillColor']!,
      ..._portStyle('exit', way.exit),
      ..._portStyle('entry', way.entry),
      formeaWayKey: ?way.record,
      if (n.locked) 'locked': '1',
    }, edge: cells);
    out
      ..write('><mxGeometry ')
      ..write(place == null ? '' : 'x="${drawioNumber(place.along)}" ')
      ..write('relative="1" as="geometry">$points')
      ..write(place == null ? '' : _offset(place.off))
      ..write('</mxGeometry></mxCell>');
    _close(n);
    _endLabels(n, n.id.value, way);
    for (final (i, j) in (_joints[n.id] ?? const <WireJoint>[]).indexed) {
      final (:along, :off) = way.placeOf(j.position);
      _onLine(
        n.id.value,
        'joint$i',
        (along: along, off: off - Vec2(j.radius, j.radius)),
        'ellipse;$formeaLabelKey=joint;strokeColor=none;'
            '${_join(fillStyle(SolidFill(j.color)))}'
            '${j.opacity == 1 ? '' : 'opacity=${drawioNumber(j.opacity * 100)};'}',
        size: 2 * j.radius,
      );
    }
  }

  void _endLabels(ConnectorNode n, String id, LineWay way) {
    final labels = {for (final l in scene.labelsOf(n.id)) l.slot: l.center};
    for (final (text, slot) in [
      (n.textStart, ConnectorLabelSlot.start),
      (n.textEnd, ConnectorLabelSlot.end),
    ]) {
      final center = labels[slot];
      if (center == null) continue;
      _onLine(
        id,
        slot.name,
        way.placeOf(center),
        'edgeLabel;html=1;align=center;verticalAlign=middle;'
        '$formeaLabelKey=${slot.name};${_join(fontStyle(n.textStyle))}',
        value: labelHtml(text),
      );
    }
  }

  void _onLine(
    String line,
    String name,
    ({double along, Vec2 off}) place,
    String style, {
    String value = '',
    double size = 0,
  }) {
    out
      ..write('<mxCell id="${xmlAttr('$line-$name')}" ')
      ..write('value="${xmlAttr(value)}" style="$style" ')
      ..write('vertex="1" connectable="0" parent="${xmlAttr(line)}">')
      ..write('<mxGeometry x="${drawioNumber(place.along)}" ');
    if (size > 0) {
      final side = drawioNumber(size);
      out.write('width="$side" height="$side" ');
    }
    out.write(
      'relative="1" as="geometry">${_offset(place.off)}</mxGeometry></mxCell>',
    );
  }

  static String _offset(Vec2 v) =>
      '<mxPoint x="${drawioNumber(v.x)}" y="${drawioNumber(v.y)}" '
      'as="offset"/>';

  static Map<String, String> _portStyle(String port, Vec2? at) => {
    if (at != null) ...{
      '${port}X': drawioNumber(at.x),
      '${port}Y': drawioNumber(at.y),
      '${port}Dx': '0',
      '${port}Dy': '0',
      '${port}Perimeter': '0',
    },
  };

  void _point(StringBuffer to, Vec2 p, [String? name]) => to
    ..write('<mxPoint x="${drawioNumber(p.x)}" y="${drawioNumber(p.y)}"')
    ..write(name == null ? '/>' : ' as="$name"/>');

  void _open(
    Node n,
    String parent,
    Map<String, String> style, {
    required String label,
    bool vertex = false,
    Map<String, String>? edge,
  }) {
    final extras = _kept.notesOf(n);
    final id = xmlAttr(n.id.value);
    if (extras.isEmpty) {
      out.write('<mxCell id="$id" value="$label"');
    } else {
      out.write('<UserObject id="$id" label="$label"');
      extras.forEach((k, v) => out.write(' $k="${xmlAttr(v)}"'));
      out.write('><mxCell');
    }
    out.write(' style="${xmlAttr(_join(style))}" parent="${xmlAttr(parent)}"');
    if (vertex) out.write(' vertex="1"');
    if (edge != null) {
      out.write(' edge="1"');
      edge.forEach((side, cell) => out.write(' $side="${xmlAttr(cell)}"'));
    }
  }

  void _close(Node n) {
    if (_kept.notesOf(n).isNotEmpty) out.write('</UserObject>');
  }

  void _box(double x, double y, double w, double h, Vec2 origin) => out
    ..write('><mxGeometry x="${drawioNumber(x - origin.x)}"')
    ..write(' y="${drawioNumber(y - origin.y)}" width="${drawioNumber(w)}"')
    ..write(' height="${drawioNumber(h)}" as="geometry"/></mxCell>');

  static Map<String, String> _bareNames(String style) => {
    for (final part in style.split(';'))
      part.split('=').first: part.contains('=') ? part.split('=')[1] : '',
  };

  static String _join(Map<String, String> style) => [
    for (final e in style.entries)
      e.value.isEmpty ? '${e.key};' : '${e.key}=${e.value};',
  ].join();

  static String _svg(String svg) =>
      'data:image/svg+xml,${base64.encode(utf8.encode(svg))}';

  String _pictureOf(Node n) {
    final box = n as BoxedNode;
    final wired = n is ShapeNode && scene.shapes.resolve(n.shape).isWired;
    final out = wired || n is! ShapeNode ? 0.0 : n.stroke.width / 2;
    return SvgExporter.export(
      _bare,
      page.id,
      area: Rect2.fromLTWH(box.x, box.y, box.w, box.h).inflate(out),
      only: [n.id],
      background: false,
      assets: assets,
    );
  }

  SceneGeometry _bareScene() {
    const layer = NodeId('bare');
    const gone = {
      K.text,
      K.rot,
      K.flipH,
      K.flipV,
      K.opacity,
      K.link,
      K.data,
      K.shadow,
      K.hidden,
      K.locked,
    };
    final nodes = <Node>[
      Node.decode(NodeId.root, NodeKind.doc, Props(DocNode.createProps())),
      Node.decode(
        page.id,
        NodeKind.page,
        Props(PageNode.createProps(order: 'a')),
      ),
      Node.decode(
        layer,
        NodeKind.layer,
        Props(LayerNode.createProps(parent: page.id, order: 'a')),
      ),
      for (final n in doc.descendantsOf(page.id))
        if (n is ShapeNode || n is ImageNode)
          Node.decode(
            n.id,
            n.kind,
            Props({
              for (final e in n.props.toJson().entries)
                if (!gone.contains(e.key)) e.key: e.value,
              K.parent: layer.value,
              K.order: 'a',
            }),
          ),
    ];
    return SceneGeometry(
      Document.fromNodes(nodes),
      scene.shapes,
      textMeasurer: scene.textMeasurer,
      router: scene.router,
    );
  }
}
