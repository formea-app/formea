part of '../node.dart';

final class InkSample {
  const InkSample(
    this.x,
    this.y, {
    this.pressure = 1,
    this.altitude,
    this.azimuth,
    this.timeMs,
  });

  final double x;

  final double y;

  final double pressure;

  final double? altitude;

  final double? azimuth;

  final int? timeMs;

  @override
  bool operator ==(Object other) =>
      other is InkSample &&
      other.x == x &&
      other.y == y &&
      other.pressure == pressure &&
      other.altitude == altitude &&
      other.azimuth == azimuth &&
      other.timeMs == timeMs;

  @override
  int get hashCode => Object.hash(x, y, pressure, altitude, azimuth, timeMs);

  @override
  String toString() =>
      'InkSample($x, $y, p: $pressure, tilt: $altitude/$azimuth, t: $timeMs)';
}

final class InkNode extends Node with BoxedNode {
  InkNode(super.id, super.props) : super._();

  @override
  String get kind => NodeKind.ink;

  late final InkBrush brush = InkBrush.fromId(props[K.brush]);

  late final ColorValue color =
      ColorValue.fromJson(props[K.color]) ?? ColorValue.ink;

  late final double size = () {
    final v = _real(props, K.size, 3);
    return v > 0 ? v : 3.0;
  }();

  late final double bw = () {
    final v = _real(props, K.bw, 0);
    return v > 0 ? v : w;
  }();

  late final double bh = () {
    final v = _real(props, K.bh, 0);
    return v > 0 ? v : h;
  }();

  late final List<InkSample> samples = _decodeSamples(props);

  static Map<String, Object?> encodeSamples(List<InkSample> input) {
    bool usable(double? v, {double limit = double.infinity}) =>
        v == null || (v.isFinite && v.abs() <= limit);
    final samples = [
      for (final s in input)
        if (usable(s.x, limit: 1e14) &&
            usable(s.y, limit: 1e14) &&
            usable(s.pressure) &&
            usable(s.altitude, limit: 1e9) &&
            usable(s.azimuth, limit: 1e9))
          s,
    ];
    final pts = <int>[];
    var px = 0, py = 0;
    for (var i = 0; i < samples.length; i++) {
      final qx = (samples[i].x * 10).round();
      final qy = (samples[i].y * 10).round();
      pts
        ..add(i == 0 ? qx : qx - px)
        ..add(i == 0 ? qy : qy - py);
      px = qx;
      py = qy;
    }
    final hasPressure = samples.any((s) => s.pressure != 1);
    final hasTilt =
        samples.isNotEmpty &&
        samples.every((s) => s.altitude != null && s.azimuth != null);
    final hasTime =
        samples.isNotEmpty && samples.every((s) => s.timeMs != null);
    return {
      K.pts: pts,
      K.prs: hasPressure
          ? [for (final s in samples) (s.pressure.clamp(0, 1) * 1000).round()]
          : null,
      K.tlt: hasTilt
          ? [
              for (final s in samples) ...[
                s.altitude!.round(),
                s.azimuth!.round(),
              ],
            ]
          : null,
      K.tms: hasTime
          ? [
              for (var i = 0; i < samples.length; i++)
                i == 0 ? 0 : samples[i].timeMs! - samples[i - 1].timeMs!,
            ]
          : null,
    };
  }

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
    InkBrush brush = InkBrush.pen,
    ColorValue color = ColorValue.ink,
    double size = 3,
    double? bw,
    double? bh,
    List<InkSample> samples = const [],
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
    if (brush != InkBrush.pen) out[K.brush] = brush.id;
    if (color != ColorValue.ink) out[K.color] = color.toHex();
    if (size != 3) out[K.size] = jsonNum(size);
    out[K.bw] = jsonNum(bw ?? w);
    out[K.bh] = jsonNum(bh ?? h);
    for (final e in encodeSamples(samples).entries) {
      final v = e.value;
      if (v != null && !(v is List && v.isEmpty)) out[e.key] = v;
    }
    return out;
  }
}

List<InkSample> _decodeSamples(Props props) {
  final pts = props.list(K.pts);
  if (pts == null || pts.length < 2) return const [];
  final prs = props.list(K.prs);
  final tlt = props.list(K.tlt);
  final tms = props.list(K.tms);
  int at(List<Object?> l, int i) => switch (l[i]) {
    final num v when v.isFinite => v.round(),
    _ => 0,
  };
  final n = pts.length ~/ 2;
  final out = <InkSample>[];
  var qx = 0, qy = 0, t = 0;
  for (var i = 0; i < n; i++) {
    qx += at(pts, 2 * i);
    qy += at(pts, 2 * i + 1);
    final hasTilt = tlt != null && 2 * i + 1 < tlt.length;
    final hasTime = tms != null && i < tms.length;
    if (hasTime) t += at(tms, i);
    out.add(
      InkSample(
        qx / 10,
        qy / 10,
        pressure: (prs != null && i < prs.length)
            ? (at(prs, i) / 1000).clamp(0.0, 1.0)
            : 1.0,
        altitude: hasTilt ? at(tlt, 2 * i).toDouble() : null,
        azimuth: hasTilt ? at(tlt, 2 * i + 1).toDouble() : null,
        timeMs: hasTime ? t : null,
      ),
    );
  }
  return List.unmodifiable(out);
}
