library;

import 'package:board_core/board_core.dart';

import 'drawio_original.dart';
import 'drawio_xml.dart';

const String _gone = '';

const int _maxAround = 64;

final RegExp _placeholder = RegExp('%([^%{}\\s"\'=;]+)%');

List<Node> withoutReplaced(Iterable<Node> nodes) {
  final all = nodes.toList();
  return all.any((n) => n.data.keys.any(isDrawioKey))
      ? _Cleaner(all).clean()
      : all;
}

SceneGeometry sceneWithoutReplaced(SceneGeometry scene) {
  final nodes = scene.document.toNodeList();
  final clean = withoutReplaced(nodes);
  for (var i = 0; i < nodes.length; i++) {
    if (!identical(nodes[i], clean[i])) {
      return SceneGeometry(
        Document.fromNodes(clean),
        scene.shapes,
        textMeasurer: scene.textMeasurer,
        router: scene.router,
      );
    }
  }
  return scene;
}

typedef _Property = (NodeId, String);

final class _Cleaner {
  _Cleaner(this._nodes) {
    for (final n in _nodes) {
      _byId[n.id] = n;
      if (OriginalPart.of(n) case final part? when part.isLabel) {
        if (part.digests['T'] == digestsOf(n)['T']) {
          (_labels[part.cell] ??= []).add(n);
        }
      }
      if (OriginalPage.of(n)?.diagram['id'] case final id?) _pages.add(id);
    }
  }

  final List<Node> _nodes;
  final Map<NodeId, Node> _byId = {};

  final Map<String, List<Node>> _labels = {};

  final Set<String> _pages = {};

  final Set<_Property> _shownBefore = {}, _shown = {};

  List<Node> clean() {
    final records = [for (final n in _nodes) _record(n)];
    final out = {for (final p in _shownBefore.difference(_shown)) p};
    final gone = <NodeId, Set<String>>{};
    for (final (id, name) in out) {
      (gone[id] ??= {}).add(name);
    }
    return [
      for (final (i, n) in _nodes.indexed)
        _put(n, records[i], gone[n.id] ?? const {}),
    ];
  }

  _Open? _record(Node n) {
    final was = OriginalCell.of(n);
    if (was == null) return null;
    final now = digestsOf(n);
    final changed = {
      for (final side in const ['T', 'E', 'U', 'N', 'I'])
        if (was.digests[side] != now[side]) side,
    };
    final text = changed.contains('T') || changed.contains('E');
    final open = _Open(was, changed);
    final xml = was.xml;
    if (xml != null) {
      final piece = XmlPiece.parse(xml);
      final cell = piece == null ? null : cellIn(piece);
      if (piece == null || cell == null) {
        open.isStub = changed.isNotEmpty;
        return open;
      }
      open.piece = piece;
      final kept = switch (n) {
        LayerNode() => !changed.contains('N'),
        _ when was.labelApart => !text && _hasLabel(n, was.id),
        _ => !text,
      };
      _label(open, n, piece, kept: kept);
      open.isDescribed = kept || !was.labelApart;
      if (changed.contains('I') && n is ImageNode) {
        final style = StyleText.parse(cell.attributes['style'] ?? '');
        if (!(style['image'] ?? '').endsWith(',$assetInStyle')) {
          cell.attributes['style'] = '${style..['image'] = ''}';
          open.isChanged = true;
        }
      }
    }
    for (final xml in was.merged) {
      final piece = XmlPiece.parse(xml);
      final isLabel =
          n is! ConnectorNode ||
          piece == null ||
          cellIn(piece)?.attributes['vertex'] == '1';
      if (piece != null) {
        _label(open, n, piece, kept: !text || !isLabel, erase: false);
      }
      if (text && isLabel) {
        open.isChanged = true;
      } else {
        open.merged.add(xml);
      }
    }
    if (text && was.merged.isNotEmpty && n is! ConnectorNode) {
      open.isStub = true;
    }
    for (final t in was.through) {
      final piece = XmlPiece.parse(t.xml);
      final kept = !t.labelApart || _hasLabel(n, _idOf(piece));
      if (piece != null) _label(open, n, piece, kept: kept);
      open.through.add(
        kept || piece == null
            ? t
            : (
                xml: '$piece',
                x: t.x,
                y: t.y,
                labelApart: t.labelApart,
                held: t.held,
              ),
      );
    }
    return open;
  }

  static String _idOf(XmlPiece? piece) =>
      piece == null ? '' : idOfPiece(piece) ?? '';

  bool _hasLabel(Node owner, String cell) => (_labels[cell] ?? const []).any(
    (n) =>
        n.parent == owner.id || owner is ImageNode && n.parent == owner.parent,
  );

  void _label(
    _Open open,
    Node n,
    XmlPiece piece, {
    required bool kept,
    bool erase = true,
  }) {
    final wrapped = piece.name != 'mxCell';
    if (wrapped && piece.attributes['placeholders'] == '1') {
      for (final m in _placeholder.allMatches(
        piece.attributes['label'] ?? '',
      )) {
        final own = !identical(piece, open.piece) ? piece.attributes : null;
        if (own?.containsKey(m[1]!) ?? false) continue;
        if (_holderOf(n, m[1]!) case final id?) {
          (kept ? _shown : _shownBefore).add((id, m[1]!));
        }
      }
    }
    if (kept || !erase) return;
    for (final (at, key) in [(piece, 'label'), (cellIn(piece), 'value')]) {
      if (at?.attributes[key]?.isNotEmpty ?? false) {
        at!.attributes[key] = '';
        open.isChanged = true;
      }
    }
  }

  NodeId? _holderOf(Node n, String name) {
    Node? at = n;
    for (var i = 0; at != null && i < _maxAround; i++) {
      if (at.data.containsKey(name)) return at.id;
      if (_rootOf(at)?.attributes.containsKey(name) ?? false) return at.id;
      at = _byId[at.parent];
    }
    return null;
  }

  static XmlPiece? _rootOf(Node n) => switch (OriginalPage.of(n)?.root) {
    final root? => XmlPiece.parse(root),
    _ => null,
  };

  Node _put(Node n, _Open? open, Set<String> gone) {
    final data = {
      for (final e in (n.props.map(K.data) ?? const {}).entries)
        if (!gone.contains(e.key)) e.key: e.value,
    };
    var changed = gone.isNotEmpty;
    void set(String key, String record) {
      changed = true;
      data[key] = record;
    }

    if (open != null) {
      if (open.piece case final piece? when piece.name != 'mxCell') {
        _notes(open, n, piece, data);
      }
      if (open.encode() case final record?) set(originalCellKey, record);
    }
    if (OriginalPart.of(n) case final part?) {
      final now = digestsOf(n)['T'];
      if (part.digests['T'] != now && part.digests['T'] != _gone) {
        set(
          originalPartKey,
          OriginalPart(
            cell: part.cell,
            isLabel: part.isLabel,
            node: part.node,
            digests: {...part.digests, 'T': _gone},
          ).encode(),
        );
      }
    }
    if (OriginalPage.of(n) case final page?) {
      final root = gone.isEmpty ? null : _rootOf(n);
      root?.attributes.removeWhere((name, _) => gone.contains(name));
      if (root != null || (page.diagram['name'] ?? '') != (n.name ?? '')) {
        set(
          originalPageKey,
          OriginalPage(
            diagram: {...page.diagram, 'name': n.name ?? ''}
              ..removeWhere((k, v) => k == 'name' && v.isEmpty),
            model: page.model,
            file: page.file,
            root: root?.toString() ?? page.root,
            digests: page.digests,
          ).encode(),
        );
      }
    }
    final describes =
        n is! ImageNode || n.alt == null || (open?.isDescribed ?? true);
    if (!changed && describes) return n;
    return n.patched({if (changed) K.data: data, if (!describes) K.alt: null});
  }

  void _notes(_Open open, Node n, XmlPiece piece, Map<String, Object?> data) {
    final link = piece.attributes['link'];
    if (link != null) {
      final page = pageInLink(link);
      final unlinked =
          page != null && n.linkedPage == null && _pages.contains(page);
      if (unlinked || open.changed.contains('U') && n.link != link) {
        open.isChanged = true;
        n.link == null
            ? piece.attributes.remove('link')
            : piece.attributes['link'] = n.link!;
      }
    }
    const own = {'id', 'label', 'link', 'placeholders'};
    for (final key in piece.attributes.keys.toList()) {
      if (own.contains(key) || isDrawioKey(key)) continue;
      final now = data[key];
      if (now == piece.attributes[key]) continue;
      open.isChanged = true;
      now is String
          ? piece.attributes[key] = now
          : piece.attributes.remove(key);
    }
  }
}

final class _Open {
  _Open(this.was, this.changed);

  final OriginalCell was;

  final Set<String> changed;

  XmlPiece? piece;
  final List<String> merged = [];
  final List<PassedCell> through = [];

  bool isChanged = false;

  bool isDescribed = true;

  bool isStub = false;

  String? encode() {
    final digests = {...was.digests, for (final side in changed) side: _gone};
    if (!isChanged &&
        !isStub &&
        changed.every((side) => was.digests[side] == _gone)) {
      return null;
    }
    return OriginalCell(
      id: was.id,
      xml: isStub ? null : piece?.toString(),
      box: was.box,
      frame: was.frame,
      node: was.node,
      digests: digests,
      way: was.way,
      merged: isStub ? const [] : merged,
      through: isStub ? const [] : through,
      labelApart: was.labelApart,
      pieces: was.pieces,
    ).encode();
  }
}
