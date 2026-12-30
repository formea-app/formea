library;

import 'dart:typed_data';

final class Surface {
  Surface(this.left, this.top, this.width, this.height)
    : rgba = Uint8List(width * height * 4);

  final int left;

  final int top;

  final int width;

  final int height;

  final Uint8List rgba;

  void clear(int r, int g, int b) {
    final p = rgba;
    for (var i = 0; i < p.length; i += 4) {
      p[i] = r;
      p[i + 1] = g;
      p[i + 2] = b;
      p[i + 3] = 255;
    }
  }

  @pragma('vm:prefer-inline')
  void over(int i, int r, int g, int b, int a) {
    final p = rgba;
    if (a >= 255) {
      p[i] = r;
      p[i + 1] = g;
      p[i + 2] = b;
      p[i + 3] = 255;
      return;
    }
    final k = 255 - a;
    p[i] = r + (p[i] * k + 127) ~/ 255;
    p[i + 1] = g + (p[i + 1] * k + 127) ~/ 255;
    p[i + 2] = b + (p[i + 2] * k + 127) ~/ 255;
    p[i + 3] = a + (p[i + 3] * k + 127) ~/ 255;
  }

  void composite(Surface layer, {double opacity = 1, bool multiply = false}) {
    final o = (opacity.clamp(0.0, 1.0) * 255).round();
    if (o == 0) return;
    final src = layer.rgba, dst = rgba;
    for (var y = 0; y < layer.height; y++) {
      final dy = layer.top + y - top;
      if (dy < 0 || dy >= height) continue;
      for (var x = 0; x < layer.width; x++) {
        final dx = layer.left + x - left;
        if (dx < 0 || dx >= width) continue;
        final si = (y * layer.width + x) * 4;
        var sa = src[si + 3];
        if (sa == 0) continue;
        var sr = src[si], sg = src[si + 1], sb = src[si + 2];
        if (o < 255) {
          sr = (sr * o + 127) ~/ 255;
          sg = (sg * o + 127) ~/ 255;
          sb = (sb * o + 127) ~/ 255;
          sa = (sa * o + 127) ~/ 255;
        }
        final di = (dy * width + dx) * 4;
        if (!multiply) {
          over(di, sr, sg, sb, sa);
          continue;
        }
        final da = dst[di + 3];
        final ks = 255 - sa, kd = 255 - da;
        int mix(int s, int d) =>
            ((s * d + s * kd + d * ks + 127) ~/ 255).clamp(0, 255);
        dst[di] = mix(sr, dst[di]);
        dst[di + 1] = mix(sg, dst[di + 1]);
        dst[di + 2] = mix(sb, dst[di + 2]);
        dst[di + 3] = sa + (da * ks + 127) ~/ 255;
      }
    }
  }
}

final class Clip {
  const Clip(this.left, this.top, this.right, this.bottom, [this.alpha]);

  final int left;

  final int top;

  final int right;

  final int bottom;

  final Uint8List? alpha;

  bool get isEmpty => right <= left || bottom <= top;

  @pragma('vm:prefer-inline')
  int at(int x, int y) {
    final a = alpha;
    return a == null ? 255 : a[(y - top) * (right - left) + (x - left)];
  }
}
