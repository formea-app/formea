library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../session/clock.dart';
import '../storage/library_store.dart';
import 'handwriting_reader.dart';
import 'ink_sheet.dart';

typedef InkTaker = Future<InkTaken?> Function(InkRequest request);

Future<InkTaken?> takeInkOffThread(InkRequest request) =>
    compute(takeInk, request, debugLabel: 'handwriting of a document');

final class HandwritingIndex extends ChangeNotifier
    with WidgetsBindingObserver {
  HandwritingIndex({
    required this.library,
    required this.reader,
    InkTaker? take,
  }) : _take = take ?? ((r) async => takeInk(r));

  static const Duration settled = Duration(minutes: 1);

  static const Duration _soon = Duration(seconds: 2);

  static const int _batch = 50;

  final LibraryStore library;

  final HandwritingReader reader;

  final InkTaker _take;
  final Map<String, InkFile> _files = {};

  final Map<String, DateTime> _failed = {};

  bool _started = false, _working = false, _inFront = true;
  int _searches = 0;
  ScheduledTask? _next;

  bool get isAvailable => reader.isAvailable;

  AppClock get _clock => reader.clock;

  String? get _language => reader.languages().firstOrNull;

  void start() {
    if (_started || !isAvailable) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    HardwareKeyboard.instance.addHandler(_onKey);
    library.addListener(_poke);
    _poke();
  }

  @override
  void dispose() {
    if (_started) {
      _started = false;
      WidgetsBinding.instance.removeObserver(this);
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
      HardwareKeyboard.instance.removeHandler(_onKey);
      library.removeListener(_poke);
    }
    _next?.cancel();
    super.dispose();
  }

  void _onPointer(PointerEvent e) {
    if (e is! PointerHoverEvent) reader.touched();
  }

  bool _onKey(KeyEvent e) {
    reader.touched();
    return false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _inFront =
        state == AppLifecycleState.resumed ||
        state == AppLifecycleState.inactive;
    if (_inFront) _poke();
  }

  void searchBegan() {
    _searches++;
    _poke();
  }

  void searchEnded() => _searches--;

  Future<Map<String, InkWords>> wordsOf(String id) async {
    if (!isAvailable) return const {};
    final file = await _load(id);
    return {for (final e in file.pages.entries) e.key: e.value.words};
  }

  Future<bool> isWaiting(LibraryEntry entry) async =>
      isAvailable &&
      _failed[entry.id] != entry.modifiedAt &&
      (await _load(entry.id)).modifiedAt != entry.modifiedAt;

  Future<InkFile> _load(String id) async {
    if (_files[id] case final known?) return known;
    InkFile? kept;
    try {
      final bytes = await library.fs.read(library.inkPath(id));
      kept = bytes == null ? null : InkFile.decode(bytes);
    } on Object {
      kept = null;
    }
    if (kept?.language != _language) kept = null;
    return _files[id] ??= kept ?? const InkFile(pages: {});
  }

  void _poke([Duration after = _soon]) {
    if (!_started || _working) return;
    _next?.cancel();
    _next = _clock.schedule(_searches > 0 ? Duration.zero : after, () {
      _next = null;
      unawaited(_work());
    });
  }

  Future<void> _work() async {
    if (_working) return;
    _working = true;
    var unsettled = false;
    try {
      for (;;) {
        LibraryEntry? found;
        unsettled = false;
        for (final e in library.documents) {
          if (!await isWaiting(e)) continue;
          final age = _clock.now().difference(e.modifiedAt).abs();
          if (_searches == 0 && age < settled) {
            unsettled = true;
            continue;
          }
          found = e;
          break;
        }
        if (found == null || !_started || !_inFront) break;
        await _readDocument(found);
      }
    } finally {
      _working = false;
    }
    if (unsettled) _poke(settled);
  }

  Future<void> _readDocument(LibraryEntry entry) async {
    final id = entry.id;
    final bytes = await library.read(id);
    if (bytes == null) {
      _failed[id] = entry.modifiedAt;
      return;
    }
    final language = _language;
    final pages = {...(await _load(id)).pages};
    final done = <String>{};
    for (;;) {
      await reader.quiet(patient: _searches == 0);
      final InkTaken? taken;
      try {
        taken = await _take((
          bytes: bytes,
          known: {for (final e in pages.entries) e.key: e.value.key},
          done: done,
          limit: _batch,
        ));
      } on Object {
        _failed[id] = entry.modifiedAt;
        return;
      }
      if (taken == null) {
        _failed[id] = entry.modifiedAt;
        return;
      }
      done.addAll(taken.same);
      for (final sheet in taken.sheets) {
        final words = await reader.wordsOf(sheet, patient: _searches == 0);
        if (words == null) {
          _failed[id] = entry.modifiedAt;
          return;
        }
        if (!_started || !_inFront || !_isStill(entry)) {
          await _keep(id, InkFile(pages: pages, language: language));
          return;
        }
        pages[sheet.page.value] = (key: sheet.key, words: words);
        done.add(sheet.page.value);
      }
      pages.removeWhere((page, _) => !taken!.pages.contains(page));
      await _keep(
        id,
        InkFile(
          pages: {...pages},
          modifiedAt: taken.more ? null : entry.modifiedAt,
          language: language,
        ),
      );
      if (!taken.more) return;
    }
  }

  bool _isStill(LibraryEntry entry) =>
      library.entry(entry.id)?.modifiedAt == entry.modifiedAt;

  Future<void> _keep(String id, InkFile file) async {
    if (library.entry(id) == null) {
      _files.remove(id);
      return;
    }
    _files[id] = file;
    try {
      await library.fs.writeAtomic(library.inkPath(id), file.encode());
    } on Object {}
    notifyListeners();
  }
}
