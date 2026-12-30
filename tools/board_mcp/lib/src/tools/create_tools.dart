library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';

import '../args.dart';
import '../brand.dart';
import '../failure.dart';
import '../limits.dart';
import '../outline.dart';
import '../session.dart';
import '../workspace.dart';
import 'read_tools.dart';
import 'tool.dart';

const Map<String, Object?> _paperProperty = {
  'type': 'string',
  'maxLength': 40,
  'description':
      'Paper template of the page: "blank", "dots", "grid.small", '
      '"grid.large", "ruled.narrow", "ruled.wide", "cornell", "todo", '
      '"day", "week", "month" and others; list_shapes returns all of them.',
};

List<ToolSpec> createTools(ToolContext ctx) => [
  ToolSpec(
    name: 'create_document',
    title: 'Create a document',
    description:
        'Creates a new, empty ${McpBrand.product} document and returns its '
        'path. Kinds: "board" (an endless canvas for notes and ideas), '
        '"diagram" (an endless canvas styled for diagrams) and "notebook" '
        '(A4 pages with a paper template, for typed notes). It never '
        'replaces an existing file.',
    properties: {
      'title': const {
        'type': 'string',
        'minLength': 1,
        'maxLength': Limits.maxTitleLength,
        'description': 'The title people see.',
      },
      'kind': const {
        'type': 'string',
        'enum': ['board', 'diagram', 'notebook'],
        'description': 'Default "board".',
      },
      'paper': _paperProperty,
      'path': {
        ...pathProperty,
        'description':
            'Where to save it, ending in ".formea". Default: a name made '
            'from the title, in the documents folder.',
      },
    },
    required: const ['title'],
    run: (a) => _create(ctx, a),
  ),
  ToolSpec(
    name: 'add_page',
    title: 'Add a page',
    description:
        'Adds a page to a document and returns its number: at the end, or '
        'right after page "after" (the pages behind it move one down), '
        'which is how a typed summary goes next to the handwritten page it '
        'is about. In a notebook the new page takes the paper of the page '
        'before it unless "paper" names another template.',
    properties: {
      'path': pathProperty,
      'paper': _paperProperty,
      'after': const {
        'type': 'integer',
        'minimum': 1,
        'description':
            'Number of the page the new one goes after. Default: the last.',
      },
    },
    required: const ['path'],
    run: (a) => _addPage(ctx, a),
  ),
];

String _paper(Args a) {
  final paper = a.string('paper', max: 40) ?? '';
  if (paper.isNotEmpty && PaperTemplates.resolve(paper) == null) {
    throw ToolFailure(
      'There is no paper "$paper". Papers: '
      '${PaperTemplates.all.map((p) => p.id).join(', ')}.',
    );
  }
  return paper;
}

String fileNameFor(String title) {
  final kept = title
      .replaceAll(RegExp(r'[^\p{L}\p{N} _-]', unicode: true), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  final name = kept.length > 60 ? kept.substring(0, 60).trim() : kept;
  return name.isEmpty ? 'Untitled' : name;
}

Map<String, Object?> _create(ToolContext ctx, Args a) {
  final title = a.requiredString('title', max: Limits.maxTitleLength);
  final kind = switch (a.string('kind', max: 20) ?? 'board') {
    'board' => BoardProfile.board,
    'diagram' => BoardProfile.diagram,
    'notebook' => BoardProfile.notebook,
    final other => throw ToolFailure(
      'There is no kind "$other". Use "board", "diagram" or "notebook".',
    ),
  };
  final paper = _paper(a);
  if (paper.isNotEmpty && kind != BoardProfile.notebook) {
    throw const ToolFailure('Only a notebook has paper.');
  }
  final given = a.string('path', max: Limits.maxPathLength);
  return ctx.workspace.locked(() {
    final String path;
    if (given != null) {
      path = given;
      if (Workspace.taken(ctx.workspace.target(path))) {
        throw ToolFailure(
          'There is already a file at "$path". Choose another path.',
        );
      }
    } else {
      final base = fileNameFor(title);
      path = Iterable<int>.generate(200, (i) => i + 1)
          .map((i) => i == 1 ? '$base.formea' : '$base $i.formea')
          .firstWhere(
            (p) => !Workspace.taken(ctx.workspace.target(p)),
            orElse: () => throw const ToolFailure(
              'Too many documents share this title. Give a "path".',
            ),
          );
    }
    final Document document;
    if (kind == BoardProfile.notebook) {
      document = notebookDocument(
        title: title,
        paper: paper.isEmpty ? null : paper,
      );
    } else {
      document = Document.blank(profile: kind)
        ..apply(
          Transaction([
            UpdateOp(NodeId.root, {K.title: title}),
          ], label: 'Set title'),
        );
    }
    final session = DocSession.fresh(path, document);
    try {
      ctx.log.commit(
        path,
        ctx.workspace.target(path),
        tool: 'create_document',
        before: null,
        after: session.encode(ctx.clock()),
        at: ctx.clock(),
      );
      return {
        'path': path,
        'kind': kind.id,
        'pages': pagesJson(session),
        'changed': true,
      };
    } finally {
      session.dispose();
    }
  });
}

Map<String, Object?> _addPage(ToolContext ctx, Args a) {
  final path = a.requiredString('path', max: Limits.maxPathLength);
  final paper = _paper(a);
  final after = a.integer('after', min: 1, max: Limits.maxPages);
  return ctx.mutate(path, 'add_page', (s) {
    final pages = s.document.pages;
    if (pages.length >= Limits.maxPages) {
      throw const ToolFailure('The document has too many pages.');
    }
    if (after != null && after > pages.length) {
      throw ToolFailure(
        'There is no page $after to add a page after. The document has '
        '${pages.length} page(s).',
      );
    }
    final previous = pages[(after ?? pages.length) - 1];
    if (paper.isNotEmpty && previous.paperSize == null) {
      throw const ToolFailure(
        'Only the pages of a notebook have paper; leave "paper" out.',
      );
    }
    final known = {for (final p in pages) p.id};
    s.editor
      ..pageId = previous.id
      ..run('page.add', {if (paper.isNotEmpty) K.paper: paper});
    final added = s.document.pages.firstWhere((p) => !known.contains(p.id));
    return {
      'page': s.numberOf(added.id),
      'id': added.id.value,
      'pages': pagesJson(s),
    };
  });
}
