library;

import 'dart:convert';

import 'package:board_core/board_core.dart';

import '../../container/board_file.dart';
import '../drawio_context.dart' show CellBox, normalizeDegrees;
import '../drawio_original.dart';
import '../drawio_shapes.dart' show directionAngle;
import '../drawio_style.dart';
import '../drawio_way.dart' show drawioNumber;
import '../drawio_xml.dart';
import 'drawio_looks.dart';

const double _same = 0.006;

final class PassedOver {
  PassedOver._(this.original, this.piece, this.id, this.at, this.held);

  final String original, id;

  final XmlPiece piece;

  final Vec2 at;

  final bool held;

  bool written = false;
}

final class KeptCell {
  KeptCell._(this.node, this.record, this.piece, this.changed);

  final Node node;

  final OriginalCell record;

  final XmlPiece? piece;

  final Set<String> changed;

  late final String id;

  final Map<String, String> names = {};

  final List<XmlPiece> merged = [];

  final List<PassedOver> through = [];

  CellBox box = const CellBox(0, 0, 0, 0);

  Vec2 get corner => Vec2(box.x, box.y);

  XmlPiece get cell => cellIn(piece!)!;

  bool get isSpare => piece == null;

  bool get holds => node is! ImageNode && node is! ConnectorNode;

  void restyle(Map<String, String> pairs, [Set<String> without = const {}]) =>
      _restyle(cell, pairs, without);
}

void _restyle(
  XmlPiece cell,
  Map<String, String> pairs, [
  Set<String> without = const {},
]) {
  final style = StyleText.parse(cell.attributes['style'] ?? '')
    ..replace(without, pairs);
  cell.attributes['style'] = '$style';
}

void setLabel(XmlPiece piece, String html) {
  final cell = cellIn(piece)!;
  if (identical(piece, cell)) {
    cell.attributes['value'] = html;
  } else {
    piece.attributes
      ..['label'] = html
      ..remove('placeholders');
  }
}

final class KeptPage {
  KeptPage(
    this.scene,
    this.page,
    List<Node> written, {
    required this.assets,
    required this.pictureOf,
    required this.linkOf,
  }) {
    for (final n in written) {
      if (OriginalPart.of(n) case final part?) {
        (_parts[part.cell] ??= []).add((n, part));
      }
    }
    for (final n in written) {
      if (folded.contains(n.id)) continue;
      if (_keep(n) case final kept?) _cells[n.id] = kept;
    }
    _name(written);
  }

  final SceneGeometry scene;

  final PageNode page;

  final Map<String, AssetBlob> assets;

  final String Function(Node n) pictureOf;

  final String? Function(Node n) linkOf;

  late final OriginalPage? original = OriginalPage.of(page);

  late final String root = switch (original?.root) {
    final String xml => switch (XmlPiece.parse(xml)) {
      final XmlPiece piece => idOfPiece(piece) ?? '0',
      null => '0',
    },
    null => '0',
  };

  final Set<NodeId> folded = {};

  final Map<NodeId, KeptCell> _cells = {};
  final Map<String, List<(Node, OriginalPart)>> _parts = {};

  final Map<String, KeptCell> _byOriginal = {};

  KeptCell? operator [](NodeId id) => _cells[id];

  String idOf(NodeId id) => _cells[id]?.id ?? id.value;

  KeptCell? _keep(Node n) {
    final record = OriginalCell.of(n);
    if (record == null) return null;
    final xml = record.xml;
    if (xml == null || xml.isEmpty) {
      if (n is! LayerNode) return null;
      final spare = KeptCell._(n, record, null, const {});
      return _passThrough(spare) ? spare : null;
    }
    final piece = XmlPiece.parse(xml);
    final cell = piece == null ? null : cellIn(piece);
    if (piece == null || cell == null) return null;
    final changed = _changes(record.digests, digestsOf(n));
    final kept = KeptCell._(n, record, piece, changed);
    for (final xml in record.merged) {
      final piece = XmlPiece.parse(xml);
      if (piece != null && cellIn(piece) != null) kept.merged.add(piece);
    }
    final ok = switch (n) {
      LayerNode() => true,
      GroupNode() => _group(kept),
      ShapeNode() => _shape(kept, n),
      ImageNode() => _image(kept, n),
      ConnectorNode() when cell.attributes['edge'] == '1' => _edge(kept, n),
      ConnectorNode() => _line(kept, n),
      _ => false,
    };
    if (!ok || !_passThrough(kept)) return null;
    if (n is LayerNode && changed.contains('N')) setLabel(piece, n.name ?? '');
    _shared(kept);
    return kept;
  }

  static Set<String> _changes(
    Map<String, String> before,
    Map<String, String> now,
  ) => {
    for (final side in {...before.keys, ...now.keys})
      if (before[side] != now[side]) side,
  };

  void _shared(KeptCell k) {
    final n = k.node;
    if (k.changed.contains('H')) {
      n.hidden
          ? k.cell.attributes['visible'] = '0'
          : k.cell.attributes.remove('visible');
    }
    if (k.changed.contains('K')) {
      k.restyle({if (n.locked) 'locked': '1'}, const {'locked'});
    }
    if (k.changed.contains('O')) {
      final opacity = switch (n) {
        ShapeNode(:final opacity) ||
        ImageNode(:final opacity) ||
        ConnectorNode(:final opacity) => opacity,
        _ => 1.0,
      };
      k.restyle({'opacity': drawioNumber(opacity * 100)});
    }
  }

  static bool _place(KeptCell k, BoxedNode n) {
    final was = k.record.node, box = k.record.box;
    if (was.length != 6 || box.length != 4) return false;
    final style = DrawioStyle.parse(k.cell.attributes['style'] ?? '');
    double grown(double now, double before) => before <= 0 ? 1 : now / before;
    final sx = grown(n.w, was[2]), sy = grown(n.h, was[3]);
    final across =
        ((was[4] - (style.number('rotation') ?? 0)) % 180 - 90).abs() < 1;
    final (w, h) = across
        ? (box[2] * sy, box[3] * sx)
        : (box[2] * sx, box[3] * sy);
    const degree = 3.141592653589793 / 180;
    final aside =
        (Vec2(box[0] + box[2] / 2, box[1] + box[3] / 2) -
                Vec2(was[0] + was[2] / 2, was[1] + was[3] / 2))
            .rotatedRadians(-was[4] * degree);
    final middle =
        Vec2(n.x + n.w / 2, n.y + n.h / 2) +
        Vec2(aside.x * sx, aside.y * sy).rotatedRadians(n.rotation * degree);
    k.box = CellBox(middle.x - w / 2, middle.y - h / 2, w, h);
    if ((n.rotation - was[4]).abs() > _same) {
      k.restyle({
        'rotation': drawioNumber(
          normalizeDegrees(
            (style.number('rotation') ?? 0) + n.rotation - was[4],
          ),
        ),
      });
    }
    for (final (bit, key, on) in [
      (1, 'flipH', n.flipH),
      (2, 'flipV', n.flipV),
    ]) {
      if ((was[5].toInt() & bit != 0) != on) {
        k.restyle({key: style.flag(key) ? '0' : '1'});
      }
    }
    return true;
  }

  bool _shape(KeptCell k, ShapeNode n) {
    final changed = k.changed;
    if (changed.contains('S') || !_place(k, n)) return false;
    final sized =
        (n.w - k.record.node[2]).abs() > _same ||
        (n.h - k.record.node[3]).abs() > _same;
    if (k.merged.isNotEmpty &&
        (sized || changed.any(const {'T', 'Y', 'P'}.contains))) {
      return false;
    }
    if (changed.contains('T')) {
      if (k.record.labelApart ||
          n.text.plainText.split('\n').contains(sectionSeparator)) {
        return false;
      }
      _write(k.piece!, n.text);
    }
    if (!_drawing(k, sized: sized)) return false;
    final style = DrawioStyle.parse(k.cell.attributes['style'] ?? '');
    if (changed.contains('F')) {
      final lane =
          k.merged.isEmpty &&
          const {'swimlane', 'table'}.contains(_shapeOf(style));
      lane
          ? k.restyle({'swimlaneFillColor': fillStyle(n.fill)['fillColor']!})
          : k.restyle(fillStyle(n.fill), _fillKeys);
    }
    if (changed.contains('L')) {
      k.restyle(strokeStyle(n.stroke, 1), _strokeKeys);
    }
    if (changed.contains('D')) k.restyle({'shadow': n.shadow ? '1' : '0'});
    if (!k.record.labelApart) {
      if (changed.contains('Y')) k.restyle(fontStyle(n.textStyle), _fontKeys);
      if (changed.contains('P')) _align(k.cell, n);
    }
    return _label(k, k.piece!, k.record.id, n, sized: sized);
  }

  static String _shapeOf(DrawioStyle s) =>
      s['shape'] ?? (s.names.isEmpty ? '' : s.names.first);

  static const Set<String> _fillKeys = {
    'fillColor',
    'fillOpacity',
    'gradientColor',
    'gradientDirection',
    'fillStyle',
  };
  static const Set<String> _strokeKeys = {
    'strokeColor',
    'strokeWidth',
    'strokeOpacity',
    'dashed',
    'dashPattern',
    'fixDash',
  };
  static const Set<String> _fontKeys = {
    'fontSize',
    'fontColor',
    'fontStyle',
    'fontFamily',
    'fontSource',
    'textOpacity',
  };

  static void _write(XmlPiece piece, RichText text) {
    setLabel(piece, labelHtml(text));
    _restyle(cellIn(piece)!, const {'html': '1'}, const {'noLabel'});
  }

  static void _align(XmlPiece cell, ShapeNode n) => _restyle(cell, {
    'align': n.textAlign == HAlign.justify ? 'left' : n.textAlign.id,
    'verticalAlign': n.textVAlign.id,
    'spacing': drawioNumber(n.textPadding),
  });

  bool _image(KeptCell k, ImageNode n) {
    if (!_place(k, n)) return false;
    final asset = assets[n.asset];
    final style = StyleText.parse(k.cell.attributes['style'] ?? '');
    final image = style['image'] ?? '';
    if (k.changed.any(const {'I', 'R'}.contains)) {
      final whole = n.crop == ImageNode.fullCrop && n.corner == 0;
      k.restyle({
        'image': whole && asset != null
            ? 'data:${asset.mime},${base64.encode(asset.bytes)}'
            : pictureOf(n),
      });
    } else if (image.endsWith(',$assetInStyle')) {
      if (asset == null) return false;
      k.cell.attributes['style'] = k.cell.attributes['style']!.replaceFirst(
        image,
        '${image.substring(0, image.length - assetInStyle.length)}'
        '${base64.encode(asset.bytes)}',
      );
    }
    final sized =
        (n.w - k.record.node[2]).abs() > _same ||
        (n.h - k.record.node[3]).abs() > _same;
    return _label(k, k.piece!, k.record.id, n, sized: sized);
  }

  bool _group(KeptCell k) {
    if (k.record.box.length != 4) return false;
    if (!_drawing(k, sized: false)) return false;
    final box = k.record.box;
    final by = _shift(k.node) ?? Vec2.zero;
    k.box = CellBox(box[0] + by.x, box[1] + by.y, box[2], box[3]);
    return _label(k, k.piece!, k.record.id, k.node, sized: false);
  }

  Vec2? _shift(Node n) {
    final was =
        OriginalCell.of(n)?.node ?? OriginalPart.of(n)?.node ?? const [];
    switch (n) {
      case final BoxedNode b when was.length == 6:
        return Vec2(
          b.x + b.w / 2 - was[0] - was[2] / 2,
          b.y + b.h / 2 - was[1] - was[3] / 2,
        );
      case ConnectorNode(from: FreeEndpoint(:final point)) when was.length == 2:
        return Vec2(point.x - was[0], point.y - was[1]);
      case GroupNode():
        for (final c in scene.document.childrenOf(n.id)) {
          if (_shift(c) case final by?) return by;
        }
      default:
        break;
    }
    return null;
  }

  bool _line(KeptCell k, ConnectorNode n) {
    final at = n.from, was = k.record.node, box = k.record.box;
    if (at is! FreeEndpoint || was.length != 2 || box.length != 4) return false;
    if (wayDigest(n, at.point, originalId) != k.record.way) return false;
    if (k.changed.any(const {'R', 'A', 'B', 'T', 'E', 'Y'}.contains)) {
      return false;
    }
    if (k.changed.contains('L')) {
      k.restyle(strokeStyle(n.stroke, 1), _strokeKeys);
    }
    k.box = CellBox(
      box[0] + at.point.x - was[0],
      box[1] + at.point.y - was[1],
      box[2],
      box[3],
    );
    return true;
  }

  bool _edge(KeptCell k, ConnectorNode n) {
    final changed = k.changed;
    if (changed.contains('L')) {
      k.restyle(strokeStyle(n.stroke, 1), _strokeKeys);
    }
    if (changed.contains('Y')) k.restyle(fontStyle(n.textStyle), _fontKeys);
    if (changed.contains('A')) {
      k.restyle(arrowStyle(n.startMarker, start: true), const {
        'startArrow',
        'startFill',
        'startSize',
      });
    }
    if (changed.contains('B')) {
      k.restyle(arrowStyle(n.endMarker, start: false), const {
        'endArrow',
        'endFill',
        'endSize',
      });
    }
    if (changed.contains('T') || changed.contains('E')) {
      _write(k.piece!, n.text);
      k.merged.removeWhere(
        (piece) => cellIn(piece)!.attributes['vertex'] == '1',
      );
    }
    return true;
  }

  List<(Node, OriginalPart)> _partsOf(Node owner, String cell, bool label) => [
    for (final (n, part) in _parts[cell] ?? const <(Node, OriginalPart)>[])
      if (part.isLabel == label &&
          !folded.contains(n.id) &&
          (n.parent == owner.id ||
              owner is ImageNode && n.parent == owner.parent))
        (n, part),
  ];

  static bool _inPlace(Node n, OriginalPart part, Vec2 by) {
    final now = nodeBoxOf(n), was = part.node;
    if (now.length != 6 || was.length != 6) return false;
    bool near(double a, double b) => (a - b).abs() <= _same * 2;
    return near(now[0], was[0] + by.x) &&
        near(now[1], was[1] + by.y) &&
        near(now[2], was[2]) &&
        near(now[3], was[3]) &&
        near(now[4], was[4]) &&
        now[5] == was[5];
  }

  bool _drawing(KeptCell k, {required bool sized}) {
    if (k.record.pieces == 0) return true;
    final pieces = _partsOf(k.node, k.record.id, false);
    final by = _shift(k.node) ?? Vec2.zero;
    if (pieces.length != k.record.pieces ||
        pieces.any(
          (p) =>
              _changes(p.$2.digests, digestsOf(p.$1)).isNotEmpty ||
              !sized && !_inPlace(p.$1, p.$2, by),
        )) {
      return false;
    }
    folded.addAll([for (final (n, _) in pieces) n.id]);
    return true;
  }

  bool _label(
    KeptCell k,
    XmlPiece piece,
    String id,
    Node owner, {
    required bool sized,
    bool? apart,
  }) {
    if (!(apart ?? k.record.labelApart)) return true;
    final found = _partsOf(owner, id, true).firstOrNull;
    final n = found?.$1;
    if (n is ShapeNode) {
      final changed = _changes(found!.$2.digests, digestsOf(n));
      final still = sized || _inPlace(n, found.$2, _shift(owner) ?? Vec2.zero);
      const known = {'T', 'Y', 'P', 'F'};
      if (still && changed.every(known.contains)) {
        folded.add(n.id);
        final cell = cellIn(piece)!;
        if (changed.contains('T') || !n.text.isEmpty && _isBare(piece)) {
          _write(piece, n.text);
        }
        if (changed.contains('Y')) {
          _restyle(cell, fontStyle(n.textStyle), _fontKeys);
        }
        if (changed.contains('P')) _align(cell, n);
        if (changed.contains('F')) {
          final fill = fillStyle(n.fill);
          n.shape == 'basic.text'
              ? _restyle(cell, {'labelBackgroundColor': fill['fillColor']!})
              : _restyle(cell, fill, _fillKeys);
        }
        return true;
      }
    }
    setLabel(piece, '');
    return true;
  }

  static bool _isBare(XmlPiece piece) =>
      (piece.attributes['label'] ?? cellIn(piece)!.attributes['value'] ?? '')
          .isEmpty;

  bool _passThrough(KeptCell k) {
    for (final t in k.record.through) {
      final piece = XmlPiece.parse(t.xml);
      if (piece == null || cellIn(piece) == null) continue;
      final id = idOfPiece(piece) ?? '';
      _label(k, piece, id, k.node, sized: false, apart: t.labelApart);
      k.through.add(
        PassedOver._(id, piece, _free(id, k.node), Vec2(t.x, t.y), t.held),
      );
    }
    return true;
  }

  final Set<String> _taken = {};

  String _free(String id, Node n) {
    if (id.isNotEmpty && id != root && _taken.add(id)) return id;
    var out = '${n.id.value}-$id';
    while (!_taken.add(out)) {
      out = '$out-';
    }
    return out;
  }

  void _name(List<Node> written) {
    for (final n in written) {
      final k = _cells[n.id];
      if (k == null || k.isSpare) {
        k?.id = n.id.value;
        _taken.add(n.id.value);
      }
    }
    for (final k in _cells.values) {
      if (k.isSpare) continue;
      final id = k.record.id;
      k.id = id.isNotEmpty && id != root && _taken.add(id)
          ? id
          : k.node.id.value;
      k.names[id] = k.id;
      _byOriginal.putIfAbsent(id, () => k);
    }
    for (final k in _cells.values) {
      for (final piece in k.merged) {
        final id = idOfPiece(piece) ?? '';
        k.names[id] = _free(id, k.node);
        _byOriginal.putIfAbsent(id, () => k);
      }
      for (final t in k.through) {
        k.names[t.original] = t.id;
        _byOriginal.putIfAbsent(t.original, () => k);
      }
    }
  }

  String originalId(NodeId id) {
    final n = scene.document.node(id);
    final was = n == null ? null : OriginalCell.of(n)?.id;
    return was == null || was.isEmpty ? id.value : was;
  }

  String? terminal(String was, Endpoint end) => switch (end) {
    BoundEndpoint(:final node) => _cells[node]?.names[was],
    FreeEndpoint() => _byOriginal[was]?.names[was] ?? was,
  };

  ({String parent, Vec2 origin, bool same, PassedOver? inside}) placeOf(
    Node n,
    Vec2 corner,
  ) {
    final holder = _cells[n.parent];
    final origin = holder?.corner ?? corner;
    final was = _cells[n.id]?.piece == null
        ? null
        : _cells[n.id]!.cell.attributes['parent'];
    if (was != null) {
      if (holder != null) {
        if (!holder.isSpare && was == holder.record.id) {
          return (parent: holder.id, origin: origin, same: true, inside: null);
        }
        for (final t in holder.through) {
          if (t.original == was) {
            return (parent: t.id, origin: origin + t.at, same: true, inside: t);
          }
        }
        if (was == root && holder.node is LayerNode) {
          return (parent: root, origin: Vec2.zero, same: true, inside: null);
        }
      }
      final beside = _byOriginal[was];
      if (beside != null &&
          !beside.holds &&
          beside.record.id == was &&
          beside.node.parent == n.parent) {
        return (
          parent: beside.id,
          origin: beside.corner,
          same: true,
          inside: null,
        );
      }
    }
    return (parent: idOf(n.parent!), origin: origin, same: false, inside: null);
  }

  void setGeometry(KeptCell k, Vec2 origin, {required bool same}) {
    final was = k.record.box, frame = k.record.frame, box = k.box;
    if (was.length != 4) return;
    final geometry = k.cell.child('mxGeometry');
    final relative = geometry?.attributes['relative'] == '1';
    bool near(double a, double b) => (a - b).abs() <= _same;
    final holder = _cells[k.node.parent];
    final holderSized =
        holder != null &&
        holder.record.box.length == 4 &&
        !(near(holder.box.w, holder.record.box[2]) &&
            near(holder.box.h, holder.record.box[3]));
    if (same &&
        near(box.x - origin.x, was[0] - frame[0]) &&
        near(box.y - origin.y, was[1] - frame[1]) &&
        near(box.w, was[2]) &&
        near(box.h, was[3]) &&
        !(relative && holderSized)) {
      return;
    }
    final to = geometry ?? XmlPiece('mxGeometry', {'as': 'geometry'});
    if (geometry == null) k.cell.content.add(to);
    if (relative) {
      to.attributes.remove('relative');
      to.content.removeWhere(
        (e) => e is XmlPiece && e.attributes['as'] == 'offset',
      );
    }
    to.attributes
      ..['x'] = drawioNumber(box.x - origin.x)
      ..['y'] = drawioNumber(box.y - origin.y)
      ..['width'] = drawioNumber(box.w)
      ..['height'] = drawioNumber(box.h);
  }

  NodeBox? anchorsOf(KeptCell k) {
    final b = k.box;
    if (k.node is! ShapeNode && k.node is! ImageNode) return null;
    final s = DrawioStyle.parse(k.cell.attributes['style'] ?? '');
    final flipH = s.flag('flipH'), flipV = s.flag('flipV');
    final points = directionAngle(s['direction']);
    final turn = s.flag('anchorPointDirection', fallback: true) ? points : 0;
    final (w, h) = turn % 180 == 90 ? (b.h, b.w) : (b.w, b.h);
    final upright = points % 180 == 90;
    final toPage = Affine2.forBox(
      x: b.x,
      y: b.y,
      w: b.w,
      h: b.h,
      rotationDegrees: s.number('rotation') ?? 0,
      flipH: flipH,
      flipV: flipV,
    );
    return NodeBox(
      Affine2.translation(-w / 2, -h / 2)
          .then(
            Affine2.scale(
              (upright ? flipV : flipH) ? -1 : 1,
              (upright ? flipH : flipV) ? -1 : 1,
            ),
          )
          .then(Affine2.rotationRadians(turn * 3.141592653589793 / 180))
          .then(Affine2.scale(flipH ? -1 : 1, flipV ? -1 : 1))
          .then(Affine2.translation(b.w / 2, b.h / 2))
          .then(toPage),
      w,
      h,
    );
  }

  static final RegExp _attribute = RegExp(r'^(?!xml)[A-Za-z_][A-Za-z0-9_.-]*$');
  static const Set<String> _own = {'id', 'label', 'link', 'placeholders'};

  Map<String, String> notesOf(Node n) => {
    'link': ?linkOf(n),
    for (final e in n.data.entries)
      if (!_own.contains(e.key) &&
          e.key != pageLinkKey &&
          !isDrawioKey(e.key) &&
          _attribute.hasMatch(e.key))
        e.key: e.value,
  };

  XmlPiece finish(KeptCell k, String parent) {
    var piece = k.piece!;
    final cell = k.cell;
    final notes = notesOf(k.node);
    final link = notes.remove('link');
    if (identical(piece, cell)) {
      if (notes.isNotEmpty || link != null) {
        piece = XmlPiece('UserObject', {
          'label': cell.attributes.remove('value') ?? '',
          'link': ?link,
          ...notes,
        })..content.add(cell);
        cell.attributes.remove('id');
      }
    } else {
      piece.attributes.removeWhere(
        (key, _) =>
            !_own.contains(key) && !isDrawioKey(key) && !notes.containsKey(key),
      );
      piece.attributes.addAll(notes);
      final was = piece.attributes['link'];
      if (link != null) {
        piece.attributes['link'] = link;
      } else if (k.changed.contains('U') && was != null) {
        piece.attributes.remove('link');
      }
    }
    piece.attributes['id'] = k.id;
    cell.attributes['parent'] = parent;
    return piece;
  }

  Iterable<XmlPiece> mergedOf(KeptCell k) sync* {
    for (final piece in k.merged) {
      _rename(piece, k.names);
      yield piece;
    }
  }

  List<XmlPiece> open(KeptCell k, PassedOver t) {
    final out = <XmlPiece>[];
    PassedOver? at = t;
    while (at != null && !at.written) {
      at.written = true;
      final parent = cellIn(at.piece)!.attributes['parent'];
      _rename(at.piece, {
        ...k.names,
        at.original: at.id,
        if (parent != null && !k.names.containsKey(parent))
          parent: k.isSpare || parent == root ? root : k.id,
      });
      out.insert(0, at.piece);
      at = k.through.where((o) => o.original == parent).firstOrNull;
    }
    return out;
  }

  static void _rename(XmlPiece piece, Map<String, String> names) {
    final cell = cellIn(piece)!;
    for (final (at, key) in [
      (piece, 'id'),
      (cell, 'id'),
      (cell, 'parent'),
      (cell, 'source'),
      (cell, 'target'),
    ]) {
      final was = at.attributes[key];
      if (was != null) at.attributes[key] = names[was] ?? was;
    }
  }
}
