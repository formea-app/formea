library;

import 'dart:convert';

import 'package:board_core/board_core.dart';
import 'package:xml/xml.dart' show XmlException;
import 'package:xml/xml_events.dart';

import '../container/deflate.dart';
import 'drawio_errors.dart';
import 'drawio_model.dart';
import 'drawio_xml.dart';
import 'entities.dart';
import 'import_warning.dart';

abstract final class DrawioLimits {
  static const int maxTextLength = 256 << 20;

  static const int maxPageBytes = 64 << 20;

  static const int maxPages = 1000;

  static const int maxCells = 500000;

  static const int maxPointsPerEdge = 10000;

  static const double maxCoordinate = 1e9;
}

List<RawPage> readDrawio(String xml, WarningSink warnings) {
  if (xml.length > DrawioLimits.maxTextLength) {
    throw DrawioImportException(
      DrawioImportError.tooLarge,
      'the file has ${xml.length} characters',
    );
  }
  final reader = _Reader(warnings);
  try {
    reader.readFile(xml);
  } on DrawioImportException {
    rethrow;
  } on XmlException catch (e) {
    throw DrawioImportException(
      reader.sawRoot
          ? DrawioImportError.malformed
          : DrawioImportError.notDrawio,
      e.toString(),
    );
  }
  return reader.pages;
}

String expandCompressedDrawio(String text) {
  final compact = text.replaceAll(RegExp(r'\s+'), '');
  final raw = inflateRaw(
    base64.decode(base64.normalize(compact)),
    maxOutput: DrawioLimits.maxPageBytes,
  );
  return raw.isNotEmpty && raw.first == 0x3C
      ? utf8.decode(raw, allowMalformed: true)
      : Uri.decodeComponent(latin1.decode(raw));
}

Iterator<XmlEvent> _events(String xml) => parseEvents(
  xml,
  entityMapping: const SafeXmlEntities(),
  validateNesting: true,
  validateDocument: true,
).iterator;

final class _Reader {
  _Reader(this.warnings);

  final WarningSink warnings;
  final List<RawPage> pages = [];
  int _cells = 0;

  Map<String, String> _file = const {}, _diagram = const {};

  RawPage _page([Map<String, String> model = const {}]) => RawPage(
    _diagram['name'],
    model,
    attributes: _diagram,
    fileAttributes: _file,
  );

  bool sawRoot = false;

  void readFile(String xml) {
    final it = _events(xml);
    final stack = <String>[];
    StringBuffer? diagramText;
    var diagramHasModel = false;
    while (it.moveNext()) {
      final e = it.current;
      if (e is XmlStartElementEvent) {
        if (stack.isEmpty) {
          if (e.name == 'mxGraphModel' && !sawRoot) {
            sawRoot = true;
            _addPage(_readModel(it, e));
            continue;
          }
          if (e.name != 'mxfile' || sawRoot) {
            throw const DrawioImportException(
              DrawioImportError.notDrawio,
              'the root element is not mxfile or mxGraphModel',
            );
          }
          sawRoot = true;
          _file = _attrs(e);
        } else if (e.name == 'diagram' &&
            stack.length == 1 &&
            diagramText == null) {
          _diagram = _attrs(e);
          if (e.isSelfClosing) {
            _addPage(_page());
            continue;
          }
          diagramText = StringBuffer();
          diagramHasModel = false;
        } else if (e.name == 'mxGraphModel' &&
            diagramText != null &&
            !diagramHasModel) {
          diagramHasModel = true;
          _addPage(_readModel(it, e));
          continue;
        }
        if (!e.isSelfClosing) stack.add(e.name);
      } else if (e is XmlEndElementEvent) {
        if (stack.isNotEmpty) stack.removeLast();
        if (e.name == 'diagram' && stack.length == 1 && diagramText != null) {
          if (!diagramHasModel) {
            _addPage(_compressedPage(diagramText.toString()));
          }
          diagramText = null;
        }
      } else if (e is XmlTextEvent || e is XmlCDATAEvent) {
        if (diagramText != null && !diagramHasModel && stack.length == 2) {
          diagramText.write(
            e is XmlTextEvent ? e.value : (e as XmlCDATAEvent).value,
          );
        }
      }
    }
    if (!sawRoot) {
      throw const DrawioImportException(
        DrawioImportError.notDrawio,
        'no mxfile or mxGraphModel element',
      );
    }
  }

  void _addPage(RawPage page) {
    if (pages.length >= DrawioLimits.maxPages) {
      throw const DrawioImportException(
        DrawioImportError.tooLarge,
        'more than ${DrawioLimits.maxPages} pages',
      );
    }
    pages.add(page);
  }

  RawPage _compressedPage(String text) {
    if (text.trim().isEmpty) return _page();
    String xml;
    try {
      xml = expandCompressedDrawio(text);
    } catch (e) {
      return _unreadable();
    }
    try {
      final it = _events(xml);
      while (it.moveNext()) {
        final e = it.current;
        if (e is XmlStartElementEvent && e.name == 'mxGraphModel') {
          return _readModel(it, e);
        }
      }
    } on XmlException {}
    return _unreadable();
  }

  RawPage _unreadable() {
    warnings.add(ImportWarningKind.unreadablePage, page: _diagram['name']);
    return _page();
  }

  RawPage _readModel(Iterator<XmlEvent> it, XmlStartElementEvent start) {
    final page = _page(Map.unmodifiable(_attrs(start)));
    if (start.isSelfClosing) return page;
    final stack = <String>['mxGraphModel'];
    RawCell? cell;
    var cellAt = -1;
    Map<String, String>? wrapper;
    var wrapperAt = -1;
    RawGeometry? geo;
    var geoAt = -1;
    var pointsAt = -1;
    PieceReader? whole;
    var before = 0;
    while (it.moveNext()) {
      final e = it.current;
      if (e is XmlStartElementEvent && stack.last == 'root' && whole == null) {
        whole = PieceReader();
        before = page.cells.length;
      }
      final piece = whole?.add(e);
      if (e is XmlStartElementEvent) {
        final at = stack.length;
        final closed = e.isSelfClosing;
        if (e.name == 'mxCell' && cell == null) {
          cell = _cell(page, _attrs(e), wrapperAt == at - 1 ? wrapper : null);
          if (closed) {
            _finish(page, cell);
            cell = null;
          } else {
            cellAt = at;
          }
        } else if (e.name == 'mxGeometry' &&
            cell != null &&
            geo == null &&
            (_attr(e, 'as') ?? 'geometry') == 'geometry') {
          final g = cell.geometry = _geometry(e);
          if (!closed) {
            geo = g;
            geoAt = at;
          }
        } else if (e.name == 'Array' &&
            geo != null &&
            _attr(e, 'as') == 'points') {
          if (!closed) pointsAt = at;
        } else if (e.name == 'mxPoint' && geo != null) {
          final p = Vec2(_num(_attr(e, 'x')), _num(_attr(e, 'y')));
          if (pointsAt >= 0) {
            if (geo.points.length < DrawioLimits.maxPointsPerEdge) {
              geo.points.add(p);
            }
          } else {
            switch (_attr(e, 'as')) {
              case 'sourcePoint':
                geo.sourcePoint = p;
              case 'targetPoint':
                geo.targetPoint = p;
              case 'offset':
                geo.offset = p;
            }
          }
        } else if (cell == null && wrapper == null && stack.last == 'root') {
          if (!closed) {
            wrapper = _attrs(e);
            wrapperAt = at;
          }
        }
        if (!closed) stack.add(e.name);
      } else if (e is XmlEndElementEvent) {
        stack.removeLast();
        final at = stack.length;
        if (at == pointsAt) pointsAt = -1;
        if (at == geoAt) {
          geo = null;
          geoAt = -1;
        }
        if (at == cellAt && cell != null) {
          _finish(page, cell);
          cell = null;
          cellAt = -1;
        }
        if (at == wrapperAt) {
          wrapper = null;
          wrapperAt = -1;
        }
        if (stack.isEmpty) break;
      }
      if (piece != null) {
        if (page.cells.length > before) page.cells[before].piece = piece;
        whole = null;
      }
    }
    return page;
  }

  RawCell _cell(RawPage page, Map<String, String> a, Map<String, String>? w) {
    final id = w?['id'] ?? a['id'] ?? '';
    final cell = RawCell(id, page.cells.length)
      ..parent = a['parent']
      ..value = w != null ? (w['label'] ?? '') : (a['value'] ?? '')
      ..style = a['style'] ?? ''
      ..vertex = a['vertex'] == '1'
      ..edge = a['edge'] == '1'
      ..source = a['source']
      ..target = a['target']
      ..visible = a['visible'] != '0'
      ..collapsed = a['collapsed'] == '1';
    if (w != null) {
      cell.placeholders = w['placeholders'] == '1';
      for (final MapEntry(:key, :value) in w.entries) {
        if (key != 'id' && key != 'label' && key != 'placeholders') {
          cell.attributes[key] = value;
        }
      }
    }
    return cell;
  }

  void _finish(RawPage page, RawCell cell) {
    if (++_cells > DrawioLimits.maxCells) {
      throw const DrawioImportException(
        DrawioImportError.tooLarge,
        'more than ${DrawioLimits.maxCells} cells',
      );
    }
    page.cells.add(cell);
  }

  RawGeometry _geometry(XmlStartElementEvent e) => RawGeometry()
    ..x = _num(_attr(e, 'x'))
    ..y = _num(_attr(e, 'y'))
    ..width = _num(_attr(e, 'width')).abs()
    ..height = _num(_attr(e, 'height')).abs()
    ..relative = _attr(e, 'relative') == '1';
}

String? _attr(XmlStartElementEvent e, String name) {
  for (final a in e.attributes) {
    if (a.name == name) return a.value;
  }
  return null;
}

Map<String, String> _attrs(XmlStartElementEvent e) => {
  for (final a in e.attributes) a.name: a.value,
};

double _num(String? s) {
  final v = s == null ? null : double.tryParse(s.trim());
  if (v == null || !v.isFinite) return 0;
  return v.clamp(-DrawioLimits.maxCoordinate, DrawioLimits.maxCoordinate);
}
