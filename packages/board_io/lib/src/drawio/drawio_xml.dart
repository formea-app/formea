library;

import 'package:xml/xml.dart' show XmlException;
import 'package:xml/xml_events.dart';

import '../svg/svg_markup.dart';
import 'entities.dart';

final class XmlPiece {
  XmlPiece(this.name, [Map<String, String>? attributes])
    : attributes = attributes ?? {};

  String name;

  final Map<String, String> attributes;

  final List<Object> content = [];

  Iterable<XmlPiece> get elements => content.whereType<XmlPiece>();

  XmlPiece? child(String name) {
    for (final e in elements) {
      if (e.name == name) return e;
    }
    return null;
  }

  void write(StringSink out) {
    final open = <(XmlPiece, Iterator<Object>)>[];
    void start(XmlPiece p) {
      out.write('<${p.name}');
      p.attributes.forEach((k, v) => out.write(' $k="${xmlAttr(v)}"'));
      if (p.content.isEmpty) {
        out.write('/>');
      } else {
        out.write('>');
        open.add((p, p.content.iterator));
      }
    }

    start(this);
    while (open.isNotEmpty) {
      final (piece, rest) = open.last;
      if (!rest.moveNext()) {
        out.write('</${piece.name}>');
        open.removeLast();
        continue;
      }
      switch (rest.current) {
        case final XmlPiece inside:
          start(inside);
        case final Object text:
          out.write(xmlText('$text'));
      }
    }
  }

  @override
  String toString() {
    final out = StringBuffer();
    write(out);
    return '$out';
  }

  static XmlPiece? parse(String text) {
    final open = PieceReader();
    try {
      for (final e in parseEvents(
        text,
        entityMapping: const SafeXmlEntities(),
        validateNesting: true,
      )) {
        final done = open.add(e);
        if (done != null) return done;
      }
    } on XmlException {
      return null;
    }
    return null;
  }
}

final class PieceReader {
  final List<XmlPiece> _open = [];

  XmlPiece? add(XmlEvent e) {
    switch (e) {
      case XmlStartElementEvent():
        final piece = XmlPiece(e.name, {
          for (final a in e.attributes) a.name: a.value,
        });
        if (_open.isNotEmpty) _open.last.content.add(piece);
        if (e.isSelfClosing) return _open.isEmpty ? piece : null;
        _open.add(piece);
      case XmlEndElementEvent():
        if (_open.isEmpty) return null;
        final piece = _open.removeLast();
        return _open.isEmpty ? piece : null;
      case XmlTextEvent(:final value) || XmlCDATAEvent(:final value):
        if (_open.isNotEmpty && value.trim().isNotEmpty) {
          _open.last.content.add(value);
        }
      default:
        break;
    }
    return null;
  }
}

XmlPiece? cellIn(XmlPiece piece) =>
    piece.name == 'mxCell' ? piece : piece.child('mxCell');

String? idOfPiece(XmlPiece piece) =>
    piece.attributes['id'] ?? cellIn(piece)?.attributes['id'];
