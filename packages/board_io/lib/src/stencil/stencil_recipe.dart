library;

final class RecipeRewrite {
  RecipeRewrite(String pattern, this.replacement) : pattern = RegExp(pattern);

  final RegExp pattern;

  final String replacement;

  String apply(String input) =>
      input.replaceAllMapped(pattern, (m) => expandTemplate(replacement, m));
}

final class RecipeFileGroup {
  RecipeFileGroup({
    required String match,
    this.category,
    this.name = r'$1',
    this.skip = false,
    this.keywords = const [],
    this.label = true,
    this.titleCase = false,
  }) : match = RegExp(match);

  final RegExp match;

  final String? category;

  final String name;

  final bool skip;

  final List<String> keywords;

  final bool label;

  final bool titleCase;
}

final class StencilRecipe {
  StencilRecipe({
    required this.id,
    required this.name,
    required this.files,
    this.group = 'Cloud',
    this.notice,
    this.sourceName,
    this.sourceUrl,
    this.downloadUrl,
    this.directDownloads = const [],
    this.usage,
    this.releaseFrom,
    this.releaseFormat = r'$1',
    this.categories = const {},
    this.nameRules = const [],
    this.idRules = const [],
    this.keyRules = const [],
    this.renames = const {},
  });

  final String id;

  final String name;

  final String group;

  final String? notice;

  final String? sourceName;

  final String? sourceUrl;

  final String? downloadUrl;

  final List<String> directDownloads;

  final String? usage;

  final RegExp? releaseFrom;

  final String releaseFormat;

  final Map<String, String> categories;

  final List<RecipeRewrite> nameRules;

  final List<RecipeRewrite> idRules;

  final List<RecipeRewrite> keyRules;

  final Map<String, String> renames;

  final List<RecipeFileGroup> files;

  static StencilRecipe fromJson(Object? json) {
    if (json is! Map) throw const FormatException('recipe: not a mapping');
    String? str(Object? v) => v is String ? v : null;
    String req(String key) =>
        str(json[key]) ?? (throw FormatException('recipe: missing "$key"'));
    final source = json['source'];
    final src = source is Map ? source : const <Object?, Object?>{};
    final release = src['release'];
    final rel = release is Map ? release : const <Object?, Object?>{};
    final files = json['files'];
    if (files is! List || files.isEmpty) {
      throw const FormatException('recipe: "files" must list file groups');
    }
    final id = req('id');
    if (!RegExp(r'^[a-z0-9]+$').hasMatch(id)) {
      throw FormatException(
        'recipe: id "$id" must be lower-case letters and digits',
      );
    }
    try {
      return StencilRecipe(
        id: id,
        name: req('name'),
        group: str(json['group']) ?? 'Cloud',
        notice: str(json['notice']),
        sourceName: str(src['name']),
        sourceUrl: str(src['url']),
        downloadUrl: str(src['download']),
        directDownloads: _httpsList(src['directDownload']),
        usage: str(src['usage']),
        releaseFrom: str(rel['from']) == null
            ? null
            : RegExp(str(rel['from'])!),
        releaseFormat: str(rel['format']) ?? r'$1',
        categories: {
          if (json['categories'] is Map)
            for (final e in (json['categories'] as Map).entries)
              '${e.key}': '${e.value}',
        },
        nameRules: _rewrites(json['names']),
        idRules: _rewrites(json['ids']),
        keyRules: _rewrites(json['keys']),
        renames: {
          if (json['renames'] is Map)
            for (final e in (json['renames'] as Map).entries)
              '${e.key}': '${e.value}',
        },
        files: [
          for (final g in files)
            if (g is Map)
              RecipeFileGroup(
                match:
                    str(g['match']) ??
                    (throw const FormatException(
                      'recipe: group without "match"',
                    )),
                category: str(g['category']),
                name: str(g['name']) ?? r'$1',
                skip: g['skip'] == true,
                keywords: [
                  if (g['keywords'] is List)
                    for (final k in g['keywords'] as List) '$k',
                ],
                label: g['label'] != false,
                titleCase: g['case'] == 'title',
              ),
        ],
      );
    } on FormatException {
      rethrow;
    } catch (e) {
      throw FormatException('recipe: $e');
    }
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'group': group,
    if (notice != null) 'notice': notice,
    'source': {
      if (sourceName != null) 'name': sourceName,
      if (sourceUrl != null) 'url': sourceUrl,
      if (downloadUrl != null) 'download': downloadUrl,
      if (directDownloads.isNotEmpty) 'directDownload': directDownloads,
      if (usage != null) 'usage': usage,
      if (releaseFrom != null)
        'release': {'from': releaseFrom!.pattern, 'format': releaseFormat},
    },
    if (categories.isNotEmpty) 'categories': categories,
    if (nameRules.isNotEmpty) 'names': _rewritesJson(nameRules),
    if (idRules.isNotEmpty) 'ids': _rewritesJson(idRules),
    if (keyRules.isNotEmpty) 'keys': _rewritesJson(keyRules),
    if (renames.isNotEmpty) 'renames': renames,
    'files': [
      for (final g in files)
        {
          'match': g.match.pattern,
          if (g.category != null) 'category': g.category,
          if (g.name != r'$1') 'name': g.name,
          if (g.skip) 'skip': true,
          if (g.keywords.isNotEmpty) 'keywords': g.keywords,
          if (!g.label) 'label': false,
          if (g.titleCase) 'case': 'title',
        },
    ],
  };
}

List<RecipeRewrite> _rewrites(Object? json) {
  if (json is! List) return const [];
  return [
    for (final r in json)
      if (r is List && r.length == 2)
        RecipeRewrite('${r[0]}', '${r[1]}')
      else
        throw FormatException(
          'recipe: a rewrite must be [pattern, replacement]: $r',
        ),
  ];
}

List<String> _httpsList(Object? json) {
  if (json == null) return const [];
  if (json is! List) {
    throw const FormatException('recipe: "directDownload" must be a list');
  }
  return List.unmodifiable([
    for (final v in json)
      if (_isHttps(v))
        v as String
      else
        throw FormatException(
          'recipe: "directDownload" entries must be https addresses: $v',
        ),
  ]);
}

bool _isHttps(Object? v) {
  if (v is! String) return false;
  final uri = Uri.tryParse(v);
  return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
}

List<Object?> _rewritesJson(List<RecipeRewrite> rules) => [
  for (final r in rules) [r.pattern.pattern, r.replacement],
];

String expandTemplate(String template, Match m) {
  final out = StringBuffer();
  for (var i = 0; i < template.length; i++) {
    final c = template[i];
    if (c == r'$' && i + 1 < template.length) {
      final n = template[i + 1];
      if (n == r'$') {
        out.write(r'$');
        i++;
        continue;
      }
      final d = int.tryParse(n);
      if (d != null) {
        out.write(d <= m.groupCount ? (m.group(d) ?? '') : '');
        i++;
        continue;
      }
    }
    out.write(c);
  }
  return out.toString();
}
