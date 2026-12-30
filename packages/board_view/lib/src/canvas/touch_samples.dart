library;

import 'dart:collection';
import 'dart:typed_data';

typedef TouchSample = ({
  int timeUs,
  double x,
  double y,
  double pressure,
  double altitude,
  double azimuth,
});

final class TouchSamples {
  TouchSamples();

  static final TouchSamples instance = TouchSamples();

  static const int _maxPerTouch = 256;

  static const int _maxTouches = 16;

  static const int _headerBytes = 16;
  static const int _sampleBytes = 48;

  final LinkedHashMap<int, List<TouchSample>> _byTouch = LinkedHashMap();

  void addMessage(ByteData message) {
    var at = 0;
    while (at + _headerBytes <= message.lengthInBytes) {
      final touch = message.getInt64(at, Endian.host);
      final count = message.getInt64(at + 8, Endian.host);
      at += _headerBytes;
      if (count < 0 || at + count * _sampleBytes > message.lengthInBytes) {
        return;
      }
      for (var i = 0; i < count; i++, at += _sampleBytes) {
        double f(int k) => message.getFloat64(at + 8 + 8 * k, Endian.host);
        add(touch, (
          timeUs: message.getInt64(at, Endian.host),
          x: f(0),
          y: f(1),
          pressure: f(2),
          altitude: f(3),
          azimuth: f(4),
        ));
      }
    }
  }

  void add(int touch, TouchSample sample) {
    var list = _byTouch[touch];
    if (list == null) {
      if (_byTouch.length >= _maxTouches) {
        _byTouch.remove(_byTouch.keys.first);
      }
      list = _byTouch[touch] = [];
    }
    if (list.length >= _maxPerTouch) list.removeAt(0);
    list.add(sample);
  }

  List<TouchSample> take(int touch, int timeUs) {
    final list = _byTouch[touch];
    if (list == null) return const [];
    var n = 0;
    while (n < list.length && list[n].timeUs <= timeUs) {
      n++;
    }
    if (n == 0) return const [];
    final out = list.sublist(0, n);
    list.removeRange(0, n);
    return out;
  }

  void drop(int touch) => _byTouch.remove(touch);
}
