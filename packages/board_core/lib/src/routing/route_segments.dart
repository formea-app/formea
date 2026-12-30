library;

import 'dart:math' as math;

import '../geometry/path_builder.dart';
import '../geometry/path_data.dart';
import '../geometry/vec2.dart';

sealed class RouteSegment {
  const RouteSegment();

  Vec2 get start;

  Vec2 get end;

  double get length;

  Vec2 get startTangent;

  Vec2 get endTangent;

  RouteSegment tailAfter(double s);

  RouteSegment headBefore(double s);
}

final class LineSegment extends RouteSegment {
  const LineSegment(this.start, this.end);

  @override
  final Vec2 start;

  @override
  final Vec2 end;

  @override
  double get length => start.distanceTo(end);

  @override
  Vec2 get startTangent => end - start;

  @override
  Vec2 get endTangent => end - start;

  @override
  RouteSegment tailAfter(double s) {
    final l = length;
    return LineSegment(l == 0 ? end : start.lerp(end, s / l), end);
  }

  @override
  RouteSegment headBefore(double s) {
    final l = length;
    return LineSegment(start, l == 0 ? start : start.lerp(end, s / l));
  }
}

final class CubicSegment extends RouteSegment {
  CubicSegment(this.start, this.c1, this.c2, this.end);

  @override
  final Vec2 start;

  final Vec2 c1;

  final Vec2 c2;

  @override
  final Vec2 end;

  static const int _samples = 48;

  late final List<double> _arc = _arcTable();

  List<double> _arcTable() {
    final out = List<double>.filled(_samples + 1, 0);
    var prev = start;
    for (var i = 1; i <= _samples; i++) {
      final p = pointAt(i / _samples);
      out[i] = out[i - 1] + prev.distanceTo(p);
      prev = p;
    }
    return out;
  }

  Vec2 pointAt(double t) {
    final mt = 1 - t;
    return start * (mt * mt * mt) +
        c1 * (3 * mt * mt * t) +
        c2 * (3 * mt * t * t) +
        end * (t * t * t);
  }

  @override
  double get length => _arc.last;

  @override
  Vec2 get startTangent {
    for (final v in [c1 - start, c2 - start, end - start]) {
      if (v.lengthSquared > 1e-24) return v;
    }
    return Vec2.zero;
  }

  @override
  Vec2 get endTangent {
    for (final v in [end - c2, end - c1, end - start]) {
      if (v.lengthSquared > 1e-24) return v;
    }
    return Vec2.zero;
  }

  double _parameterAt(double s) {
    final arc = _arc;
    if (s <= 0) return 0;
    if (s >= arc.last) return 1;
    var lo = 1;
    var hi = arc.length - 1;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (arc[mid] < s) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    final span = arc[lo] - arc[lo - 1];
    final f = span == 0 ? 0.0 : (s - arc[lo - 1]) / span;
    return (lo - 1 + f) / _samples;
  }

  (CubicSegment, CubicSegment) _split(double t) {
    final p01 = start.lerp(c1, t);
    final p12 = c1.lerp(c2, t);
    final p23 = c2.lerp(end, t);
    final a = p01.lerp(p12, t);
    final b = p12.lerp(p23, t);
    final m = a.lerp(b, t);
    return (CubicSegment(start, p01, a, m), CubicSegment(m, b, p23, end));
  }

  @override
  RouteSegment tailAfter(double s) => _split(_parameterAt(s)).$2;

  @override
  RouteSegment headBefore(double s) => _split(_parameterAt(s)).$1;
}

double segmentsLength(List<RouteSegment> segments) {
  var sum = 0.0;
  for (final s in segments) {
    sum += s.length;
  }
  return sum;
}

Vec2 initialDirection(List<RouteSegment> segments) {
  for (final s in segments) {
    final t = s.startTangent;
    if (t.lengthSquared > 1e-24) return t.normalized();
  }
  return Vec2.zero;
}

Vec2 finalDirection(List<RouteSegment> segments) {
  for (var i = segments.length - 1; i >= 0; i--) {
    final t = segments[i].endTangent;
    if (t.lengthSquared > 1e-24) return t.normalized();
  }
  return Vec2.zero;
}

List<RouteSegment> trimSegments(
  List<RouteSegment> segments,
  double startCut,
  double endCut,
) {
  final a = startCut.isFinite && startCut > 0 ? startCut : 0.0;
  final b = endCut.isFinite && endCut > 0 ? endCut : 0.0;
  if (segments.isEmpty || (a == 0 && b == 0)) return segments;
  final total = segmentsLength(segments);
  if (total <= 0) return segments;
  if (a + b >= total) {
    final m = _pointAtLength(segments, total * a / (a + b));
    return [LineSegment(m, m)];
  }
  return _cutEnd(_cutStart(segments, a), b);
}

Vec2 _pointAtLength(List<RouteSegment> segments, double s) {
  var acc = 0.0;
  for (final seg in segments) {
    final l = seg.length;
    if (acc + l >= s && l > 0) {
      final local = s - acc;
      if (local <= 0) return seg.start;
      if (local >= l) return seg.end;
      return seg.tailAfter(local).start;
    }
    acc += l;
  }
  return segments.last.end;
}

List<RouteSegment> _cutStart(List<RouteSegment> segments, double cut) {
  if (cut <= 0) return segments;
  var acc = 0.0;
  for (var i = 0; i < segments.length; i++) {
    final l = segments[i].length;
    if (acc + l > cut) {
      final local = cut - acc;
      final head = local <= 0 ? segments[i] : segments[i].tailAfter(local);
      return [head, ...segments.sublist(i + 1)];
    }
    acc += l;
  }
  final e = segments.last.end;
  return [LineSegment(e, e)];
}

List<RouteSegment> _cutEnd(List<RouteSegment> segments, double cut) {
  if (cut <= 0) return segments;
  var acc = 0.0;
  for (var i = segments.length - 1; i >= 0; i--) {
    final l = segments[i].length;
    if (acc + l > cut) {
      final keep = l - (cut - acc);
      final tail = keep >= l ? segments[i] : segments[i].headBefore(keep);
      return [...segments.sublist(0, i), tail];
    }
    acc += l;
  }
  final s = segments.first.start;
  return [LineSegment(s, s)];
}

PathData segmentsToPath(List<RouteSegment> segments, Vec2 fallback) {
  final b = PathBuilder();
  if (segments.isEmpty) {
    b
      ..moveTo(fallback.x, fallback.y)
      ..lineTo(fallback.x, fallback.y);
    return b.toPath();
  }
  b.moveTo(segments.first.start.x, segments.first.start.y);
  for (final s in segments) {
    switch (s) {
      case LineSegment(:final end):
        b.lineTo(end.x, end.y);
      case CubicSegment(:final c1, :final c2, :final end):
        b.cubicTo(c1.x, c1.y, c2.x, c2.y, end.x, end.y);
    }
  }
  return b.toPath();
}

List<RouteSegment> polylineSegments(List<Vec2> points) {
  final out = <RouteSegment>[];
  for (var i = 1; i < points.length; i++) {
    if (points[i] != points[i - 1]) {
      out.add(LineSegment(points[i - 1], points[i]));
    }
  }
  if (out.isEmpty && points.isNotEmpty) {
    out.add(LineSegment(points.first, points.first));
  }
  return out;
}

List<RouteSegment> roundedPolylineSegments(List<Vec2> points, double radius) {
  if (!(radius > 0) || !radius.isFinite || points.length < 3) {
    return polylineSegments(points);
  }
  final out = <RouteSegment>[];
  var cursor = points.first;
  for (var i = 1; i < points.length - 1; i++) {
    final prev = points[i - 1], corner = points[i], next = points[i + 1];
    final inV = corner - prev, outV = next - corner;
    final inLen = inV.length, outLen = outV.length;
    if (inLen == 0 || outLen == 0) continue;
    final dIn = inV / inLen, dOut = outV / outLen;
    final cos = dIn.dot(dOut).clamp(-1.0, 1.0);
    final r = math.min(radius, math.min(inLen, outLen) / 2);
    if (cos > 1 - 1e-9 || cos < -1 + 1e-9 || r <= 0) continue;
    final p0 = corner - dIn * r;
    final p1 = corner + dOut * r;
    if (p0 != cursor) out.add(LineSegment(cursor, p0));
    final phi = math.acos(cos);
    final rho = r / math.tan(phi / 2);
    final h = 4 / 3 * math.tan(phi / 4) * rho;
    out.add(CubicSegment(p0, p0 + dIn * h, p1 - dOut * h, p1));
    cursor = p1;
  }
  if (points.last != cursor) out.add(LineSegment(cursor, points.last));
  if (out.isEmpty) out.add(LineSegment(points.first, points.first));
  return out;
}
