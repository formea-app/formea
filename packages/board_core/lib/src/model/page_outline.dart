library;

import 'dart:convert';

import '../document/document.dart';
import '../util/ids.dart';
import 'node.dart';

const String pageOutlineKey = 'pdf.outline';

const int outlineTitleLength = 200;

const int outlineMaxDepth = 7;

const int outlineEntriesPerPage = 100;

typedef OutlineEntry = ({String title, int depth});

typedef OutlineLine = ({String title, int depth, NodeId page});

String? encodePageOutline(Iterable<OutlineEntry> entries) {
  final out = <Object>[];
  for (final e in entries) {
    final title = _oneLine(e.title);
    if (title.isEmpty) continue;
    out.add([e.depth.clamp(0, outlineMaxDepth), title]);
    if (out.length == outlineEntriesPerPage) break;
  }
  return out.isEmpty ? null : jsonEncode(out);
}

List<OutlineEntry> pageOutlineOf(PageNode page) {
  final raw = page.data[pageOutlineKey];
  if (raw == null) return const [];
  final Object? list;
  try {
    list = jsonDecode(raw);
  } on FormatException {
    return const [];
  }
  if (list is! List) return const [];
  return [
    for (final e in list.take(outlineEntriesPerPage))
      if (e case [final num depth, final String text])
        if (_oneLine(text) case final title when title.isNotEmpty)
          (
            title: title,
            depth: depth.isFinite ? depth.clamp(0, outlineMaxDepth).toInt() : 0,
          ),
  ];
}

List<OutlineLine> documentOutline(Document doc, {bool names = false}) {
  final out = <OutlineLine>[];
  final pages = doc.pages;
  var last = -1;
  void add(String title, int depth, NodeId page) {
    last = depth > last + 1 ? last + 1 : depth;
    out.add((title: title, depth: last, page: page));
  }

  for (final p in pages) {
    final entries = pageOutlineOf(p);
    final name = names && p.paperSize == null && pages.length > 1
        ? _oneLine(p.name ?? '')
        : '';
    final title = p.title ?? (name.isEmpty ? null : name);
    if (title != null && !entries.any((e) => e.title == title)) {
      add(title, 0, p.id);
    }
    for (final e in entries) {
      add(e.title, e.depth, p.id);
    }
  }
  return out;
}

String _oneLine(String text) {
  final line = text.replaceAll(RegExp(r'[\s\x00-\x1f]+'), ' ').trim();
  return line.length <= outlineTitleLength
      ? line
      : String.fromCharCodes(line.runes.take(outlineTitleLength)).trimRight();
}
