library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';

final class MeasuredPath {
  MeasuredPath(this.path)
    : _metrics = path.computeMetrics().toList(growable: false) {
    var sum = 0.0;
    for (final m in _metrics) {
      sum += m.length;
    }
    length = sum;
  }

  final ui.Path path;

  final List<ui.PathMetric> _metrics;

  late final double length;

  ui.Path start(double share) {
    if (share >= 1) return path;
    final out = ui.Path();
    var left = math.max(0.0, share) * length;
    for (final m in _metrics) {
      if (left <= 0) break;
      final take = math.min(left, m.length);
      out.addPath(m.extractPath(0, take), ui.Offset.zero);
      left -= take;
    }
    return out;
  }

  ui.Offset? pointAt(double share) {
    if (_metrics.isEmpty) return null;
    var left = share.clamp(0.0, 1.0) * length;
    for (final m in _metrics) {
      if (left <= m.length) {
        return m.getTangentForOffset(left)?.position;
      }
      left -= m.length;
    }
    final last = _metrics.last;
    return last.getTangentForOffset(last.length)?.position;
  }
}

final class MeasuredSamples {
  MeasuredSamples(this.samples)
    : _along = List<double>.filled(samples.length, 0) {
    for (var i = 1; i < samples.length; i++) {
      final a = samples[i - 1], b = samples[i];
      _along[i] =
          _along[i - 1] +
          math.sqrt(math.pow(b.x - a.x, 2) + math.pow(b.y - a.y, 2));
    }
  }

  final List<InkSample> samples;

  final List<double> _along;

  double get length => _along.isEmpty ? 0 : _along.last;

  List<InkSample> start(double share) {
    if (samples.isEmpty || share <= 0) return const [];
    if (share >= 1 || length <= 0) return samples;
    final target = share * length;
    var i = 1;
    while (i < samples.length && _along[i] < target) {
      i++;
    }
    if (i >= samples.length) return samples;
    final a = samples[i - 1], b = samples[i];
    final span = _along[i] - _along[i - 1];
    final f = span <= 0 ? 1.0 : (target - _along[i - 1]) / span;
    return [
      ...samples.sublist(0, i),
      InkSample(
        a.x + (b.x - a.x) * f,
        a.y + (b.y - a.y) * f,
        pressure: a.pressure + (b.pressure - a.pressure) * f,
        altitude: a.altitude,
        azimuth: a.azimuth,
        timeMs: a.timeMs,
      ),
    ];
  }

  Vec2? pointAt(double share) {
    final s = start(share.clamp(1e-9, 1.0));
    if (s.isEmpty) return null;
    return Vec2(s.last.x, s.last.y);
  }
}

final class TextSweep {
  TextSweep(this.layout) {
    var sum = 0.0;
    for (final line in layout.result.lines) {
      sum += line.width;
    }
    _total = sum;
  }

  final ShapeTextLayout layout;

  late final double _total;

  bool get isEmpty => _total <= 0;

  ({LaidOutLine line, double x})? at(double p) {
    final lines = layout.result.lines;
    if (isEmpty) return null;
    var left = p.clamp(0.0, 1.0) * _total;
    for (final line in lines) {
      if (line.width <= 0) continue;
      if (left <= line.width) return (line: line, x: left);
      left -= line.width;
    }
    final last = lines.lastWhere((l) => l.width > 0);
    return (line: last, x: last.width);
  }

  ui.Path? clip(double p) {
    if (p >= 1 || isEmpty) return null;
    final out = ui.Path();
    final here = at(p);
    if (here == null || p <= 0) return out;
    const far = 1e6;
    final o = layout.origin;
    final top = o.y + here.line.top;
    return out
      ..addRect(ui.Rect.fromLTRB(-far, -far, far, top))
      ..addRect(
        ui.Rect.fromLTRB(
          -far,
          top,
          o.x + here.line.x + here.x,
          top + here.line.height,
        ),
      );
  }

  Vec2? tip(double p) {
    final here = at(p);
    if (here == null) return null;
    final line = here.line;
    final rise = 0.42 * (line.baseline - line.top);
    final period = math.max(1e-6, 0.55 * line.height);
    final phase = (here.x / period) % 1;
    final wave = phase < 0.5 ? phase * 2 : 2 - phase * 2;
    final ends = math.min(1.0, math.min(here.x, line.width - here.x) / period);
    return Vec2(
      layout.origin.x + line.x + here.x,
      layout.origin.y + line.baseline - rise * wave * math.max(0.0, ends),
    );
  }
}

Vec2 shadingPoint(Rect2 box, double share) {
  final s = share.clamp(0.0, 1.0) * 3;
  final pass = math.min(2, s.floor());
  final f = s - pass;
  final x = pass.isEven ? f : 1 - f;
  return Vec2(
    box.left + box.width * (0.2 + 0.6 * x),
    box.top + box.height * (0.3 + 0.2 * pass + 0.1 * f),
  );
}

double textGlideOf(RevealPhase phase) =>
    phase.duration <= 0 ? 0.08 : (0.25 / phase.duration).clamp(0.08, 0.3);

double textWritten(double p, double glide) =>
    ((p - glide) / (1 - glide)).clamp(0.0, 1.0);

double ease(double x) {
  final t = x.clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

Vec2 lerpVec(Vec2 a, Vec2 b, double t) =>
    Vec2(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t);
