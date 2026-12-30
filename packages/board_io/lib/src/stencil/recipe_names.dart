library;

import 'stencil_recipe.dart';

String deriveStencilId(StencilRecipe recipe, String name) {
  var n = name;
  for (final r in recipe.idRules) {
    n = r.apply(n);
  }
  final words = n
      .split(RegExp('[^A-Za-z0-9]+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return '${recipe.id}.icon';
  final b = StringBuffer(words.first.toLowerCase());
  for (final w in words.skip(1)) {
    b
      ..write(w[0].toUpperCase())
      ..write(w.substring(1));
  }
  return '${recipe.id}.$b';
}

String recipeDisplayName(
  StencilRecipe recipe,
  String raw,
  String path, {
  bool titleCase = false,
}) {
  var n = raw;
  for (final r in recipe.nameRules) {
    n = r.apply(n);
  }
  n = n.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (titleCase) n = _titleCase(n);
  if (n.isNotEmpty) return n;
  final file = path.substring(path.lastIndexOf('/') + 1);
  return file.substring(0, file.length - 4);
}

String recipeKeyword(String raw) => raw
    .replaceAll(RegExp(r'[-_]+'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim()
    .toLowerCase();

const Set<String> _minorWords = {
  'a',
  'an',
  'and',
  'as',
  'at',
  'by',
  'for',
  'in',
  'of',
  'on',
  'or',
  'the',
  'to',
  'with',
};

String _titleCase(String name) {
  final words = name.split(' ');
  for (var i = 0; i < words.length; i++) {
    final w = words[i];
    if (w.isEmpty || w[0].toLowerCase() != w[0]) continue;
    if (i > 0 && _minorWords.contains(w)) continue;
    words[i] = w[0].toUpperCase() + w.substring(1);
  }
  return words.join(' ');
}

String recipeCategoryName(String raw) => raw
    .replaceAll(RegExp(r'[-_]+'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
