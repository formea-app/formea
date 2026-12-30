library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:xml/xml.dart' show XmlException;
import 'package:xml/xml_events.dart';

import '../container/deflate.dart';
import '../png_chunks.dart';
import 'drawio_reader.dart';
import 'entities.dart';

String? diagramInSvg(String text) {
  try {
    final events = parseEvents(text, entityMapping: const SafeXmlEntities());
    for (final e in events) {
      if (e is! XmlStartElementEvent) continue;
      if (e.localName != 'svg') return null;
      for (final a in e.attributes) {
        if (a.name == 'content' && a.value.isNotEmpty) return a.value;
      }
      return null;
    }
  } on XmlException {}
  return null;
}

const Set<String> _keywords = {'mxfile', 'mxGraphModel'};

String? diagramInPng(Uint8List bytes) {
  for (final (:type, :data, offset: _) in pngChunks(bytes)) {
    if (type != 'tEXt' && type != 'zTXt' && type != 'iTXt') continue;
    final found = _textOf(type, data);
    if (found != null) return found;
  }
  return null;
}

String? _textOf(String type, Uint8List chunk) {
  final nul = chunk.indexOf(0);
  if (nul <= 0 || !_keywords.contains(latin1.decode(chunk.sublist(0, nul)))) {
    return null;
  }
  try {
    final body = Uint8List.sublistView(chunk, nul + 1);
    final text = switch (type) {
      'tEXt' => latin1.decode(body),
      'zTXt' => utf8.decode(
        _inflate(Uint8List.sublistView(body, 1)),
        allowMalformed: true,
      ),
      _ => _international(body),
    };
    return _unescaped(text);
  } on Object {
    return null;
  }
}

String _international(Uint8List body) {
  final language = body.indexOf(0, 2);
  final translated = body.indexOf(0, language + 1);
  final text = Uint8List.sublistView(body, translated + 1);
  return utf8.decode(
    body[0] == 0 ? text : _inflate(text),
    allowMalformed: true,
  );
}

Uint8List _inflate(Uint8List data) {
  final wrapped =
      data.length > 2 &&
      data[0] & 0x0F == 8 &&
      (data[0] << 8 | data[1]) % 31 == 0;
  return inflateRaw(
    wrapped ? Uint8List.sublistView(data, 2) : data,
    maxOutput: DrawioLimits.maxPageBytes,
  );
}

String _unescaped(String text) => text.startsWith('%')
    ? Uri.decodeComponent(text.replaceAll('+', '%20'))
    : text;
