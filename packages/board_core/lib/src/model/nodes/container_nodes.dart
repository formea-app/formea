part of '../node.dart';

final class DocNode extends Node {
  DocNode(super.id, super.props) : super._();

  @override
  String get kind => NodeKind.doc;

  @override
  NodeId? get parent => null;

  @override
  String get order => '';

  late final String? title = props.string(K.title);

  late final BoardProfile profile = BoardProfile.fromId(props[K.profile]);

  late final String? cover = props.string(K.cover);

  late final ColorValue? coverColor = ColorValue.fromJson(props[K.coverColor]);

  static Map<String, Object?> createProps({
    String? title,
    BoardProfile profile = BoardProfile.board,
    String? name,
    Map<String, String>? data,
    String? cover,
    ColorValue? coverColor,
  }) => {
    K.title: ?title,
    if (profile != BoardProfile.board) K.profile: profile.id,
    K.name: ?name,
    if (data != null && data.isNotEmpty) K.data: data,
    K.cover: ?cover,
    if (coverColor != null) K.coverColor: coverColor.toHex(),
  };
}

final class PageNode extends Node {
  PageNode(super.id, super.props) : super._();

  @override
  String get kind => NodeKind.page;

  late final ColorValue? background = ColorValue.fromJson(props[K.bg]);

  late final GridKind grid = GridKind.fromId(props[K.grid]);

  late final double gridSize = () {
    final v = _real(props, K.gridSize, 20);
    return v > 0 ? v : 20.0;
  }();

  late final bool snap = props.flag(K.snap) ?? false;

  late final Vec2? paperSize = () {
    final w = _real(props, K.paperW, 0);
    final h = _real(props, K.paperH, 0);
    return w.isFinite && h.isFinite && w > 0 && h > 0 ? Vec2(w, h) : null;
  }();

  late final Rect2? paperRect = () {
    final s = paperSize;
    return s == null ? null : Rect2.fromLTWH(0, 0, s.x, s.y);
  }();

  late final String? paper = props.string(K.paper);

  late final String? paperAsset = props.string(K.paperAsset);

  late final int paperAssetPage = () {
    final v = props[K.paperAssetPage];
    return v is num && v.isFinite && v >= 0 ? v.floor() : 0;
  }();

  late final List<PageRecording> recordings = List.unmodifiable(
    PageRecording.listOf(props[K.recordings]),
  );

  late final String? title = () {
    final v = props.string(K.pageTitle)?.trim() ?? '';
    return v.isEmpty ? null : v;
  }();

  Map<String, Object?> get paperProps => paperSize == null
      ? const {}
      : {
          for (final k in const [
            K.paperW,
            K.paperH,
            K.paper,
            K.bg,
            K.paperAsset,
            K.paperAssetPage,
          ])
            if (props[k] != null) k: props[k],
        };

  static Map<String, Object?> createProps({
    NodeId? parent = NodeId.root,
    String? order,
    String? name,
    bool locked = false,
    bool hidden = false,
    String? link,
    Map<String, String>? data,
    ColorValue? background,
    GridKind grid = GridKind.dots,
    double gridSize = 20,
    bool snap = false,
    Vec2? paperSize,
    String? paper,
    String? paperAsset,
    int paperAssetPage = 0,
  }) {
    final out = <String, Object?>{};
    _putCommon(
      out,
      parent: parent,
      order: order,
      name: name,
      locked: locked,
      hidden: hidden,
      link: link,
      data: data,
    );
    if (background != null) out[K.bg] = background.toHex();
    if (grid != GridKind.dots) out[K.grid] = grid.id;
    if (gridSize != 20) out[K.gridSize] = jsonNum(gridSize);
    if (snap) out[K.snap] = true;
    if (paperSize != null) {
      out[K.paperW] = jsonNum(paperSize.x);
      out[K.paperH] = jsonNum(paperSize.y);
    }
    if (paper != null) out[K.paper] = paper;
    if (paperAsset != null) out[K.paperAsset] = paperAsset;
    if (paperAssetPage > 0) out[K.paperAssetPage] = paperAssetPage;
    return out;
  }
}

final class LayerNode extends Node {
  LayerNode(super.id, super.props) : super._();

  @override
  String get kind => NodeKind.layer;

  static Map<String, Object?> createProps({
    NodeId? parent,
    String? order,
    String? name,
    bool locked = false,
    bool hidden = false,
    String? link,
    Map<String, String>? data,
  }) {
    final out = <String, Object?>{};
    _putCommon(
      out,
      parent: parent,
      order: order,
      name: name,
      locked: locked,
      hidden: hidden,
      link: link,
      data: data,
    );
    return out;
  }
}

final class GroupNode extends Node {
  GroupNode(super.id, super.props) : super._();

  @override
  String get kind => NodeKind.group;

  static Map<String, Object?> createProps({
    NodeId? parent,
    String? order,
    String? name,
    bool locked = false,
    bool hidden = false,
    String? link,
    Map<String, String>? data,
  }) {
    final out = <String, Object?>{};
    _putCommon(
      out,
      parent: parent,
      order: order,
      name: name,
      locked: locked,
      hidden: hidden,
      link: link,
      data: data,
    );
    return out;
  }
}

final class SceneNode extends Node with BoxedNode {
  SceneNode(super.id, super.props) : super._();

  @override
  String get kind => NodeKind.scene;

  static Map<String, Object?> createProps({
    NodeId? parent,
    String? order,
    String? name,
    bool locked = false,
    bool hidden = false,
    String? link,
    Map<String, String>? data,
    double x = 0,
    double y = 0,
    double w = 100,
    double h = 100,
    double rotation = 0,
    bool flipH = false,
    bool flipV = false,
    double opacity = 1,
  }) {
    final out = <String, Object?>{};
    _putCommon(
      out,
      parent: parent,
      order: order,
      name: name,
      locked: locked,
      hidden: hidden,
      link: link,
      data: data,
    );
    _putBox(
      out,
      x: x,
      y: y,
      w: w,
      h: h,
      rotation: rotation,
      flipH: flipH,
      flipV: flipV,
      opacity: opacity,
    );
    return out;
  }
}
