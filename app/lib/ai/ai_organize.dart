library;

import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

import '../recognition/text_recognizer.dart';
import 'ai_organize_layout.dart';

final class NoteBlock {
  const NoteBlock({
    required this.nodes,
    required this.text,
    required this.bounds,
  });

  final List<NodeId> nodes;

  final String text;

  final Rect2 bounds;

  bool get hasText => text.trim().isNotEmpty;
}

List<NoteBlock> pageBlocks(
  EditorController c, {
  List<RecognizedLine> handwriting = const [],
}) {
  final doc = c.document;
  final scene = c.scene;
  final page = doc.node(c.pageId);
  final items = <Node>[];
  for (final layer in doc.childrenOf(c.pageId)) {
    if (layer is! LayerNode ||
        doc.isLocked(layer.id) ||
        doc.isHidden(layer.id)) {
      continue;
    }
    for (final n in doc.childrenOf(layer.id)) {
      if (n is ConnectorNode || n.locked || n.hidden) continue;
      if (n is BoxedNode || n is GroupNode) items.add(n);
    }
  }
  final blocks = <NoteBlock>[];
  final loose = <Node>[];
  for (final n in items) {
    final text = _textOf(doc, n);
    if (text.isNotEmpty) {
      blocks.add(
        NoteBlock(nodes: [n.id], text: text, bounds: scene.boundsOf(n.id)),
      );
    } else {
      loose.add(n);
    }
  }
  final paper = page is PageNode ? page.paperRect : null;
  if (paper != null && handwriting.isNotEmpty) {
    final paras = _paragraphs(handwriting, paper);
    final owner = <Node, int>{};
    for (final n in loose) {
      if (n is! InkNode) continue;
      final r = scene.boundsOf(n.id);
      var best = -1.0;
      for (var i = 0; i < paras.length; i++) {
        if (!paras[i].rect.contains(r.center)) continue;
        final shared = r.inflate(0.5).intersection(paras[i].box);
        final area = shared == null ? 0.0 : shared.width * shared.height;
        if (area > best) {
          best = area;
          owner[n] = i;
        }
      }
    }
    for (var i = 0; i < paras.length; i++) {
      final para = paras[i];
      final mine = [
        for (final e in owner.entries)
          if (e.value == i) e.key,
      ];
      if (mine.isEmpty) continue;
      loose.removeWhere(mine.contains);
      blocks.add(
        NoteBlock(
          nodes: [for (final n in mine) n.id],
          text: para.text,
          bounds: scene.boundsOfAll([for (final n in mine) n.id])!,
        ),
      );
    }
  }
  final texted = blocks.length;
  for (final cluster in _clusters(loose, scene)) {
    final bounds = scene.boundsOfAll(cluster)!;
    int? near;
    var nearest = _attachReach;
    for (var i = 0; i < texted; i++) {
      final d = _gapBetween(bounds, blocks[i].bounds);
      if (d <= nearest) {
        nearest = d;
        near = i;
      }
    }
    if (near == null) {
      blocks.add(NoteBlock(nodes: cluster, text: '', bounds: bounds));
    } else {
      final b = blocks[near];
      blocks[near] = NoteBlock(
        nodes: [...b.nodes, ...cluster],
        text: b.text,
        bounds: b.bounds.union(bounds),
      );
    }
  }
  blocks.sort((a, b) {
    final dy = a.bounds.top - b.bounds.top;
    if (dy.abs() > 4) return dy.sign.toInt();
    return a.bounds.left.compareTo(b.bounds.left);
  });
  return blocks;
}

String _textOf(Document doc, Node n) {
  if (n is ShapeNode) return n.text.plainText.trim();
  if (n is GroupNode) {
    return [
      for (final child in doc.childrenOf(n.id)) _textOf(doc, child),
    ].where((t) => t.isNotEmpty).join('\n');
  }
  return '';
}

List<({Rect2 rect, Rect2 box, String text})> _paragraphs(
  List<RecognizedLine> lines,
  Rect2 paper,
) {
  final sorted = [...lines]..sort((a, b) => a.top.compareTo(b.top));
  final out = <({Rect2 rect, Rect2 last, List<String> lines})>[];
  for (final l in sorted) {
    final r = Rect2.fromLTWH(
      paper.left + l.left * paper.width,
      paper.top + l.top * paper.height,
      l.width * paper.width,
      l.height * paper.height,
    );
    int? best;
    var bestGap = double.infinity;
    for (var i = 0; i < out.length; i++) {
      final last = out[i].last;
      final gap = r.top - last.bottom;
      if (gap > r.height * 0.8 || gap < -r.height * 0.5) continue;
      final overlap =
          math.min(r.right, last.right) - math.max(r.left, last.left);
      if (overlap <= 0) continue;
      final aligned = (r.left - last.left).abs() <= r.height * 1.5;
      if (!aligned && overlap < 0.5 * math.min(r.width, last.width)) continue;
      if (gap < bestGap) {
        bestGap = gap;
        best = i;
      }
    }
    if (best != null) {
      final p = out[best];
      out[best] = (rect: p.rect.union(r), last: r, lines: [...p.lines, l.text]);
    } else {
      out.add((rect: r, last: r, lines: [l.text]));
    }
  }
  return [
    for (final p in out)
      (rect: p.rect.inflate(6), box: p.rect, text: p.lines.join(' ')),
  ];
}

const double _attachReach = 24;

double _gapBetween(Rect2 a, Rect2 b) {
  final dx = math.max(0.0, math.max(a.left - b.right, b.left - a.right));
  final dy = math.max(0.0, math.max(a.top - b.bottom, b.top - a.bottom));
  return math.sqrt(dx * dx + dy * dy);
}

List<List<NodeId>> _clusters(List<Node> nodes, SceneGeometry scene) {
  final rects = [for (final n in nodes) scene.boundsOf(n.id).inflate(6)];
  final parent = List.generate(nodes.length, (i) => i);
  int find(int i) => parent[i] == i ? i : parent[i] = find(parent[i]);
  for (var i = 0; i < nodes.length; i++) {
    for (var j = i + 1; j < nodes.length; j++) {
      if (rects[i].overlaps(rects[j])) parent[find(i)] = find(j);
    }
  }
  final groups = <int, List<NodeId>>{};
  for (var i = 0; i < nodes.length; i++) {
    (groups[find(i)] ??= []).add(nodes[i].id);
  }
  return groups.values.toList();
}

const int _maxBlockChars = 1500;

String organizePrompt(List<NoteBlock> blocks, List<int> numbers) {
  final lines = <String>[];
  for (var i = 0; i < blocks.length; i++) {
    if (!blocks[i].hasText) continue;
    numbers.add(i);
    var t = blocks[i].text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.length > _maxBlockChars) t = '${t.substring(0, _maxBlockChars)}…';
    lines.add('[${numbers.length}] $t');
  }
  return lines.join('\n');
}

typedef AiSection = ({String title, List<int> blocks});

List<AiSection>? parseSections(Object? data) {
  if (data case {'sections': final List<Object?> list}) {
    final out = <AiSection>[];
    for (final s in list) {
      if (s is! Map<String, Object?>) continue;
      final title = s['title'] is String ? (s['title']! as String).trim() : '';
      final blocks = [
        for (final b in s['blocks'] is List ? s['blocks']! as List : const [])
          if (b is num) b.toInt(),
      ];
      out.add((
        title: title.length > 200 ? title.substring(0, 200) : title,
        blocks: blocks,
      ));
    }
    return out.isEmpty ? null : out;
  }
  return null;
}

const double _margin = 36;

const double _canvasWidth = 640;

const double _titleSize = 18;

bool applyOrganize(
  EditorController c,
  List<NoteBlock> blocks,
  List<int> numbers,
  List<AiSection> sections,
) {
  if (blocks.isEmpty) return false;
  if (c.textEdit != null) c.commitTextEdit();
  final used = <int>{};
  final plan = <({String? title, List<int> blocks})>[];
  for (final s in sections) {
    final mine = <int>[];
    for (final n in s.blocks) {
      if (n < 1 || n > numbers.length) continue;
      final i = numbers[n - 1];
      if (used.add(i)) mine.add(i);
    }
    if (mine.isNotEmpty) {
      plan.add((title: s.title.isEmpty ? null : s.title, blocks: mine));
    }
  }
  if (plan.isEmpty) return false;
  final rest = [
    for (var i = 0; i < blocks.length; i++)
      if (blocks[i].hasText && !used.contains(i)) i,
  ];
  if (rest.isNotEmpty) plan.add((title: null, blocks: rest));
  final drawings = [
    for (var i = 0; i < blocks.length; i++)
      if (!blocks[i].hasText) i,
  ];
  if (drawings.isNotEmpty) plan.add((title: null, blocks: drawings));

  final doc = c.document;
  final page = doc.node(c.pageId);
  final paper = page is PageNode ? page.paperRect : null;
  final ruling = page is PageNode ? paperRuling(page) : null;
  var all = blocks.first.bounds;
  for (final b in blocks.skip(1)) {
    all = all.union(b.bounds);
  }
  final area = paper != null
      ? Rect2.fromLTRB(
          paper.left + _margin,
          paper.top + _margin,
          paper.right - _margin,
          paper.bottom - _margin,
        )
      : Rect2.fromLTWH(
          all.left,
          all.top,
          math.max(_canvasWidth, all.width),
          double.infinity,
        );

  final ops = <Op>[];
  final patches = <NodeId, Map<String, Object?>>{};
  final taken = <NodeId>{};
  NodeId fresh() {
    final id = c.newId(exclude: taken);
    taken.add(id);
    return id;
  }

  final items = <FlowItem>[];
  final titles = <int, Map<String, Object?>>{};
  final placed = <int, int>{};
  for (final section in plan) {
    final title = section.title;
    final flowsOn = identical(section.blocks, drawings);
    if (title != null) {
      final props = c.shapeProps(
        'basic.text',
        Rect2.fromLTWH(area.left, area.top, area.width, 28),
        parent: NodeId.root,
        order: 'V',
        extra: {
          K.fontSize: _titleSize,
          K.text: RichText([TextRun(title, bold: true)]).toJson(),
        },
      );
      titles[items.length] = props;
      items.add(
        FlowItem(
          width: area.width,
          height: (props[K.h] as num?)?.toDouble() ?? 28,
          title: true,
          section: true,
        ),
      );
    }
    for (var k = 0; k < section.blocks.length; k++) {
      final b = blocks[section.blocks[k]];
      final ink = b.nodes.every((id) => doc.node(id) is InkNode);
      placed[items.length] = section.blocks[k];
      items.add(
        FlowItem(
          width: b.bounds.width,
          height: b.bounds.height,
          section: title == null && k == 0 && !flowsOn,
          phase: ink && ruling != null
              ? (b.bounds.top - ruling.origin) % ruling.pitch
              : null,
        ),
      );
    }
  }
  final places = flowLayout(items, area, ruling: ruling, paged: paper != null);

  final layers = <({NodeId layer, String order})>[];
  {
    final layer = c.ensureLayer(ops);
    layers.add((layer: layer, order: doc.orderAtEnd(layer)));
  }
  final sheets = places.fold<int>(0, (m, p) => math.max(m, p.sheet));
  if (sheets > 0 && page is PageNode) {
    final pages = doc.pages;
    final at = pages.indexWhere((p) => p.id == c.pageId);
    final nextPageOrder = at >= 0 && at + 1 < pages.length
        ? pages[at + 1].order
        : null;
    var lastPageOrder = page.order;
    for (var n = 1; n <= sheets; n++) {
      final pageId = fresh();
      final layerId = fresh();
      final pageOrder = FractionalIndex.isValid(lastPageOrder)
          ? FractionalIndex.between(lastPageOrder, nextPageOrder)
          : doc.orderAtEnd(NodeId.root);
      lastPageOrder = pageOrder;
      ops
        ..add(
          CreateOp(
            pageId,
            NodeKind.page,
            Props(
              {
                  ...PageNode.createProps(
                    order: pageOrder,
                    name: 'Page ${pages.length + n}',
                  ),
                  for (final k in [K.grid, K.gridSize, K.snap])
                    if (page.props[k] != null) k: page.props[k],
                  ...page.paperProps,
                }
                ..remove(K.paperAsset)
                ..remove(K.paperAssetPage),
            ),
          ),
        )
        ..add(
          CreateOp(
            layerId,
            NodeKind.layer,
            Props(
              LayerNode.createProps(
                parent: pageId,
                order: FractionalIndex.between(null, null),
                name: 'Layer 1',
              ),
            ),
          ),
        );
      layers.add((layer: layerId, order: FractionalIndex.between(null, null)));
    }
  }
  String nextOrder(int sheet) {
    final l = layers[sheet];
    layers[sheet] = (
      layer: l.layer,
      order: FractionalIndex.between(l.order, null),
    );
    return l.order;
  }

  for (var i = 0; i < items.length; i++) {
    final at = places[i];
    final layer = layers[at.sheet].layer;
    if (titles[i] case final props?) {
      props
        ..[K.x] = at.topLeft.x
        ..[K.y] = at.topLeft.y
        ..[K.parent] = layer.value
        ..[K.order] = nextOrder(at.sheet);
      ops.add(CreateOp(fresh(), NodeKind.shape, Props(props)));
      continue;
    }
    final b = blocks[placed[i]!];
    final d = at.topLeft - b.bounds.topLeft;
    for (final id in b.nodes) {
      _move(doc, id, d, patches);
      if (at.sheet > 0) {
        (patches[id] ??= {})
          ..[K.parent] = layer.value
          ..[K.order] = nextOrder(at.sheet);
      }
    }
  }
  for (final e in patches.entries) {
    ops.add(UpdateOp(e.key, e.value));
  }
  c.apply(ops, label: 'Organize with AI');
  return true;
}

void _move(
  Document doc,
  NodeId id,
  Vec2 d,
  Map<NodeId, Map<String, Object?>> patches,
) {
  final n = doc.node(id);
  if (n is BoxedNode) {
    (patches[id] ??= {})
      ..[K.x] = n.x + d.x
      ..[K.y] = n.y + d.y;
  }
  for (final child in doc.childrenOf(id)) {
    _move(doc, child.id, d, patches);
  }
}
