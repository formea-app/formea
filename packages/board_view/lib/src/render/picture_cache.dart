library;

import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';

import 'convert.dart';
import 'media_painter.dart';
import 'node_painter.dart';
import 'paint_context.dart';
import 'shape_painter.dart';

const Set<String> _boxedIgnored = {
  K.x,
  K.y,
  K.rot,
  K.flipH,
  K.flipV,
  K.parent,
  K.order,
  K.name,
  K.locked,
  K.link,
  K.data,
  K.hidden,
};

const Set<String> _connectorIgnored = {
  K.parent,
  K.order,
  K.name,
  K.locked,
  K.link,
  K.data,
  K.hidden,
};

final class NodePicture {
  NodePicture._(
    this._cache,
    this.node,
    this.pageSpace,
    this.maxFontSize,
    this._deps,
  );

  final NodePictureCache _cache;

  Node node;

  final bool pageSpace;

  final double maxFontSize;

  final List<Object?> _deps;

  bool _suspect = false;
  int _frame = -1;
  ui.Picture? _full;
  ui.Picture? _bare;
  ui.Picture? _shadow;
  bool _shadowDone = false;
  Node? _matrixNode;
  final Float64List _matrix = Float64List(16);
  final Float64List _shadowMatrix = Float64List(16);

  bool get hasText => maxFontSize > 0;

  ui.Picture picture({bool withText = true}) {
    if (withText || !hasText) {
      return _full ??= _cache._record(node, PaintDetail.full);
    }
    return _bare ??= _cache._record(node, PaintDetail.noText);
  }

  ui.Picture? get shadow {
    if (!_shadowDone) {
      _shadowDone = true;
      _shadow = _cache._recordShadow(node);
    }
    return _shadow;
  }

  Float64List get matrix {
    _updateMatrices();
    return _matrix;
  }

  Float64List get shadowMatrix {
    _updateMatrices();
    return _shadowMatrix;
  }

  void _updateMatrices() {
    if (identical(_matrixNode, node)) return;
    _matrixNode = node;
    final m = nodeToPage(node, _cache.scene) ?? Affine2.identity;
    writeMatrix4Storage(m, _matrix);
    writeMatrix4Storage(
      Affine2(m.a, m.b, m.c, m.d, m.tx + shadowOffset.x, m.ty + shadowOffset.y),
      _shadowMatrix,
    );
  }

  void _dispose() {
    _full?.dispose();
    _bare?.dispose();
    _shadow?.dispose();
    _full = _bare = _shadow = null;
  }
}

final class NodePictureCache {
  NodePictureCache(
    this.scene, {
    this.capacity = defaultCapacity,
    PaintContext context = const PaintContext(),
  }) : _context = context.copyWith(shadows: false) {
    _unlisten = scene.geometryChanged.listen(_onGeometryChanged);
    _context.images?.addListener(_onImagesChanged);
  }

  static const int defaultCapacity = 8000;

  final SceneGeometry scene;

  final int capacity;

  PaintContext _context;

  PaintContext get context => _context;
  late final void Function() _unlisten;
  final LinkedHashMap<NodeId, NodePicture> _entries = LinkedHashMap();
  int _frame = 0;
  int _recordings = 0;
  bool _disposed = false;

  int get recordings => _recordings;

  int get length => _entries.length;

  ColorValue get background => _context.background;

  set background(ColorValue value) {
    if (value == _context.background) return;
    _context = _context.copyWith(background: value);
    _entries.removeWhere((_, e) {
      if (!e.pageSpace) return false;
      e._dispose();
      return true;
    });
  }

  NodePicture? entryFor(Node node) {
    assert(!_disposed, 'NodePictureCache used after dispose');
    final id = node.id;
    var e = _entries[id];
    if (e != null) {
      if (identical(e.node, node) && !e._suspect) return _touch(e);
      if (e.pageSpace == paintsInPageSpace(node) && _stillValid(e, node)) {
        e
          ..node = node
          .._suspect = false;
        return _touch(e);
      }
      _entries.remove(id);
      e._dispose();
    }
    e = _create(node);
    if (e == null) return null;
    _entries[id] = e;
    e._frame = _frame;
    _trim();
    return e;
  }

  void beginFrame() => _frame++;

  void endFrame() => _trim();

  void invalidate(NodeId id) => _entries.remove(id)?._dispose();

  void clear() {
    for (final e in _entries.values) {
      e._dispose();
    }
    _entries.clear();
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _unlisten();
    _context.images?.removeListener(_onImagesChanged);
    clear();
  }

  NodePicture _touch(NodePicture e) {
    if (e._frame != _frame) {
      e._frame = _frame;
      final id = e.node.id;
      _entries
        ..remove(id)
        ..[id] = e;
    }
    return e;
  }

  void _trim() {
    while (_entries.length > capacity) {
      final oldest = _entries.values.first;
      if (oldest._frame == _frame) return;
      _entries.remove(oldest.node.id);
      oldest._dispose();
    }
  }

  void _onGeometryChanged(Set<NodeId> ids) {
    for (final id in ids) {
      final e = _entries[id];
      if (e == null) continue;
      if (scene.document.node(id) == null) {
        _entries.remove(id);
        e._dispose();
      } else {
        e._suspect = true;
      }
    }
  }

  void _onImagesChanged() {
    for (final e in _entries.values) {
      if (e.node is ImageNode) e._suspect = true;
    }
  }

  List<Object?> _depsOf(Node node) => switch (node) {
    ShapeNode() => [scene.shapeGeometry(node), scene.textLayout(node)],
    ConnectorNode() => [scene.routeOf(node.id), scene.labelsOf(node.id)],
    ImageNode() => [imageStateOf(node, _context.images)],
    _ => const [],
  };

  bool _stillValid(NodePicture e, Node node) {
    final old = e.node;
    if (old.kind != node.kind) return false;
    final ignored = e.pageSpace ? _connectorIgnored : _boxedIgnored;
    if (!_samePropsExcept(old.props, node.props, ignored)) return false;
    final deps = _depsOf(node);
    if (deps.length != e._deps.length) return false;
    for (var i = 0; i < deps.length; i++) {
      if (!identical(deps[i], e._deps[i])) return false;
    }
    return true;
  }

  NodePicture? _create(Node node) {
    final double maxFont;
    switch (node) {
      case ShapeNode():
        final layout = scene.textLayout(node);
        maxFont = !scene.shapes.has(node.shape)
            ? math.max(
                placeholderLabelSize,
                layout?.request.style.fontSize ?? 0,
              )
            : layout == null
            ? 0
            : maxFontSizeOf(layout.result, layout.request.style);
      case ConnectorNode():
        var m = 0.0;
        for (final l in scene.labelsOf(node.id)) {
          m = math.max(m, maxFontSizeOf(l.result, l.request.style));
        }
        maxFont = m;
      case InkNode() || ImageNode():
        maxFont = 0;
      case UnknownNode():
        if (scene.boxOf(node.id) == null) return null;
        maxFont = placeholderLabelSize;
      default:
        return null;
    }
    return NodePicture._(
      this,
      node,
      paintsInPageSpace(node),
      maxFont,
      _depsOf(node),
    );
  }

  ui.Picture _record(Node node, PaintDetail detail) {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    paintNode(canvas, node, scene, _context.copyWith(detail: detail));
    _recordings++;
    return recorder.endRecording();
  }

  ui.Picture? _recordShadow(Node node) {
    if (node is! ShapeNode || !scene.shapes.has(node.shape)) return null;
    final geometry = scene.shapeGeometry(node);
    if (!castsShadow(node, geometry)) return null;
    final recorder = ui.PictureRecorder();
    paintShapeShadow(ui.Canvas(recorder), node, geometry);
    _recordings++;
    return recorder.endRecording();
  }
}

bool _samePropsExcept(Props a, Props b, Set<String> ignored) {
  var counted = 0;
  for (final k in a.keys) {
    if (ignored.contains(k)) continue;
    counted++;
    if (!b.has(k)) return false;
    final va = a[k], vb = b[k];
    if (!identical(va, vb) && !jsonEquals(va, vb)) return false;
  }
  for (final k in b.keys) {
    if (!ignored.contains(k)) counted--;
  }
  return counted == 0;
}
