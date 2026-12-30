library;

import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:board_view/board_view.dart';
import 'package:flutter/foundation.dart';

import 'backdrop_sources.dart';
import 'pdf_engine.dart';

typedef BackdropAssetLookup =
    ({Uint8List bytes, String mime})? Function(String assetId);

const List<int> backdropWidthSteps = [
  128,
  192,
  256,
  384,
  512,
  768,
  1024,
  1536,
  2048,
  3072,
  4096,
];

typedef _Page = (String asset, int page);

final class PdfBackdrops extends ChangeNotifier implements PageBackdrops {
  PdfBackdrops({
    required this.engine,
    required this.lookup,
    this.maxPixels = 32 << 20,
    this.maxImagePixels = 12 << 20,
    this.maxPending = 6,
  });

  final PdfEngine engine;

  final BackdropAssetLookup lookup;

  final int maxPixels;

  final int maxImagePixels;

  final int maxPending;

  final Map<String, _Slot> _slots = {};
  final LinkedHashMap<(String, int, int), ui.Image> _cache = LinkedHashMap();
  final Map<_Page, SplayTreeMap<int, ui.Image>> _byPage = {};
  final Set<_Page> _failed = {};
  final LinkedHashMap<(String, int, int), _Job> _queue = LinkedHashMap();
  final Map<(String, int, int), _Job> _running = {};
  int _pixels = 0;
  bool _disposed = false;

  int get cachedPixels => _pixels;

  int get cachedImages => _cache.length;

  int get rendering => _running.length;

  int get pending => _queue.length;

  @override
  ui.Image? imageFor(String assetId, int page, double widthPx) {
    if (_disposed || page < 0) return null;
    final slot = _slotOf(assetId);
    if (slot == null || slot.failed || _failed.contains((assetId, page))) {
      return null;
    }
    final source = slot.source;
    if (source != null && page >= source.pageCount) return null;
    final want = _stepFor(source, page, widthPx);
    final images = _byPage[(assetId, page)];
    final sharp = images == null ? null : _atLeast(images, want);
    if (sharp != null) return _touch((assetId, page, sharp));
    _request(assetId, page, want, awaited: false);
    final blurry = images?.lastKey();
    return blurry == null ? null : _touch((assetId, page, blurry));
  }

  @override
  Future<ui.Image?> load(String assetId, int page, double widthPx) async {
    if (_disposed || page < 0) return null;
    final slot = _slotOf(assetId);
    if (slot == null) return null;
    await slot.opening;
    final source = slot.source;
    if (_disposed || source == null || page >= source.pageCount) return null;
    final want = _stepFor(source, page, widthPx);
    final images = _byPage[(assetId, page)];
    if ((images == null || _atLeast(images, want) == null) &&
        !_failed.contains((assetId, page))) {
      await _request(assetId, page, want, awaited: true).done.future;
    }
    return imageFor(assetId, page, widthPx);
  }

  Future<Uint8List?> encodedPage(String assetId, int page, int widthPx) async {
    final slot = _slotOf(assetId);
    if (slot == null) return null;
    await slot.opening;
    final source = slot.source;
    if (_disposed || source == null || page < 0 || page >= source.pageCount) {
      return null;
    }
    ui.Image? image;
    try {
      image = await source.render(page, _capped(source, page, widthPx));
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data?.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } on Object {
      return null;
    } finally {
      image?.dispose();
    }
  }

  Future<int?> pageCountOf(String assetId) async {
    final slot = _slotOf(assetId);
    if (slot == null) return null;
    await slot.opening;
    return slot.source?.pageCount;
  }

  Future<PdfFile?> pdfOf(String assetId) async {
    final slot = _slotOf(assetId);
    if (slot == null) return null;
    await slot.opening;
    if (_disposed) return null;
    return switch (slot.source) {
      PdfBackdropSource(:final file) => file,
      _ => null,
    };
  }

  _Slot? _slotOf(String assetId) {
    final known = _slots[assetId];
    if (known != null) return known;
    final found = lookup(assetId);
    if (found == null) return null;
    final slot = _Slot();
    _slots[assetId] = slot;
    slot.opening = openBackdropSource(found.bytes, found.mime, engine).then((
      s,
    ) {
      if (_disposed) {
        unawaited(s?.close());
        return;
      }
      slot.source = s;
      slot.failed = s == null;
      _pump();
    });
    return slot;
  }

  int _stepFor(BackdropSource? source, int page, double widthPx) {
    var step = backdropWidthSteps.last;
    for (final s in backdropWidthSteps) {
      if (s >= widthPx) {
        step = s;
        break;
      }
    }
    if (source == null) return step;
    return math.min(step, _capped(source, page, step));
  }

  int _capped(BackdropSource source, int page, int widthPx) {
    final aspect = source.aspect(page);
    final fit = math.sqrt(maxImagePixels / aspect).floor();
    return math.max(1, math.min(widthPx, fit));
  }

  static int? _atLeast(SplayTreeMap<int, ui.Image> images, int width) =>
      images.containsKey(width) ? width : images.firstKeyAfter(width);

  ui.Image _touch((String, int, int) key) {
    final image = _cache.remove(key)!;
    _cache[key] = image;
    return image;
  }

  void _insert((String, int, int) key, ui.Image image) {
    final (asset, page, width) = key;
    _evict(key);
    final older = _byPage[(asset, page)];
    if (older != null) {
      for (final w in older.keys.where((w) => w < width).toList()) {
        _evict((asset, page, w));
      }
    }
    final images = _byPage.putIfAbsent((asset, page), SplayTreeMap.new);
    _cache[key] = image;
    images[width] = image;
    _pixels += image.width * image.height;
    while (_pixels > maxPixels && _cache.length > 1) {
      _evict(_cache.keys.first);
    }
  }

  void _evict((String, int, int) key) {
    final image = _cache.remove(key);
    if (image == null) return;
    final (asset, page, width) = key;
    final images = _byPage[(asset, page)];
    images?.remove(width);
    if (images != null && images.isEmpty) _byPage.remove((asset, page));
    _pixels -= image.width * image.height;
    image.dispose();
  }

  _Job _request(String asset, int page, int width, {required bool awaited}) {
    final key = (asset, page, width);
    final running = _running[key];
    if (running != null) return running;
    final job = _queue.remove(key) ?? _Job(key);
    job.awaited |= awaited;
    _queue[key] = job;
    _dropStale();
    _pump();
    return job;
  }

  void _dropStale() {
    while (_queue.length > maxPending) {
      final stale = _queue.entries.firstWhere(
        (e) => !e.value.awaited,
        orElse: () => _queue.entries.first,
      );
      if (stale.value.awaited) return;
      _queue.remove(stale.key);
      stale.value.done.complete();
    }
  }

  void _pump() {
    if (_disposed || _running.isNotEmpty) return;
    for (final key in _queue.keys.toList().reversed) {
      final slot = _slots[key.$1];
      if (slot == null || !slot.opened) continue;
      final job = _queue.remove(key)!;
      final source = slot.source;
      if (source == null || key.$2 >= source.pageCount) {
        job.done.complete();
        continue;
      }
      _running[key] = job;
      unawaited(_run(source, job));
      return;
    }
  }

  Future<void> _run(BackdropSource source, _Job job) async {
    final (asset, page, width) = job.key;
    try {
      final image = await source.render(page, _capped(source, page, width));
      if (_disposed) {
        image.dispose();
        return;
      }
      _insert(job.key, image);
      notifyListeners();
    } on Object {
      _failed.add((asset, page));
    } finally {
      _running.remove(job.key);
      job.done.complete();
      _pump();
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final image in _cache.values) {
      image.dispose();
    }
    _cache.clear();
    _byPage.clear();
    _pixels = 0;
    for (final job in _queue.values) {
      job.done.complete();
    }
    _queue.clear();
    for (final slot in _slots.values) {
      unawaited(slot.source?.close());
    }
    _slots.clear();
    super.dispose();
  }
}

final class _Slot {
  late final Future<void> opening;
  BackdropSource? source;
  bool failed = false;

  bool get opened => source != null || failed;
}

final class _Job {
  _Job(this.key);

  final (String, int, int) key;

  bool awaited = false;

  final Completer<void> done = Completer<void>();
}
