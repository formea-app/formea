part of '../node.dart';

final class ImageNode extends Node with BoxedNode {
  ImageNode(super.id, super.props) : super._();

  static const Rect2 fullCrop = Rect2.fromLTRB(0, 0, 1, 1);

  @override
  String get kind => NodeKind.image;

  late final String? asset = props.string(K.asset);

  late final Rect2 crop = switch (props.list(K.crop)) {
    [final num l, final num t, final num r, final num b]
        when l.isFinite && t.isFinite && r.isFinite && b.isFinite =>
      Rect2.fromLTRB(l.toDouble(), t.toDouble(), r.toDouble(), b.toDouble()),
    _ => fullCrop,
  };

  late final String? alt = props.string(K.alt);

  late final double corner = () {
    final v = _real(props, K.corner, 0);
    return v > 0 ? v : 0.0;
  }();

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
    String? asset,
    Rect2 crop = fullCrop,
    String? alt,
    double corner = 0,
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
    if (asset != null) out[K.asset] = asset;
    if (crop != fullCrop) {
      out[K.crop] = [
        jsonNum(crop.left),
        jsonNum(crop.top),
        jsonNum(crop.right),
        jsonNum(crop.bottom),
      ];
    }
    if (alt != null) out[K.alt] = alt;
    if (corner != 0) out[K.corner] = jsonNum(corner);
    return out;
  }
}
