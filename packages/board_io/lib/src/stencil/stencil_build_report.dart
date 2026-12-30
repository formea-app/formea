library;

import 'svg_issue.dart';

final class StencilFileReport {
  const StencilFileReport(this.path, this.issues, {this.id});

  final String path;

  final String? id;

  final List<SvgIssue> issues;
}

final class StencilBuildReport {
  StencilBuildReport({required this.packId, this.release});

  final String packId;

  final String? release;

  int svgFiles = 0;

  final List<String> unmatched = [];

  int skippedByRecipe = 0;

  int icons = 0;

  final List<StencilFileReport> failed = [];

  final List<StencilFileReport> withIssues = [];

  final List<String> duplicateKeys = [];

  final List<String> duplicateIcons = [];

  final List<String> newIds = [];

  final List<String> collisions = [];

  final Map<String, String> newAliases = {};

  final List<String> newlyLegacy = [];

  int legacyDrawn = 0;

  final List<String> legacyWithoutArt = [];

  Map<SvgIssueKind, int> get issueCounts {
    final out = <SvgIssueKind, int>{};
    for (final f in [...withIssues, ...failed]) {
      for (final k in {for (final i in f.issues) i.kind}) {
        out[k] = (out[k] ?? 0) + 1;
      }
    }
    return out;
  }

  int get iconsWithUnsupported => withIssues
      .where(
        (f) => f.issues.any(
          (i) => i.kind.severity == SvgIssueSeverity.unsupported,
        ),
      )
      .length;

  int get iconsWithApproximations => withIssues
      .where(
        (f) => f.issues.any(
          (i) => i.kind.severity == SvgIssueSeverity.approximated,
        ),
      )
      .length;

  String toText() {
    final b = StringBuffer()
      ..writeln('Pack: $packId${release == null ? '' : ' (release $release)'}')
      ..writeln('SVG files in the download: $svgFiles')
      ..writeln('  skipped by the recipe (sizes, variants): $skippedByRecipe')
      ..writeln('  matched by no rule: ${unmatched.length}')
      ..writeln('  failed to compile: ${failed.length}')
      ..writeln('  same icon filed twice: ${duplicateIcons.length}')
      ..writeln('Icons: $icons')
      ..writeln('  with unsupported features: $iconsWithUnsupported')
      ..writeln('  with approximations: $iconsWithApproximations')
      ..writeln('Legacy icons drawn: $legacyDrawn')
      ..writeln('Legacy ids without artwork: ${legacyWithoutArt.length}')
      ..writeln('New ids: ${newIds.length}')
      ..writeln('New aliases: ${newAliases.length}')
      ..writeln('Newly retired: ${newlyLegacy.length}');
    final counts = issueCounts.entries.toList()
      ..sort((a, b) => a.key.index.compareTo(b.key.index));
    if (counts.isNotEmpty) {
      b.writeln('\nFindings (icons affected):');
      for (final e in counts) {
        b.writeln('  ${e.key.name} [${e.key.severity.name}]: ${e.value}');
      }
    }
    void list(String title, Iterable<String> items) {
      if (items.isEmpty) return;
      b.writeln('\n$title:');
      for (final i in items) {
        b.writeln('  $i');
      }
    }

    list('Failed', [
      for (final f in failed) '${f.path}: ${f.issues.join(', ')}',
    ]);
    list('Findings per icon', [
      for (final f in withIssues) '${f.id} (${f.path}): ${f.issues.join(', ')}',
    ]);
    list('Collisions (numbered ids)', collisions);
    list('Duplicate keys (left out)', duplicateKeys);
    list('Same icon filed twice (left out)', duplicateIcons);
    list('Aliases added', [
      for (final e in newAliases.entries) '${e.key} -> ${e.value}',
    ]);
    list('Retired in this build', newlyLegacy);
    list('Legacy ids without artwork', legacyWithoutArt);
    list('Matched by no rule', unmatched);
    return b.toString();
  }
}
