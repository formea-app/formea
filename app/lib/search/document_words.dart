library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';

import '../pdf/backdrop_sources.dart' show pdfMimeType;
import 'ink_sheet.dart' show isHandwriting;

bool holdsHandwriting(Document document) =>
    document.allNodes.any(isHandwriting);

String? sheetTitleOf(PageNode page) =>
    page.paperSize == null ? null : page.title;

typedef PdfSheet = ({String asset, int page});

final class PageWords {
  const PageWords({
    required this.page,
    required this.texts,
    this.name,
    this.title,
    this.isSheet = false,
    this.pdf,
  });

  static PageWords? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'], texts = json['texts'], asset = json['pdf'];
    if (id is! String || texts is! List<Object?>) return null;
    final name = json['name'], title = json['title'], at = json['at'];
    return PageWords(
      page: NodeId(id),
      name: name is String ? name : null,
      title: title is String ? title : null,
      isSheet: json['sheet'] == true,
      texts: [...texts.whereType<String>()],
      pdf: asset is String ? (asset: asset, page: at is int ? at : 0) : null,
    );
  }

  final NodeId page;

  final String? name;

  final String? title;

  final bool isSheet;

  final List<String> texts;

  final PdfSheet? pdf;

  Map<String, Object?> toJson() => {
    'id': page.value,
    'name': ?name,
    'title': ?title,
    if (isSheet) 'sheet': true,
    'texts': texts,
    if (pdf case final p?) ...{'pdf': p.asset, 'at': p.page},
  };
}

List<PageWords> wordsOf(
  Document document, {
  required bool Function(String asset) isPdf,
}) => [
  for (final p in document.pages)
    PageWords(
      page: p.id,
      name: p.name,
      title: sheetTitleOf(p),
      isSheet: p.paperSize != null,
      texts: [for (final t in textsOnPage(document, p.id)) t.text],
      pdf: switch (p.paperAsset) {
        final String a when isPdf(a) => (asset: a, page: p.paperAssetPage),
        _ => null,
      },
    ),
];

typedef WordsReading = ({
  List<PageWords> pages,
  Map<String, Uint8List> pdfs,
  bool handwriting,
});

typedef WordsRequest = ({Uint8List bytes, Set<String> known});

WordsReading? readWords(WordsRequest request) {
  final BoardFile file;
  try {
    file = BoardCodec.decode(request.bytes);
  } on BoardFormatException {
    return null;
  }
  final pages = wordsOf(
    file.document,
    isPdf: (a) => file.assets[a]?.mime == pdfMimeType,
  );
  return (
    pages: pages,
    handwriting: holdsHandwriting(file.document),
    pdfs: {
      for (final p in pages)
        if (p.pdf case final sheet? when !request.known.contains(sheet.asset))
          sheet.asset: file.assets[sheet.asset]!.bytes,
    },
  );
}

final class DocumentWords {
  const DocumentWords({
    required this.modifiedAt,
    required this.pages,
    this.pdfs = const {},
    this.handwriting = false,
  });

  static DocumentWords? decode(Uint8List bytes) {
    try {
      final json = jsonDecode(utf8.decode(bytes));
      if (json is! Map<String, Object?> || json['version'] != _version) {
        return null;
      }
      final at = DateTime.tryParse('${json['modifiedAt']}');
      final pages = json['pages'], pdfs = json['pdfs'];
      if (at == null || pages is! List<Object?>) return null;
      return DocumentWords(
        modifiedAt: at,
        pages: [for (final p in pages) ?PageWords.fromJson(p)],
        handwriting: switch (json['handwriting']) {
          final bool known => known,
          _ => null,
        },
        pdfs: {
          if (pdfs is Map<String, Object?>)
            for (final e in pdfs.entries)
              if (e.value case final List<Object?> texts)
                e.key: [for (final t in texts) t is String ? t : ''],
        },
      );
    } on FormatException {
      return null;
    }
  }

  static const int _version = 1;

  final DateTime modifiedAt;

  final List<PageWords> pages;

  final Map<String, List<String>> pdfs;

  final bool? handwriting;

  Iterable<String> textsOf(PageWords page) sync* {
    if (page.title case final title?) yield title;
    if (page.pdf case final p?) {
      final texts = pdfs[p.asset];
      if (texts != null && p.page >= 0 && p.page < texts.length) {
        if (texts[p.page].isNotEmpty) yield texts[p.page];
      }
    }
    yield* page.texts;
  }

  Uint8List encode() => Uint8List.fromList(
    utf8.encode(
      jsonEncode({
        'version': _version,
        'modifiedAt': modifiedAt.toIso8601String(),
        'pages': [for (final p in pages) p.toJson()],
        'handwriting': ?handwriting,
        if (pdfs.isNotEmpty) 'pdfs': pdfs,
      }),
    ),
  );
}
