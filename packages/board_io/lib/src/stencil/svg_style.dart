library;

import 'svg_css.dart';
import 'svg_tree.dart';

const Set<String> inheritedProperties = {
  'fill',
  'fill-opacity',
  'fill-rule',
  'stroke',
  'stroke-width',
  'stroke-opacity',
  'stroke-linejoin',
  'stroke-linecap',
  'stroke-dasharray',
  'stroke-miterlimit',
  'color',
  'visibility',
  'clip-rule',
  'marker',
  'marker-start',
  'marker-mid',
  'marker-end',
};

const Set<String> ownProperties = {
  'opacity',
  'display',
  'clip-path',
  'mask',
  'filter',
  'stop-color',
  'stop-opacity',
  'mix-blend-mode',
  'vector-effect',
};

typedef ComputedStyle = Map<String, String>;

final class StyleCascade {
  const StyleCascade(this.sheet);

  final StyleSheet sheet;

  ComputedStyle compute(SvgElement e, ComputedStyle parent) {
    final specified = <String, String>{};
    for (final entry in e.attributes.entries) {
      final k = entry.key;
      if (inheritedProperties.contains(k) || ownProperties.contains(k)) {
        specified[k] = entry.value.trim();
      }
    }
    if (sheet.rules.isNotEmpty) {
      final classes = (e['class'] ?? '')
          .split(RegExp(r'\s+'))
          .where((c) => c.isNotEmpty)
          .toSet();
      for (final decls in sheet.matching(e.name, e['id'], classes)) {
        specified.addAll(decls);
      }
    }
    final inline = e['style'];
    if (inline != null) specified.addAll(parseDeclarations(inline));

    final out = <String, String>{};
    for (final p in inheritedProperties) {
      final v = specified[p];
      final value = v == null || v == 'inherit' ? parent[p] : v;
      if (value != null) out[p] = value;
    }
    for (final p in ownProperties) {
      final v = specified[p];
      final value = v == 'inherit' ? parent[p] : v;
      if (value != null) out[p] = value;
    }
    return out;
  }
}
