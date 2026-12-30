library;

import 'dart:async';
import 'dart:collection';

import 'package:board_core/board_core.dart';
import 'package:flutter/foundation.dart';

import '../pdf/pdf_engine.dart';
import '../storage/library_store.dart';
import 'document_words.dart';
import 'excerpt.dart';
import 'handwriting_index.dart';
import 'ink_sheet.dart' show InkWords;

typedef WordsReader = Future<WordsReading?> Function(WordsRequest request);

Future<WordsReading?> readWordsOffThread(WordsRequest request) =>
    compute(readWords, request, debugLabel: 'words of a document');

final class PageMatch {
  const PageMatch({
    required this.page,
    required this.index,
    required this.isSheet,
    required this.excerpt,
    this.name,
    this.title,
  });

  final NodeId page;

  final int index;

  final String? name;

  final String? title;

  final bool isSheet;

  final Excerpt excerpt;
}

final class DocumentMatch {
  const DocumentMatch({
    required this.entry,
    required this.pages,
    required this.pageCount,
  });

  final LibraryEntry entry;

  final List<PageMatch> pages;

  final int pageCount;
}

final class LibrarySearch {
  LibrarySearch({
    required this.library,
    required this.engine,
    this.handwriting,
    WordsReader? read,
    this.maxCharacters = 8 << 20,
  }) : read = read ?? ((r) async => readWords(r));

  static const int pagesShown = 3;

  final LibraryStore library;

  final PdfEngine engine;

  final HandwritingIndex? handwriting;

  final WordsReader read;

  final int maxCharacters;

  final LinkedHashMap<String, _Loaded> _memory = LinkedHashMap();
  final Map<String, Future<_Loaded?>> _loading = {};
  int _characters = 0;

  Stream<DocumentMatch> find(
    String typed,
    Iterable<LibraryEntry> entries,
  ) async* {
    final query = searchQuery(typed);
    if (query.isEmpty) return;
    for (final entry in entries) {
      final loaded = await _wordsOf(entry);
      if (loaded == null) continue;
      final ink = loaded.words.handwriting ?? false
          ? await handwriting?.wordsOf(entry.id)
          : null;
      final match = _matchIn(entry, loaded, ink ?? const {}, query);
      if (match != null) yield match;
    }
  }

  Future<bool> handwritingIn(Iterable<LibraryEntry> entries) async {
    for (final entry in entries) {
      if ((await _wordsOf(entry))?.words.handwriting ?? false) return true;
    }
    return false;
  }

  Future<bool> handwritingWaitsIn(Iterable<LibraryEntry> entries) async {
    final index = handwriting;
    if (index == null) return false;
    for (final entry in entries) {
      if (((await _wordsOf(entry))?.words.handwriting ?? false) &&
          await index.isWaiting(entry)) {
        return true;
      }
    }
    return false;
  }

  DocumentMatch? _matchIn(
    LibraryEntry entry,
    _Loaded loaded,
    Map<String, InkWords> ink,
    String query,
  ) {
    final shown = <PageMatch>[];
    var count = 0;
    for (final (i, page) in loaded.words.pages.indexed) {
      final at = loaded.folded[i].indexWhere((t) => t.contains(query));
      final hand = at < 0 ? ink[page.page.value]?.text : null;
      final inHand = hand == null
          ? null
          : findInText(hand, query, limit: 1).firstOrNull;
      if (at < 0 && inHand == null) continue;
      count++;
      if (shown.length == pagesShown) continue;
      final text = hand ?? loaded.words.textsOf(page).elementAt(at);
      shown.add(
        PageMatch(
          page: page.page,
          index: i,
          isSheet: page.isSheet,
          name: page.name,
          title: page.title,
          excerpt: excerptOf(
            text,
            inHand ?? findInText(text, query, limit: 1).first,
          ),
        ),
      );
    }
    if (count == 0) return null;
    return DocumentMatch(entry: entry, pages: shown, pageCount: count);
  }

  Future<_Loaded?> _wordsOf(LibraryEntry entry) {
    final known = _memory.remove(entry.id);
    if (known != null) {
      if (known.words.modifiedAt == entry.modifiedAt) {
        _memory[entry.id] = known;
        return SynchronousFuture(known);
      }
      _characters -= known.characters;
    }
    return _loading[entry.id] ??= _load(entry).whenComplete(() {
      _loading.remove(entry.id);
    });
  }

  Future<_Loaded?> _load(LibraryEntry entry) async {
    try {
      final path = library.wordsPath(entry.id);
      final kept = await library.fs.read(path);
      final old = kept == null ? null : DocumentWords.decode(kept);
      if (old != null &&
          old.modifiedAt == entry.modifiedAt &&
          old.handwriting != null) {
        return _keep(entry.id, old);
      }
      final bytes = await library.read(entry.id);
      if (bytes == null) return null;
      final reading = await read((bytes: bytes, known: {...?old?.pdfs.keys}));
      if (reading == null) return null;
      final words = DocumentWords(
        modifiedAt: entry.modifiedAt,
        pages: reading.pages,
        pdfs: await _pdfWords(reading, old?.pdfs ?? const {}),
        handwriting: reading.handwriting,
      );
      if (library.entry(entry.id) == null) return null;
      await _write(path, words);
      return _keep(entry.id, words);
    } on Object {
      return null;
    }
  }

  Future<void> _write(String path, DocumentWords words) async {
    try {
      await library.fs.writeAtomic(path, words.encode());
    } on Object {
      return;
    }
  }

  Future<Map<String, List<String>>> _pdfWords(
    WordsReading reading,
    Map<String, List<String>> old,
  ) async {
    final out = <String, List<String>>{};
    for (final asset in {for (final p in reading.pages) ?p.pdf?.asset}) {
      if (old[asset] case final texts?) {
        out[asset] = texts;
        continue;
      }
      final bytes = reading.pdfs[asset];
      if (bytes == null) continue;
      try {
        final file = await engine.open(bytes);
        try {
          out[asset] = [
            for (var i = 0; i < file.pageCount; i++) (await file.text(i)).text,
          ];
        } finally {
          await file.close();
        }
      } on PdfOpenException {
        out[asset] = const [];
      }
    }
    return out;
  }

  _Loaded _keep(String id, DocumentWords words) {
    final loaded = _Loaded(words);
    _memory[id] = loaded;
    _characters += loaded.characters;
    while (_characters > maxCharacters && _memory.length > 1) {
      final first = _memory.keys.first;
      _characters -= _memory.remove(first)!.characters;
    }
    return loaded;
  }
}

final class _Loaded {
  _Loaded(this.words)
    : folded = [
        for (final p in words.pages)
          [for (final t in words.textsOf(p)) foldForSearch(t)],
      ] {
    characters = folded.fold(
      0,
      (n, page) => page.fold(n, (n, t) => n + t.length),
    );
  }

  final DocumentWords words;

  final List<List<String>> folded;

  late final int characters;
}
