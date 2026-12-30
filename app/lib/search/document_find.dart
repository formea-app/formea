library;

import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:flutter/foundation.dart';

import '../pdf/backdrop_sources.dart' show pdfMimeType;
import '../pdf/pdf_backdrops.dart';
import '../pdf/pdf_engine.dart';
import '../session/clock.dart';
import 'document_words.dart' show PdfSheet, holdsHandwriting, sheetTitleOf;
import 'handwriting_reader.dart';
import 'ink_sheet.dart';

@immutable
final class FindHit {
  const FindHit(
    this.page,
    this.place,
    this.occurrence, {
    this.isInk = false,
    this.isTitle = false,
  });

  final NodeId page;

  final PlacedText? place;

  final bool isInk;

  final bool isTitle;

  final int occurrence;

  bool sameAs(FindHit other) =>
      page == other.page &&
      isInk == other.isInk &&
      isTitle == other.isTitle &&
      place?.node == other.place?.node &&
      place?.slot == other.place?.slot &&
      occurrence == other.occurrence;
}

typedef FindMark = ({List<List<Vec2>> quads, bool isCurrent});

final class DocumentFind extends ChangeNotifier {
  DocumentFind({
    required this.controller,
    required this.backdrops,
    required this.clock,
    this.handwriting,
  });

  static const Duration refreshDelay = Duration(milliseconds: 250);

  static const int _boxesKept = 24;

  final EditorController controller;

  final PdfBackdrops backdrops;

  final AppClock clock;

  final HandwritingReader? handwriting;

  bool _open = false;
  bool _disposed = false;

  bool _forCanvas = false;
  int _focusRequests = 0;
  String _typed = '';
  String _query = '';

  NodeId? _anchor;

  List<FindHit> _hits = const [];
  final Map<NodeId, List<FindHit>> _byPage = {};
  int _current = -1;

  final Map<NodeId, List<FindMark>> _marks = {};

  final Map<PdfSheet, String> _pdfWords = {};
  final LinkedHashMap<PdfSheet, PdfPageText> _boxes = LinkedHashMap();
  final Set<PdfSheet> _boxesAsked = {};
  final Set<PdfSheet> _unread = {};

  final Map<NodeId, ({List<InkNode> ink, InkWords words})> _ink = {};
  bool _inkLeft = false, _readingInk = false, _inkChanged = false;
  Map<String, String> _folded = {};
  bool _reading = false;

  void Function()? _unlisten;
  ScheduledTask? _refresh;

  bool get isOpen => _open;

  String get typed => _typed;

  bool get hasQuery => _query.isNotEmpty;

  List<FindHit> get hits => _hits;

  int get current => _current;

  int? get titleOfPage {
    if (_current < 0 || !_hits[_current].isTitle) return null;
    final page = _hits[_current].page;
    final at = controller.document.pages.indexWhere((p) => p.id == page);
    return at < 0 ? null : at + 1;
  }

  bool get isReading => _unread.isNotEmpty || _inkLeft;

  bool get missesHandwriting => !_readsInk && _nothingButInk;

  bool get mayMissHandwriting => _readsInk && _nothingButInk;

  bool get _readsInk => handwriting?.isAvailable ?? false;

  bool get _nothingButInk =>
      _open &&
      hasQuery &&
      _hits.isEmpty &&
      !isReading &&
      holdsHandwriting(controller.document);

  int get focusRequests => _focusRequests;

  void open() {
    if (controller.textEdit != null) controller.commitTextEdit();
    _start();
    _focusRequests++;
    notifyListeners();
  }

  void openAt(String typed, NodeId page) {
    _start();
    _forCanvas = true;
    _typed = typed;
    _query = searchQuery(typed);
    _anchor = controller.document.node(page) is PageNode ? page : null;
    _current = -1;
    _findAll();
    notifyListeners();
  }

  void close() {
    if (!_open) return;
    _open = false;
    _unlisten?.call();
    _unlisten = null;
    _refresh?.cancel();
    _refresh = null;
    _unread.clear();
    _inkLeft = false;
    _hits = const [];
    _byPage.clear();
    _marks.clear();
    _boxes.clear();
    _boxesAsked.clear();
    _folded = {};
    _current = -1;
    _anchor = null;
    notifyListeners();
  }

  set typed(String value) {
    if (value == _typed || !_open) return;
    _typed = value;
    final query = searchQuery(value);
    if (query != _query) {
      _query = query;
      final shown = _current < 0 ? null : _hits[_current].page;
      if (shown != controller.pageId) _anchor = controller.pageId;
      _current = -1;
      _findAll();
    }
    notifyListeners();
  }

  void next() => _step(1);

  void previous() => _step(-1);

  void _step(int by) {
    if (_hits.isEmpty) return;
    _current = _current < 0 ? 0 : (_current + by) % _hits.length;
    _anchor = _hits[_current].page;
    _marks.clear();
    revealCurrent();
    notifyListeners();
  }

  void canvasIsReady() {
    if (!_forCanvas) return;
    _forCanvas = false;
    revealCurrent();
  }

  void revealCurrent() {
    if (_current < 0) return;
    final hit = _hits[_current];
    final quads = _quadsOf(hit);
    if (quads == null) return;
    if (quads.isEmpty) {
      if (hit.page != controller.pageId) controller.showPage(hit.page);
      return;
    }
    final points = [for (final q in quads) ...q];
    controller.revealRect(
      hit.page,
      Rect2.fromPoints(points),
      lineHeight: quads.map((q) => q[0].distanceTo(q[3])).reduce(math.min),
    );
  }

  List<FindMark> marksOf(NodeId page) {
    if (!_open || _query.isEmpty) return const [];
    return _marks[page] ??= _marksOf(page);
  }

  List<FindMark> _marksOf(NodeId page) {
    final hits = _byPage[page];
    if (hits == null) return const [];
    final shown = _current < 0 ? null : _hits[_current];
    final quads = <Object?, List<List<List<Vec2>>>?>{};
    return [
      for (final h in hits)
        if (!h.isTitle)
          if (_pick(
                quads.putIfAbsent(
                  h.isInk ? _ink : h.place,
                  () => _allQuadsOf(h),
                ),
                h.occurrence,
              )
              case final q? when q.isNotEmpty)
            (quads: q, isCurrent: identical(h, shown)),
    ];
  }

  List<List<Vec2>>? _quadsOf(FindHit hit) =>
      _pick(_allQuadsOf(hit), hit.occurrence);

  static List<List<Vec2>>? _pick(List<List<List<Vec2>>>? all, int occurrence) =>
      all == null
      ? null
      : all.isEmpty
      ? const []
      : all[math.min(occurrence, all.length - 1)];

  List<List<List<Vec2>>>? _allQuadsOf(FindHit hit) => switch (hit.place) {
    final PlacedText place => matchQuads(controller.scene, place, _query),
    null when hit.isTitle => const [],
    null when hit.isInk => _inkQuads(hit.page),
    null => _pdfQuads(hit.page),
  };

  List<List<List<Vec2>>> _inkQuads(NodeId page) => [
    if (_ink[page]?.words case final words?)
      for (final m in findInText(words.text, _query))
        [
          for (final r in words.boxesOf(m.start, m.end))
            [r.topLeft, r.topRight, r.bottomRight, r.bottomLeft],
        ],
  ];

  List<List<List<Vec2>>>? _pdfQuads(NodeId id) {
    final page = controller.document.node(id);
    final sheet = page is PageNode ? _pdfOf(page) : null;
    if (page is! PageNode || sheet == null) return const [];
    final text = _boxes[sheet];
    if (text == null) {
      unawaited(_askBoxes(sheet));
      return null;
    }
    final paper = page.paperRect!;
    final size = _sizes[sheet]!;
    final scale = math.min(paper.width / size.x, paper.height / size.y);
    final left = paper.left + (paper.width - size.x * scale) / 2;
    final top = paper.top + (paper.height - size.y * scale) / 2;
    return [
      for (final m in findInText(text.text, _query))
        [
          for (final r in text.linesOf(m.start, m.end))
            [
              for (final (x, y) in [
                (r.left, r.top),
                (r.right, r.top),
                (r.right, r.bottom),
                (r.left, r.bottom),
              ])
                Vec2(left + x * scale, top + y * scale),
            ],
        ],
    ];
  }

  final Map<PdfSheet, Vec2> _sizes = {};

  Future<void> _askBoxes(PdfSheet sheet) async {
    if (!_boxesAsked.add(sheet)) return;
    final file = await backdrops.pdfOf(sheet.asset);
    if (!_open || _disposed) return;
    final known = file != null && sheet.page < file.pageCount;
    final text = known ? await file.text(sheet.page) : PdfPageText.none;
    if (!_open || _disposed) return;
    _boxesAsked.remove(sheet);
    final size = known ? file.pageSize(sheet.page) : null;
    final usable = size != null && size.width > 0 && size.height > 0;
    _sizes[sheet] = usable ? Vec2(size.width, size.height) : const Vec2(1, 1);
    _boxes[sheet] = usable ? text : PdfPageText.none;
    while (_boxes.length > _boxesKept) {
      _boxes.remove(_boxes.keys.first);
    }
    _marks.clear();
    if (_current >= 0) {
      final hit = _hits[_current];
      if (hit.place == null && !hit.isTitle && _pdfOfId(hit.page) == sheet) {
        revealCurrent();
      }
    }
    notifyListeners();
  }

  void _start() {
    if (_open) return;
    _open = true;
    _anchor = controller.pageId;
    _unlisten = controller.document.changes.listen((_) => _onDocument());
    _findAll();
    unawaited(_readPdfs());
    unawaited(_readInk());
  }

  void _onDocument() {
    _marks.clear();
    notifyListeners();
    _refresh ??= clock.schedule(refreshDelay, () {
      _refresh = null;
      if (!_open || _disposed) return;
      _findAll();
      unawaited(_readPdfs());
      unawaited(_readInk());
      notifyListeners();
    });
  }

  PdfSheet? _pdfOf(PageNode page) {
    final asset = page.paperAsset;
    if (asset == null || controller.assets[asset]?.mime != pdfMimeType) {
      return null;
    }
    return (asset: asset, page: page.paperAssetPage);
  }

  PdfSheet? _pdfOfId(NodeId id) => switch (controller.document.node(id)) {
    final PageNode p => _pdfOf(p),
    _ => null,
  };

  void _findAll() {
    final before = _current < 0 ? null : _hits[_current];
    _byPage.clear();
    _marks.clear();
    if (_query.isNotEmpty) {
      final folded = _folded;
      _folded = {};
      for (final p in controller.document.pages) {
        _findOn(p, folded);
      }
    }
    _collect(before);
  }

  void _findOn(PageNode page, Map<String, String> folded) {
    final hits = <FindHit>[];
    void look(String text, PlacedText? place) {
      var i = text.indexOf(_query), n = 0;
      while (i >= 0) {
        hits.add(FindHit(page.id, place, n++));
        i = text.indexOf(_query, i + _query.length);
      }
    }

    if (sheetTitleOf(page) case final title?
        when foldForSearch(title).contains(_query)) {
      hits.add(FindHit(page.id, null, 0, isTitle: true));
    }
    if (_pdfWords[_pdfOf(page)] case final words?) look(words, null);
    for (final t in textsOnPage(controller.document, page.id)) {
      look(_folded[t.text] ??= folded[t.text] ?? foldForSearch(t.text), t);
    }
    if (_ink[page.id] case final hand?) {
      final found = findInText(hand.words.text, _query).length;
      for (var n = 0; n < found; n++) {
        hits.add(FindHit(page.id, null, n, isInk: true));
      }
    }
    if (hits.isEmpty) {
      _byPage.remove(page.id);
    } else {
      _byPage[page.id] = hits;
    }
  }

  void _collect(FindHit? before) {
    _hits = [for (final p in controller.document.pages) ...?_byPage[p.id]];
    _marks.clear();
    if (before != null) {
      _current = _hits.indexWhere((h) => h.sameAs(before));
      if (_current >= 0) return;
      _anchor = before.page;
      _current = _firstFromAnchor();
      return;
    }
    _current = _firstFromAnchor();
    if (_current >= 0) revealCurrent();
  }

  int _firstFromAnchor() {
    if (_hits.isEmpty) return -1;
    final pages = controller.document.pages;
    final from = math.max(0, pages.indexWhere((p) => p.id == _anchor));
    for (var i = 0; i < pages.length; i++) {
      final page = pages[(from + i) % pages.length];
      if (_unread.contains(_pdfOf(page))) return -1;
      final hits = _byPage[page.id];
      if (hits != null) return _hits.indexOf(hits.first);
    }
    return -1;
  }

  Future<void> _readPdfs() async {
    _unread
      ..clear()
      ..addAll([
        for (final p in controller.document.pages)
          if (_pdfOf(p) case final s? when !_pdfWords.containsKey(s)) s,
      ]);
    if (_reading) return;
    _reading = true;
    try {
      while (_open && !_disposed && _unread.isNotEmpty) {
        final sheet = _nextUnread();
        final file = await backdrops.pdfOf(sheet.asset);
        final known = file != null && sheet.page < file.pageCount;
        final words = known ? (await file.text(sheet.page)).text : '';
        if (_disposed) return;
        _pdfWords[sheet] = foldForSearch(words);
        if (!_open) return;
        _unread.remove(sheet);
        _arrived(sheet);
      }
    } finally {
      _reading = false;
    }
  }

  PdfSheet _nextUnread() {
    final pages = controller.document.pages;
    final from = math.max(0, pages.indexWhere((p) => p.id == _anchor));
    for (var i = 0; i < pages.length; i++) {
      final s = _pdfOf(pages[(from + i) % pages.length]);
      if (s != null && _unread.contains(s)) return s;
    }
    return _unread.first;
  }

  void _arrived(PdfSheet sheet) {
    if (_query.isNotEmpty) {
      final before = _current < 0 ? null : _hits[_current];
      for (final p in controller.document.pages) {
        if (_pdfOf(p) == sheet) _findOn(p, _folded);
      }
      _collect(before);
    }
    notifyListeners();
  }

  Future<void> _readInk() async {
    final reader = handwriting;
    if (reader == null || !reader.isAvailable) return;
    _inkLeft = true;
    _inkChanged = true;
    if (_readingInk) return;
    _readingInk = true;
    try {
      while (_open && !_disposed && _inkChanged) {
        _inkChanged = false;
        for (final next in _inkToRead()) {
          if (_inkChanged) break;
          final words = next.ink.isEmpty
              ? InkWords.none
              : await reader.wordsOf(InkSheet.of(next.page, next.ink));
          if (_disposed) return;
          _ink[next.page] = (ink: next.ink, words: words ?? InkWords.none);
          if (!_open) return;
          _inkArrived(next.page);
          await Future<void>.delayed(Duration.zero);
          if (_disposed || !_open) return;
        }
      }
      _inkLeft = false;
      if (!_disposed && _open) notifyListeners();
    } finally {
      _readingInk = false;
    }
  }

  List<({NodeId page, List<InkNode> ink})> _inkToRead() {
    final document = controller.document, pages = document.pages;
    final from = math.max(0, pages.indexWhere((p) => p.id == _anchor));
    final out = <({NodeId page, List<InkNode> ink})>[];
    for (var i = 0; i < pages.length; i++) {
      final id = pages[(from + i) % pages.length].id;
      final ink = handwritingOn(document, id);
      final known = _ink[id]?.ink ?? const [];
      if (ink.length != known.length ||
          ink.indexed.any((n) => !identical(n.$2, known[n.$1]))) {
        out.add((page: id, ink: ink));
      }
    }
    return out;
  }

  void _inkArrived(NodeId id) {
    final page = controller.document.node(id);
    if (_query.isEmpty || page is! PageNode) return;
    final before = _current < 0 ? null : _hits[_current];
    _findOn(page, _folded);
    _collect(before);
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _unlisten?.call();
    _refresh?.cancel();
    super.dispose();
  }
}
