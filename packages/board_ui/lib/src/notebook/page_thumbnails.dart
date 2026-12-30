library;

import 'dart:async';
import 'dart:ui' as ui;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../theme/board_theme.dart';

class PageThumbnails extends ChangeNotifier {
  PageThumbnails({
    required this.controller,
    this.images,
    this.backdrops,
    this.pixelWidth = 240,
    this.debounce = const Duration(milliseconds: 350),
  }) {
    _unlisten = controller.changes.listen(_onChange);
    images?.addListener(_onAssets);
    backdrops?.addListener(_onAssets);
  }

  final EditorController controller;

  final AssetImages? images;

  final PageBackdrops? backdrops;

  final double pixelWidth;

  final Duration debounce;

  final Map<NodeId, _Thumb> _thumbs = {};
  final Map<NodeId, int> _watchers = {};
  final List<NodeId> _queue = [];
  void Function()? _unlisten;
  Timer? _timer;
  bool _busy = false;
  bool _disposed = false;
  int _assets = 0;

  ui.Image? imageOf(NodeId id) => _thumbs[id]?.image;

  void watch(NodeId id) {
    _watchers.update(id, (n) => n + 1, ifAbsent: () => 1);
    _enqueueIfStale(id);
  }

  void unwatch(NodeId id) {
    final n = (_watchers[id] ?? 0) - 1;
    if (n > 0) {
      _watchers[id] = n;
    } else {
      _watchers.remove(id);
    }
  }

  void _onChange(EditorChange change) {
    if (!change.has(EditorChange.document) || _disposed) return;
    _timer?.cancel();
    _timer = Timer(debounce, _refresh);
  }

  void _onAssets() {
    _assets++;
    _timer?.cancel();
    _timer = Timer(debounce, _refresh);
  }

  void _refresh() {
    if (_disposed) return;
    _thumbs.removeWhere((id, t) {
      final gone = controller.document.node(id) is! PageNode;
      if (gone) _disposeLater(t.image);
      return gone;
    });
    _watchers.keys.toList().forEach(_enqueueIfStale);
  }

  int _signature(NodeId id) => Object.hashAll([
    for (final n in controller.document.descendantsOf(id, includeSelf: true))
      identityHashCode(n),
  ]);

  bool _fresh(NodeId id) {
    final have = _thumbs[id];
    return have != null &&
        have.signature == _signature(id) &&
        have.assets == _assets;
  }

  void _enqueueIfStale(NodeId id) {
    if (_disposed || controller.document.node(id) is! PageNode) return;
    if (_fresh(id) || _queue.contains(id)) return;
    _queue.add(id);
    unawaited(_pump());
  }

  Future<void> _pump() async {
    if (_busy) return;
    _busy = true;
    try {
      while (_queue.isNotEmpty && !_disposed) {
        final id = _queue.removeAt(0);
        final page = controller.document.node(id);
        if (!_watchers.containsKey(id) || page is! PageNode || _fresh(id)) {
          continue;
        }
        final signature = _signature(id);
        final assets = _assets;
        final width = page.paperSize?.x ?? controller.scene.boundsOf(id).width;
        final ratio = width > 0 ? (pixelWidth / width).clamp(0.02, 1.0) : 0.25;
        final ui.Image image;
        try {
          image = await renderPageToImage(
            controller.scene,
            id,
            pixelRatio: ratio,
            images: images,
            backdrops: backdrops,
            background: page.paperSize == null
                ? page.background ?? ColorValue.white
                : null,
          );
        } on Object {
          continue;
        }
        if (_disposed) {
          image.dispose();
          return;
        }
        final old = _thumbs[id];
        _thumbs[id] = _Thumb(image, signature, assets);
        if (old != null) _disposeLater(old.image);
        notifyListeners();
      }
    } finally {
      _busy = false;
    }
  }

  void _disposeLater(ui.Image image) {
    SchedulerBinding.instance.addPostFrameCallback((_) => image.dispose());
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _unlisten?.call();
    images?.removeListener(_onAssets);
    backdrops?.removeListener(_onAssets);
    for (final t in _thumbs.values) {
      t.image.dispose();
    }
    _thumbs.clear();
    super.dispose();
  }
}

final class _Thumb {
  _Thumb(this.image, this.signature, this.assets);

  final ui.Image image;
  final int signature;
  final int assets;
}

class PageThumbnail extends StatefulWidget {
  const PageThumbnail({
    super.key,
    required this.thumbnails,
    required this.page,
  });

  final PageThumbnails thumbnails;

  final PageNode page;

  @override
  State<PageThumbnail> createState() => _PageThumbnailState();
}

class _PageThumbnailState extends State<PageThumbnail> {
  @override
  void initState() {
    super.initState();
    widget.thumbnails.watch(widget.page.id);
  }

  @override
  void didUpdateWidget(PageThumbnail old) {
    super.didUpdateWidget(old);
    if (old.page.id != widget.page.id ||
        !identical(old.thumbnails, widget.thumbnails)) {
      old.thumbnails.unwatch(old.page.id);
      widget.thumbnails.watch(widget.page.id);
    }
  }

  @override
  void dispose() {
    widget.thumbnails.unwatch(widget.page.id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.thumbnails,
    builder: (context, _) {
      final page = widget.page;
      final size = page.paperSize ?? const Vec2(400, 300);
      final image = widget.thumbnails.imageOf(page.id);
      if (image == null) {
        return PaperPreview(
          template: page.paper,
          paperWidth: size.x,
          paperHeight: size.y,
          color: page.background ?? ColorValue.white,
        );
      }
      return AspectRatio(
        aspectRatio: image.width / image.height,
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: BoardTheme.of(context).thumbShadow,
            ),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0x24000000), width: 0.5),
              ),
              child: RawImage(image: image, fit: BoxFit.fill),
            ),
          ),
        ),
      );
    },
  );
}
