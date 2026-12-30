library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';

import '../container/board_file.dart';
import '../container/deflate.dart';
import '../png_chunks.dart';
import 'drawio_context.dart';
import 'drawio_errors.dart';
import 'drawio_model.dart';
import 'drawio_page.dart';
import 'drawio_reader.dart';
import 'drawio_wrapped.dart';
import 'import_warning.dart';

final class ImportResult {
  const ImportResult({
    required this.document,
    required this.warnings,
    this.assets = const {},
  });

  final Document document;

  final List<ImportWarning> warnings;

  final Map<String, AssetBlob> assets;
}

abstract final class DrawioImporter {
  static const int _sniffLength = 4096;

  static ImportResult import(
    String xml, {
    required ShapeRegistry shapes,
    IdGenerator? ids,
    Iterable<String> iconIds = const [],
  }) {
    final generator = ids ?? RandomIdGenerator();
    final state = ImportState(shapes: shapes, ids: generator, iconIds: iconIds);
    final List<Node> nodes;
    try {
      nodes = _convert(xml, state);
    } on DrawioImportException {
      rethrow;
    } on Object catch (e) {
      throw DrawioImportException(DrawioImportError.malformed, '$e');
    }
    final keys = state.assets.keys.toList()..sort();
    return ImportResult(
      document: Document.fromNodes(nodes, ids: generator),
      warnings: state.warnings.toList(),
      assets: {for (final k in keys) k: state.assets[k]!},
    );
  }

  static String? textIn(Uint8List bytes) {
    if (isPng(bytes)) {
      final text = diagramInPng(bytes);
      return text != null && looksLikeDrawio(text) ? text : null;
    }
    final text = utf8.decode(bytes, allowMalformed: true);
    return looksLikeDrawio(text) ? text : null;
  }

  static bool looksLikeDrawio(String text) {
    final head = _head(text, _sniffLength);
    if (_hasRoot(head)) return true;
    if (_couldBeSvg(head)) {
      final inside = diagramInSvg(text);
      return inside != null && !_couldBeSvg(inside) && looksLikeDrawio(inside);
    }
    final start = head.trimLeft();
    if (_isUrlEncodedRoot(start)) return true;
    if (!_couldBeCompressed(start)) return false;
    final b64 = start.replaceAll(RegExp(r'\s+'), '');
    final take = b64.length < 1024 ? b64.length : 1024;
    final Uint8List bytes;
    try {
      bytes = base64.decode(base64.normalize(b64.substring(0, take & ~3)));
    } on FormatException {
      return false;
    }
    final prefix = inflateRawPrefix(bytes, 256);
    if (prefix == null) return false;
    final inflated = latin1.decode(prefix).trimLeft();
    return _hasRoot(inflated) || _isUrlEncodedRoot(inflated);
  }

  static String _head(String text, int n) =>
      text.length > n ? text.substring(0, n) : text;

  static bool _hasRoot(String head) =>
      head.contains('<mxfile') || head.contains('<mxGraphModel');

  static bool _couldBeSvg(String head) => head.contains('<svg');

  static bool _isUrlEncodedRoot(String start) {
    final s = _head(start, 16).toLowerCase();
    return s.startsWith('%3cmxfile') || s.startsWith('%3cmxgraphmodel');
  }

  static bool _couldBeCompressed(String start) =>
      start.length >= 16 && RegExp(r'^[A-Za-z0-9+/=\s]+$').hasMatch(start);

  static String _unwrap(String text) {
    final start = text.trimLeft();
    if (start.startsWith('<')) {
      final head = _head(start, _sniffLength);
      if (_hasRoot(head) || !_couldBeSvg(head)) return text;
      final inside = diagramInSvg(text);
      return inside == null || _couldBeSvg(_head(inside, _sniffLength))
          ? text
          : _unwrap(inside);
    }
    if (_isUrlEncodedRoot(start)) {
      try {
        return Uri.decodeComponent(start.trimRight());
      } on ArgumentError catch (e) {
        throw DrawioImportException(DrawioImportError.malformed, '$e');
      } on FormatException catch (e) {
        throw DrawioImportException(DrawioImportError.malformed, '$e');
      }
    }
    if (!_couldBeCompressed(start)) return text;
    final String xml;
    try {
      xml = expandCompressedDrawio(start);
    } on InflateException catch (e) {
      if (e.overLimit) {
        throw DrawioImportException(DrawioImportError.tooLarge, e.message);
      }
      return text;
    } on Object {
      return text;
    }
    final inner = xml.trimLeft();
    if (_isUrlEncodedRoot(inner)) {
      try {
        return Uri.decodeComponent(inner.trimRight());
      } on Object catch (e) {
        throw DrawioImportException(DrawioImportError.malformed, '$e');
      }
    }
    return xml;
  }

  static List<Node> _convert(String xml, ImportState state) {
    if (xml.length > DrawioLimits.maxTextLength) {
      throw DrawioImportException(
        DrawioImportError.tooLarge,
        'the text has ${xml.length} characters',
      );
    }
    final pages = readDrawio(_unwrap(xml), state.warnings);
    if (pages.isEmpty) pages.add(RawPage(null, const {}));
    final nodes = <Node>[
      Node.decode(
        NodeId.root,
        NodeKind.doc,
        Props(DocNode.createProps(profile: BoardProfile.diagram)),
      ),
    ];
    final orders = FractionalIndex.nBetween(null, null, pages.length);
    final ids = [for (final _ in pages) state.ids.next()];
    for (final (i, page) in pages.indexed) {
      if (page.attributes['id'] case final id?) {
        state.pages.putIfAbsent(id, () => ids[i]);
      }
    }
    for (var i = 0; i < pages.length; i++) {
      final page = pages[i];
      final pageId = ids[i];
      final content = <Node>[];
      final look = buildPage(page, pageId, state, content);
      final name = page.name;
      nodes
        ..add(
          Node.decode(
            pageId,
            NodeKind.page,
            Props({
              ...PageNode.createProps(
                order: orders[i],
                name: name == null || name.isEmpty ? null : name,
              ),
              ...look,
            }),
          ),
        )
        ..addAll(content);
    }
    return nodes;
  }
}
