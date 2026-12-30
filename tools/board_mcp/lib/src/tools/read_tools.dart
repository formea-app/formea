library;

import 'package:board_ai/board_ai.dart';
import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_shapes/board_shapes.dart';

import '../args.dart';
import '../brand.dart';
import '../failure.dart';
import '../limits.dart';
import '../outline.dart';
import '../workspace.dart';
import 'tool.dart';

const Map<String, Object?> pathProperty = {
  'type': 'string',
  'maxLength': Limits.maxPathLength,
  'description':
      'Path of the document relative to the documents folder, with "/" '
      'between folders, as list_documents returns it. Example: '
      '"notes/plan.formea".',
};

const Map<String, Object?> pageProperty = {
  'type': 'integer',
  'minimum': 1,
  'description': 'Page number, from 1. Default: the first page.',
};

List<ToolSpec> readTools(ToolContext ctx) => [
  ToolSpec(
    name: 'list_documents',
    title: 'List documents',
    description:
        'Lists the ${McpBrand.product} documents (.formea files) in the documents '
        'folder: path, title, kind (board, diagram, notebook), page count, '
        'size and last change. Call it first to find the path the other '
        'tools need.',
    properties: const {},
    readOnly: true,
    run: (_) => _list(ctx),
  ),
  ToolSpec(
    name: 'read_document',
    title: 'Read a document',
    description:
        'Reads one page of a document as an outline: every shape, note, '
        'text and connector with its id, text and position (page units, x '
        'to the right, y down), plus the list of pages. Handwriting is '
        'listed as "ink" and pictures as "image", with their place but '
        'without their content: call view_page to see what they say. Long '
        'pages come in parts: '
        'pass the returned "nextCursor" to get the next part. Use the ids '
        'it returns with update_nodes, delete_nodes and add_connectors.',
    properties: {
      'path': pathProperty,
      'page': pageProperty,
      'cursor': const {
        'type': 'integer',
        'minimum': 0,
        'description': 'Where to continue, from a previous "nextCursor".',
      },
      'limit': const {
        'type': 'integer',
        'minimum': 1,
        'maximum': Limits.maxOutlineNodes,
        'description':
            'Most nodes to return. Default ${Limits.defaultOutlineNodes}.',
      },
    },
    required: const ['path'],
    readOnly: true,
    run: (a) => _read(ctx, a),
  ),
  ToolSpec(
    name: 'search_documents',
    title: 'Search text',
    description:
        'Finds text in the documents: titles, page names and the text of '
        'shapes, notes, text blocks and connector labels (not handwriting). '
        'Case-insensitive. Searches every document, or one when "path" is '
        'given. Returns up to ${Limits.maxSearchHits} hits with the page '
        'and node id of each.',
    properties: {
      'query': const {
        'type': 'string',
        'minLength': 2,
        'maxLength': Limits.maxQueryLength,
        'description': 'The text to look for.',
      },
      'path': {...pathProperty, 'description': 'Search only this document.'},
    },
    required: const ['query'],
    readOnly: true,
    run: (a) => _search(ctx, a),
  ),
  const ToolSpec(
    name: 'list_shapes',
    title: 'List shapes and papers',
    description:
        'Lists what can be drawn: the shape libraries, and the shapes of '
        'one library ("library") or those matching a word ("query"), each '
        'with the id add_shapes takes. Also lists the paper templates of '
        'notebook pages and the shape names add_diagram accepts.',
    properties: {
      'library': {
        'type': 'string',
        'maxLength': 40,
        'description': 'A library id, such as "flow" or "uml".',
      },
      'query': {
        'type': 'string',
        'maxLength': 60,
        'description': 'A word to match in shape names, such as "database".',
      },
    },
    readOnly: true,
    run: _shapes,
  ),
];

Map<String, Object?> _list(ToolContext ctx) {
  final listing = ctx.workspace.list();
  var budget = Limits.maxScanBytes;
  final documents = <Map<String, Object?>>[];
  for (final d in listing.documents) {
    final entry = <String, Object?>{
      'path': d.path,
      'bytes': d.bytes,
      'modified': d.modified.toIso8601String(),
    };
    if (d.bytes <= ctx.limits.maxFileBytes && d.bytes <= budget) {
      budget -= d.bytes;
      try {
        final m = BoardCodec.peekManifest(ctx.workspace.read(d.path));
        entry['title'] = clip(m.title ?? '', Limits.maxTitleLength).text;
        entry['kind'] = m.profile.id;
        entry['pages'] = m.pageCount;
      } on BoardFormatException {
        entry['unreadable'] = true;
      } on ToolFailure {
        entry['unreadable'] = true;
      }
    }
    documents.add(entry);
  }
  return {
    'notice': dataNotice,
    'documents': documents,
    if (listing.truncated) 'truncated': true,
  };
}

Map<String, Object?> _read(ToolContext ctx, Args a) {
  final path = a.requiredString('path', max: Limits.maxPathLength);
  final cursor = a.integer('cursor', min: 0, max: 1 << 30) ?? 0;
  final limit =
      a.integer('limit', min: 1, max: Limits.maxOutlineNodes) ??
      Limits.defaultOutlineNodes;
  final session = ctx.open(path);
  try {
    final page = session.usePage(a.page());
    final part = outlinePage(session, page, cursor: cursor, limit: limit);
    final root = session.document.root;
    return {
      'notice': dataNotice,
      'path': path,
      'title': clip(root.title ?? '', Limits.maxTitleLength).text,
      'kind': root.profile.id,
      'pages': pagesJson(session).take(Limits.maxOutlineNodes).toList(),
      'page': session.numberOf(page.id),
      'nodes': part.nodes,
      'totalNodes': part.total,
      if (part.next != null) 'nextCursor': part.next,
    };
  } finally {
    session.dispose();
  }
}

Map<String, Object?> _search(ToolContext ctx, Args a) {
  final query = a.requiredString('query', max: Limits.maxQueryLength);
  if (query.length < 2) {
    throw const ToolFailure('"query" needs at least two characters.');
  }
  final needle = query.toLowerCase();
  final only = a.string('path', max: Limits.maxPathLength);
  final List<String> paths;
  var truncated = false;
  if (only != null) {
    Workspace.segmentsOf(only);
    paths = [only];
  } else {
    final listing = ctx.workspace.list();
    paths = [for (final d in listing.documents) d.path];
    truncated = listing.truncated;
  }
  final hits = <Map<String, Object?>>[];
  var skipped = 0;
  var budget = Limits.maxScanBytes;
  void hit(String path, String where, String text, {int? page, NodeId? id}) {
    final at = text.toLowerCase().indexOf(needle);
    if (at < 0 || hits.length >= Limits.maxSearchHits) return;
    final from = at > 60 ? at - 60 : 0;
    final to = at + needle.length + 60;
    hits.add({
      'path': path,
      'in': where,
      'page': ?page,
      if (id != null) 'id': id.value,
      'snippet': text.substring(from, to > text.length ? text.length : to),
    });
  }

  for (final path in paths) {
    if (hits.length >= Limits.maxSearchHits) {
      truncated = true;
      break;
    }
    final Document doc;
    try {
      final bytes = ctx.workspace.read(path);
      if (bytes.length > budget) {
        skipped++;
        continue;
      }
      budget -= bytes.length;
      doc = BoardCodec.decode(bytes).document;
    } on ToolFailure {
      if (only != null) rethrow;
      skipped++;
      continue;
    } on BoardFormatException {
      if (only != null) {
        throw ToolFailure(
          '"$path" is not a readable ${McpBrand.product} document.',
        );
      }
      skipped++;
      continue;
    }
    hit(path, 'title', doc.root.title ?? '');
    for (final (i, page) in doc.pages.indexed) {
      hit(path, 'page name', page.name ?? '', page: i + 1);
      for (final n in doc.descendantsOf(page.id)) {
        final text = switch (n) {
          ShapeNode() => n.text.plainText,
          ConnectorNode() => n.text.plainText,
          ImageNode() => n.alt ?? '',
          _ => '',
        };
        if (text.isNotEmpty) hit(path, n.kind, text, page: i + 1, id: n.id);
      }
    }
  }
  return {
    'notice': dataNotice,
    'query': query,
    'hits': hits,
    if (truncated) 'truncated': true,
    if (skipped > 0) 'skippedDocuments': skipped,
  };
}

Map<String, Object?> _shapes(Args a) {
  final library = a.string('library', max: 40);
  final query = a.string('query', max: 60)?.toLowerCase();
  final libraries = StandardShapes.libraries;
  final out = <String, Object?>{
    'libraries': [
      for (final l in libraries)
        {'id': l.id, 'name': l.name, 'shapes': l.shapes.length},
    ],
    'common': const {
      'rectangle': 'basic.rect',
      'rounded rectangle': 'basic.roundRect',
      'ellipse': 'basic.ellipse',
      'diamond': 'basic.diamond',
      'cylinder': 'basic.cylinder',
      'cloud': 'basic.cloud',
      'sticky note': 'note.sticky',
      'text': 'basic.text',
    },
    'diagramShapes': [for (final s in AiShape.values) s.name],
    'papers': [for (final p in PaperTemplates.all) p.id],
  };
  if (library == null && (query == null || query.isEmpty)) return out;
  if (library != null && !libraries.any((l) => l.id == library)) {
    throw ToolFailure('There is no shape library "$library".');
  }
  final matches = <Map<String, Object?>>[];
  var more = false;
  for (final l in libraries) {
    if (library != null && l.id != library) continue;
    for (final s in l.shapes) {
      final hay = [s.id, s.name, ...s.keywords].join(' ').toLowerCase();
      if (query != null && query.isNotEmpty && !hay.contains(query)) continue;
      if (matches.length >= Limits.maxItemsPerCall) {
        more = true;
        break;
      }
      matches.add({
        'id': s.id,
        'name': s.name,
        'w': tidy(s.defaultWidth),
        'h': tidy(s.defaultHeight),
      });
    }
  }
  return {...out, 'shapes': matches, if (more) 'truncated': true};
}
