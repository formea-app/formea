library;

import 'dart:collection';

import 'package:board_core/board_core.dart';

import 'text_paragraphs.dart';

final class ParagraphCache {
  ParagraphCache({this.capacity = defaultCapacity})
    : assert(capacity > 0, 'capacity must be positive');

  static const int defaultCapacity = 2000;

  final int capacity;

  final LinkedHashMap<_TextKey, TextParagraphs> _entries =
      LinkedHashMap<_TextKey, TextParagraphs>();

  int _builds = 0;

  int get length => _entries.length;

  int get builds => _builds;

  TextParagraphs obtain(TextLayoutRequest request) {
    final key = _TextKey(request);
    final hit = _entries.remove(key);
    if (hit != null) {
      _entries[key] = hit;
      return hit;
    }
    final built = buildTextParagraphs(request);
    _builds++;
    _entries[key] = built;
    while (_entries.length > capacity) {
      final oldest = _entries.keys.first;
      _entries.remove(oldest)!.dispose();
    }
    return built;
  }

  void clear() {
    for (final e in _entries.values) {
      e.dispose();
    }
    _entries.clear();
  }
}

final class FlutterTextMeasurer implements TextMeasurer {
  FlutterTextMeasurer({int capacity = ParagraphCache.defaultCapacity})
    : cache = ParagraphCache(capacity: capacity);

  final ParagraphCache cache;

  @override
  TextLayoutResult layout(TextLayoutRequest request) =>
      cache.obtain(request).result;

  TextParagraphs paragraphFor(TextLayoutRequest request) =>
      cache.obtain(request);

  void clear() => cache.clear();
}

final class _TextKey {
  _TextKey(this.request)
    : _hash = Object.hash(
        request.text,
        request.style,
        request.align,
        _width(request.maxWidth),
        Object.hashAll([
          for (final s in request.sectionStyles)
            Object.hash(s.align, s.bold, s.italic),
        ]),
      );

  final TextLayoutRequest request;
  final int _hash;

  static double _width(double w) => w.isNaN ? double.infinity : w;

  @override
  bool operator ==(Object other) {
    if (other is! _TextKey) return false;
    final a = request, b = other.request;
    if (identical(a, b)) return true;
    if (a.align != b.align ||
        _width(a.maxWidth) != _width(b.maxWidth) ||
        a.style != b.style ||
        a.text != b.text) {
      return false;
    }
    final sa = a.sectionStyles, sb = b.sectionStyles;
    if (identical(sa, sb)) return true;
    if (sa.length != sb.length) return false;
    for (var i = 0; i < sa.length; i++) {
      if (sa[i].align != sb[i].align ||
          sa[i].bold != sb[i].bold ||
          sa[i].italic != sb[i].italic) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => _hash;
}
