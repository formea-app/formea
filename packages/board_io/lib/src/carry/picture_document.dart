library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart' show getCrc32;
import 'package:xml/xml.dart' show XmlException;
import 'package:xml/xml_events.dart';

import '../container/asset_refs.dart';
import '../container/board_codec.dart';
import '../container/board_file.dart';
import '../container/errors.dart';
import '../drawio/entities.dart';
import '../png_chunks.dart';

const String documentChunk = 'foRM';

const String documentNamespace = 'urn:formea:document';

Uint8List pngWithDocument(Uint8List png, Uint8List document) {
  final end = pngChunks(png).where((c) => c.type == 'IEND').firstOrNull;
  if (end == null) throw ArgumentError.value(png.length, 'png', 'not a PNG');
  final head = ByteData(8)..setUint32(0, document.length);
  for (var i = 0; i < 4; i++) {
    head.setUint8(4 + i, documentChunk.codeUnitAt(i));
  }
  final crc = getCrc32(document, getCrc32(documentChunk.codeUnits));
  return (BytesBuilder(copy: false)
        ..add(Uint8List.sublistView(png, 0, end.offset))
        ..add(Uint8List.sublistView(head))
        ..add(document)
        ..add(Uint8List.sublistView(ByteData(4)..setUint32(0, crc)))
        ..add(Uint8List.sublistView(png, end.offset)))
      .takeBytes();
}

String svgDocument(Uint8List document) =>
    '<metadata><formea:document xmlns:formea="$documentNamespace">'
    '${base64.encode(document)}</formea:document></metadata>\n';

BoardFile? documentInPicture(Uint8List picture) {
  if (isPng(picture)) {
    for (final c in pngChunks(picture)) {
      if (c.type == documentChunk) return BoardCodec.decode(c.data);
    }
    return null;
  }
  if (!_couldBeSvg(picture)) return null;
  final text = utf8.decode(picture, allowMalformed: true);
  final Uint8List? carried = _inSvg(text);
  if (carried == null) return null;
  final file = BoardCodec.decode(carried);
  final missing = {
    for (final id in referencedAssetIds(file.document))
      if (!file.assets.containsKey(id)) id,
  };
  if (missing.isEmpty) return file;
  return BoardFile(
    document: file.document,
    manifest: file.manifest,
    assets: {...file.assets, ..._imagesOf(text, missing)},
    skippedNodes: file.skippedNodes,
  );
}

bool _couldBeSvg(Uint8List bytes) {
  final head = latin1.decode(
    Uint8List.sublistView(bytes, 0, bytes.length < 4096 ? bytes.length : 4096),
  );
  return head.contains('<svg') || head.contains(':svg');
}

const String _base64Zip = 'UEsDB';

Uint8List? _inSvg(String text) {
  try {
    var root = true, inside = false;
    final found = StringBuffer();
    for (final e in parseEvents(text, entityMapping: const SafeXmlEntities())) {
      switch (e) {
        case XmlStartElementEvent():
          if (root && e.localName != 'svg') return null;
          root = false;
          inside = e.localName == 'document' && !e.isSelfClosing;
          found.clear();
        case XmlTextEvent() when inside:
          found.write(e.value);
        case XmlEndElementEvent() when inside:
          inside = false;
          final data = found.toString().replaceAll(_space, '');
          if (data.startsWith(_base64Zip)) return base64.decode(data);
        default:
      }
    }
  } on XmlException {
  } on FormatException {
    throw const BoardFormatException(
      BoardFormatError.corrupt,
      'the document inside the SVG is not Base64',
    );
  }
  return null;
}

final RegExp _space = RegExp(r'\s+');

final RegExp _embedded = RegExp(
  'data:(image/[a-zA-Z0-9.+-]+);base64,([A-Za-z0-9+/=\\s]+)',
);

Map<String, AssetBlob> _imagesOf(String text, Set<String> wanted) {
  final out = <String, AssetBlob>{};
  for (final m in _embedded.allMatches(text)) {
    if (out.length == wanted.length) break;
    try {
      final bytes = base64.decode(m[2]!.replaceAll(_space, ''));
      final id = assetIdOf(bytes);
      if (wanted.contains(id)) {
        out[id] = AssetBlob(id: id, mime: m[1]!, bytes: bytes);
      }
    } on FormatException {}
  }
  return out;
}
