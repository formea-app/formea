library;

import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:pdf/pdf.dart';

import '../svg/export_options.dart';
import 'hidden_text_font.dart';

final class PdfFontBook {
  PdfFontBook(this.document, List<ExportFont> fonts) : _fonts = fonts;

  final PdfDocument document;

  final List<ExportFont> _fonts;
  final Map<ExportFont, PdfFont?> _embedded = Map.identity();
  final Map<String, PdfFont> _standard = {};

  late final HiddenTextFont hidden = HiddenTextFont(document);

  PdfFont fontFor(TextStyleSpec style) {
    for (final family in [style.font, TextStyleSpec.defaultFont]) {
      final f = _pick(family, style.bold, style.italic);
      if (f != null) {
        final embedded = _embed(f);
        if (embedded != null) return embedded;
      }
    }
    for (final f in _fonts) {
      final embedded = _embed(f);
      if (embedded != null) return embedded;
    }
    return _standardFont(style);
  }

  ExportFont? _pick(String family, bool bold, bool italic) {
    final name = family.toLowerCase();
    final same = [
      for (final f in _fonts)
        if (f.family.toLowerCase() == name) f,
    ];
    for (final f in same) {
      if (f.bold == bold && f.italic == italic) return f;
    }
    for (final f in same) {
      if (f.bold == bold) return f;
    }
    return same.isEmpty ? null : same.first;
  }

  PdfFont? _embed(ExportFont f) => _embedded.putIfAbsent(f, () {
    try {
      return PdfTtfFont(document, ByteData.sublistView(f.bytes));
    } on Object {
      return null;
    }
  });

  PdfFont _standardFont(TextStyleSpec style) {
    final mono = style.font.toLowerCase() == 'jetbrains mono';
    final key =
        '${mono ? 'c' : 'h'}${style.bold ? 'b' : ''}${style.italic ? 'i' : ''}';
    return _standard.putIfAbsent(key, () {
      final d = document;
      return switch ((mono, style.bold, style.italic)) {
        (true, false, false) => PdfFont.courier(d),
        (true, true, false) => PdfFont.courierBold(d),
        (true, false, true) => PdfFont.courierOblique(d),
        (true, true, true) => PdfFont.courierBoldOblique(d),
        (false, false, false) => PdfFont.helvetica(d),
        (false, true, false) => PdfFont.helveticaBold(d),
        (false, false, true) => PdfFont.helveticaOblique(d),
        (false, true, true) => PdfFont.helveticaBoldOblique(d),
      };
    });
  }
}

String drawableText(PdfFont font, String text) {
  final out = StringBuffer();
  for (final r in text.runes) {
    out.writeCharCode(font.isRuneSupported(r) ? r : 0x3F);
  }
  return out.toString();
}
