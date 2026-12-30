library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';

import '../args.dart';
import '../failure.dart';
import '../limits.dart';
import '../outline.dart';
import '../session.dart';
import '../workspace.dart';
import 'read_tools.dart';
import 'tool.dart';

List<ToolSpec> exportTools(ToolContext ctx) => [
  ToolSpec(
    name: 'export_document',
    title: 'Export to SVG or PDF',
    description:
        'Exports a document. "svg" draws one page and returns the SVG text '
        'itself, so you can check the drawing you made; with "output" it '
        'is also saved as a file. '
        '"pdf" saves the whole document (or one '
        'page) as a PDF file next to it and returns where. An existing '
        'file is only replaced when "overwrite" is true.',
    properties: {
      'path': pathProperty,
      'format': const {
        'type': 'string',
        'enum': ['svg', 'pdf'],
      },
      'page': {
        ...pageProperty,
        'description':
            'For "svg": the page to draw (default the first). For "pdf": '
            'export only this page (default all pages).',
      },
      'output': const {
        'type': 'string',
        'maxLength': Limits.maxPathLength,
        'description':
            'Relative path of the file to write, ending in ".svg" or '
            '".pdf". Default for PDF: the document\'s name with ".pdf".',
      },
      'editable': const {
        'type': 'boolean',
        'description':
            'For a saved SVG: also keep the document inside the file, so '
            'Formea can open it again and edit it. It then holds '
            'everything on the page, even what other shapes cover. '
            'Default false.',
      },
      'overwrite': const {'type': 'boolean', 'description': 'Default false.'},
    },
    required: const ['path', 'format'],
    run: (a) => _export(ctx, a),
  ),
];

Future<Map<String, Object?>> _export(ToolContext ctx, Args a) async {
  final path = a.requiredString('path', max: Limits.maxPathLength);
  final format = a.requiredString('format', max: 8);
  if (!Workspace.exports.contains(format)) {
    throw const ToolFailure('"format" must be "svg" or "pdf".');
  }
  var output = a.string('output', max: Limits.maxPathLength);
  final overwrite = a.flag('overwrite');
  final editable = a.flag('editable');
  if (output != null) {
    Workspace.segmentsOf(output, extensions: {format});
  } else if (format == 'pdf') {
    output = '${path.substring(0, path.lastIndexOf('.'))}.pdf';
  }
  final session = ctx.open(path);
  try {
    final selector = a.page();
    final assets = usedAssetBlobs(session.document, session.file.assets);
    final Uint8List bytes;
    final answer = <String, Object?>{'format': format};
    if (format == 'svg') {
      final page = session.usePage(selector);
      final svg = SvgExporter.export(session.scene, page.id, assets: assets);
      final drawn = utf8.encode(svg);
      bytes = output == null || !editable
          ? drawn
          : utf8.encode(
              SvgExporter.export(
                session.scene,
                page.id,
                assets: assets,
                carry: true,
              ),
            );
      answer['page'] = session.numberOf(page.id);
      if (drawn.length <= Limits.maxInlineSvgBytes) {
        answer['notice'] = dataNotice;
        answer['svg'] = svg;
      } else {
        answer['svgTooLargeToReturn'] = true;
        if (output == null) {
          throw const ToolFailure(
            'The SVG is too large to return. Give an "output" path to save '
            'it, or read the page with read_document instead.',
          );
        }
      }
    } else {
      final pages = selector == null
          ? session.document.pages
          : [session.usePage(selector)];
      bytes = await PdfExporter.export(
        session.scene,
        regions: [for (final p in pages) ExportRegion(p.id)],
        assets: assets,
      );
      answer['pages'] = pages.length;
      if (_beyondLatin1(session, pages)) {
        answer['warning'] =
            'Some text uses characters outside Latin-1, which this PDF may '
            'not show. Export from the app for full fonts.';
      }
    }
    if (output != null) {
      final file = ctx.workspace.target(output, extensions: {format});
      if (Workspace.taken(file) && !overwrite) {
        throw ToolFailure(
          'There is already a file at "$output". Pass "overwrite": true to '
          'replace it, or choose another "output".',
        );
      }
      ctx.workspace.writeAtomic(file, bytes);
      answer['saved'] = output;
    }
    answer['bytes'] = bytes.length;
    return answer;
  } finally {
    session.dispose();
  }
}

bool _beyondLatin1(DocSession session, List<PageNode> pages) {
  for (final page in pages) {
    for (final n in session.document.descendantsOf(page.id)) {
      final text = switch (n) {
        ShapeNode() => n.text.plainText,
        ConnectorNode() => n.text.plainText,
        _ => '',
      };
      if (text.runes.any((r) => r > 0xFF)) return true;
    }
  }
  return false;
}
