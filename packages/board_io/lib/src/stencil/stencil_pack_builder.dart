library;

import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'ids_lock.dart';
import 'pack_art.dart';
import 'pack_document.dart';
import 'recipe_names.dart';
import 'stencil_build_report.dart';
import 'stencil_recipe.dart';
import 'stencil_source.dart';
import 'svg_issue.dart';
import 'svg_stencil_compiler.dart';

final class StencilBuild {
  const StencilBuild(this.pack, this.lock, this.report);

  final PackDocument pack;

  final IdsLock lock;

  final StencilBuildReport report;
}

final class _Icon {
  _Icon({
    required this.key,
    required this.path,
    required this.name,
    required this.category,
    required this.stencil,
    required this.hash,
    required this.issues,
  });

  final String key;
  final String path;
  final String name;
  final String? category;
  PackStencil stencil;
  final String hash;
  final List<SvgIssue> issues;
  String? id;
}

final class StencilPackBuilder {
  const StencilPackBuilder({this.compiler = const SvgStencilCompiler()});

  final SvgStencilCompiler compiler;

  StencilBuild build({
    required StencilRecipe recipe,
    required List<StencilSourceFile> files,
    IdsLock? lock,
    PackDocument? previous,
    String? release,
  }) {
    final oldLock = lock ?? IdsLock.empty(recipe.id);
    final rel = release ?? _release(recipe, files);
    final report = StencilBuildReport(packId: recipe.id, release: rel);

    final icons = <_Icon>[];
    final keys = <String>{};
    final drawn = <String, String>{};
    final sorted = [...files]..sort((a, b) => a.path.compareTo(b.path));
    for (final f in sorted) {
      final path = _normalise(f.path);
      if (!isStencilSourcePath(path)) continue;
      report.svgFiles++;
      RecipeFileGroup? group;
      Match? m;
      for (final g in recipe.files) {
        m = g.match.firstMatch(path);
        if (m != null) {
          group = g;
          break;
        }
      }
      if (group == null || m == null) {
        report.unmatched.add(path);
        continue;
      }
      if (group.skip) {
        report.skippedByRecipe++;
        continue;
      }
      var key = path;
      for (final r in recipe.keyRules) {
        key = r.apply(key);
      }
      if (!keys.add(key)) {
        report.duplicateKeys.add('$path (key $key)');
        continue;
      }
      final art = compiler.compileBytes(f.bytes);
      if (!art.ok) {
        report.failed.add(StencilFileReport(path, art.issues));
        continue;
      }
      final name = recipeDisplayName(
        recipe,
        expandTemplate(group.name, m),
        path,
        titleCase: group.titleCase,
      );
      final rawCat = group.category == null
          ? null
          : expandTemplate(group.category!, m).trim();
      final stencil = PackStencil(
        id: '',
        name: name,
        width: art.width,
        height: art.height,
        art: art.layers,
        keywords: List.unmodifiable({
          for (final k in group.keywords)
            if (recipeKeyword(expandTemplate(k, m)) case final kw
                when kw.isNotEmpty)
              kw,
        }),
        label: group.label,
      );
      final hash = artHash(stencil);
      final earlier = drawn['$name\n$hash'];
      if (earlier != null) {
        report.duplicateIcons.add('$path (same as $earlier)');
        continue;
      }
      drawn['$name\n$hash'] = path;
      icons.add(
        _Icon(
          key: key,
          path: path,
          name: name,
          category: rawCat == null || rawCat.isEmpty ? null : rawCat,
          stencil: stencil,
          hash: hash,
          issues: art.issues,
        ),
      );
    }

    final lockedByKey = {for (final e in oldLock.entries) e.key: e};
    final legacyByKey = {for (final e in oldLock.legacy) e.key: e};
    final present = {for (final i in icons) i.key};
    final missing = [
      for (final e in oldLock.entries)
        if (!present.contains(e.key)) e,
    ];
    final used = <String>{...oldLock.allIds};
    final aliases = {...oldLock.aliases};
    final legacy = [
      for (final e in oldLock.legacy)
        if (!present.contains(e.key)) e,
    ];
    final consumed = <IdsLockEntry>{};

    for (final i in icons) {
      final known = lockedByKey[i.key] ?? legacyByKey[i.key];
      if (known != null) i.id = known.id;
    }
    for (final i in icons) {
      if (i.id != null) continue;
      final derived = deriveStencilId(recipe, i.name);
      final back = legacy.where((e) => e.id == derived).firstOrNull;
      if (back != null) {
        legacy.remove(back);
        i.id = back.id;
        continue;
      }
      final from = _renamedFrom(recipe, i, derived, missing, consumed);
      if (from != null) {
        consumed.add(from);
        if (derived == from.id) {
          i.id = from.id;
          continue;
        }
        i.id = _unique(derived, used, report);
        aliases[from.id] = i.id!;
        report.newAliases[from.id] = i.id!;
        report.newIds.add(i.id!);
        continue;
      }
      i.id = _unique(derived, used, report);
      report.newIds.add(i.id!);
    }
    for (final i in icons) {
      if (i.issues.isNotEmpty) {
        report.withIssues.add(StencilFileReport(i.path, i.issues, id: i.id));
      }
    }
    for (final e in missing) {
      if (consumed.contains(e)) continue;
      legacy.add(e);
      report.newlyLegacy.add(e.id);
    }
    for (final k in aliases.keys.toList()) {
      var target = aliases[k]!;
      for (var hops = 0; hops < 16 && aliases.containsKey(target); hops++) {
        target = aliases[target]!;
      }
      aliases[k] = target;
    }

    final rawCats = {for (final i in icons) ?i.category};
    final ordered = [
      for (final raw in recipe.categories.keys)
        if (rawCats.contains(raw)) raw,
      ...([
        for (final raw in rawCats)
          if (!recipe.categories.containsKey(raw)) raw,
      ]..sort(
        (a, b) => recipeCategoryName(a).compareTo(recipeCategoryName(b)),
      )),
    ];
    final categories = <String>[];
    final catIndex = <String, int>{};
    for (final raw in ordered) {
      final display = recipe.categories[raw] ?? recipeCategoryName(raw);
      var index = categories.indexOf(display);
      if (index < 0) {
        index = categories.length;
        categories.add(display);
      }
      catIndex[raw] = index;
    }

    icons.sort((a, b) {
      final ca = a.category == null ? 1 << 30 : catIndex[a.category]!;
      final cb = b.category == null ? 1 << 30 : catIndex[b.category]!;
      if (ca != cb) return ca.compareTo(cb);
      final n = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      return n != 0 ? n : a.id!.compareTo(b.id!);
    });
    final aliasesOf = <String, List<String>>{};
    for (final e in aliases.entries) {
      (aliasesOf[e.value] ??= []).add(e.key);
    }
    for (final l in aliasesOf.values) {
      l.sort();
    }
    final stencils = <PackStencil>[];
    for (final i in icons) {
      stencils.add(
        i.stencil.copyWith(
          id: i.id,
          category: i.category == null ? null : catIndex[i.category],
          aliases: aliasesOf[i.id] ?? const [],
        ),
      );
      report.icons++;
    }
    final previousById = {
      for (final s in previous?.stencils ?? const <PackStencil>[]) s.id: s,
    };
    final previousCats = previous?.categories ?? const <String>[];
    legacy.sort((a, b) => a.id.compareTo(b.id));
    for (final e in legacy) {
      final old = previousById[e.id];
      if (old == null) {
        report.legacyWithoutArt.add(e.id);
        continue;
      }
      final oldCat = old.category;
      final catName = oldCat != null && oldCat < previousCats.length
          ? previousCats[oldCat]
          : null;
      final idx = catName == null ? -1 : categories.indexOf(catName);
      stencils.add(
        old.copyWith(
          legacy: true,
          category: idx >= 0 ? idx : null,
          aliases: aliasesOf[e.id] ?? const [],
        ),
      );
      report.legacyDrawn++;
    }

    final pack = PackDocument(
      id: recipe.id,
      name: recipe.name,
      group: recipe.group,
      notice: recipe.notice,
      sourceName: recipe.sourceName,
      sourceRelease: rel,
      sourceUrl: recipe.sourceUrl,
      categories: categories,
      stencils: stencils,
    );
    final newLock = IdsLock(
      pack: recipe.id,
      entries: [
        for (final i in icons)
          IdsLockEntry(key: i.key, id: i.id!, name: i.name, art: i.hash),
      ],
      legacy: legacy,
      aliases: aliases,
    );
    return StencilBuild(pack, newLock, report);
  }

  IdsLockEntry? _renamedFrom(
    StencilRecipe recipe,
    _Icon icon,
    String derived,
    List<IdsLockEntry> missing,
    Set<IdsLockEntry> consumed,
  ) {
    for (final e in missing) {
      if (!consumed.contains(e) && recipe.renames[e.key] == icon.key) return e;
    }
    for (final e in missing) {
      if (!consumed.contains(e) && e.id == derived) return e;
    }
    final same = [
      for (final e in missing)
        if (!consumed.contains(e) && e.art.isNotEmpty && e.art == icon.hash) e,
    ];
    return same.length == 1 ? same.single : null;
  }

  String _unique(String derived, Set<String> used, StencilBuildReport report) {
    if (used.add(derived)) return derived;
    for (var n = 2; ; n++) {
      final candidate = '$derived$n';
      if (used.add(candidate)) {
        report.collisions.add('$candidate (from $derived)');
        return candidate;
      }
    }
  }
}

String artHash(PackStencil s) {
  final json = jsonEncode({
    'w': roundTo(s.width, 3),
    'h': roundTo(s.height, 3),
    'art': [for (final a in s.art) a.toJson()],
  });
  return sha256.convert(utf8.encode(json)).toString().substring(0, 16);
}

String _normalise(String path) {
  var p = path.replaceAll('\\', '/');
  while (p.startsWith('./')) {
    p = p.substring(2);
  }
  while (p.startsWith('/')) {
    p = p.substring(1);
  }
  return p;
}

String? _release(StencilRecipe recipe, List<StencilSourceFile> files) {
  final re = recipe.releaseFrom;
  if (re == null) return null;
  for (final f in files) {
    final m = re.firstMatch(_normalise(f.path));
    if (m != null) return expandTemplate(recipe.releaseFormat, m);
  }
  return null;
}
