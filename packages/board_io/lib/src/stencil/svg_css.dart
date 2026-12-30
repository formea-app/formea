library;

Map<String, String> parseDeclarations(String text) {
  final out = <String, String>{};
  for (final part in text.split(';')) {
    final colon = part.indexOf(':');
    if (colon <= 0) continue;
    final name = part.substring(0, colon).trim().toLowerCase();
    var value = part.substring(colon + 1).trim();
    final bang = value.toLowerCase().indexOf('!important');
    if (bang >= 0) value = value.substring(0, bang).trim();
    if (name.isEmpty || value.isEmpty) continue;
    out[name] = value;
  }
  return out;
}

final class SimpleSelector {
  const SimpleSelector({this.tag, this.id, this.classes = const []});

  final String? tag;

  final String? id;

  final List<String> classes;

  int get specificity =>
      (id != null ? 10000 : 0) + classes.length * 100 + (tag != null ? 1 : 0);

  bool matches(String tag, String? elementId, Set<String> elementClasses) {
    if (this.tag != null && this.tag != tag) return false;
    if (id != null && id != elementId) return false;
    for (final c in classes) {
      if (!elementClasses.contains(c)) return false;
    }
    return true;
  }
}

final class CssRule {
  const CssRule(this.selector, this.declarations, this.order);

  final SimpleSelector selector;

  final Map<String, String> declarations;

  final int order;
}

final class StyleSheet {
  StyleSheet();

  final List<CssRule> rules = [];

  final List<String> skippedSelectors = [];

  void addText(String text) {
    final css = text.replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), ' ');
    var i = 0;
    while (i < css.length) {
      final open = css.indexOf('{', i);
      if (open < 0) break;
      final prelude = css.substring(i, open).trim();
      final close = _matchingBrace(css, open);
      final body = css.substring(open + 1, close < 0 ? css.length : close);
      i = close < 0 ? css.length : close + 1;
      if (prelude.startsWith('@')) {
        skippedSelectors.add(prelude);
        continue;
      }
      final declarations = parseDeclarations(body);
      for (final raw in prelude.split(',')) {
        final s = raw.trim();
        if (s.isEmpty) continue;
        final sel = _parseSelector(s);
        if (sel == null) {
          skippedSelectors.add(s);
        } else {
          rules.add(CssRule(sel, declarations, rules.length));
        }
      }
    }
  }

  List<Map<String, String>> matching(
    String tag,
    String? id,
    Set<String> classes,
  ) {
    final hits = [
      for (final r in rules)
        if (r.selector.matches(tag, id, classes)) r,
    ];
    hits.sort((a, b) {
      final s = a.selector.specificity.compareTo(b.selector.specificity);
      return s != 0 ? s : a.order.compareTo(b.order);
    });
    return [for (final r in hits) r.declarations];
  }
}

int _matchingBrace(String s, int open) {
  var depth = 0;
  for (var i = open; i < s.length; i++) {
    final c = s.codeUnitAt(i);
    if (c == 0x7B) depth++;
    if (c == 0x7D) {
      depth--;
      if (depth == 0) return i;
    }
  }
  return -1;
}

final RegExp _compound = RegExp(r'^([a-zA-Z][\w-]*|\*)?((?:[.#][\w-]+)*)$');

SimpleSelector? _parseSelector(String s) {
  final m = _compound.firstMatch(s);
  if (m == null) return null;
  final tag = m[1];
  String? id;
  final classes = <String>[];
  for (final part in RegExp(r'[.#][\w-]+').allMatches(m[2] ?? '')) {
    final text = part[0]!;
    if (text.startsWith('#')) {
      if (id != null) return null;
      id = text.substring(1);
    } else {
      classes.add(text.substring(1));
    }
  }
  if (tag == null && id == null && classes.isEmpty) return null;
  return SimpleSelector(
    tag: tag == '*' ? null : tag,
    id: id,
    classes: List.unmodifiable(classes),
  );
}
