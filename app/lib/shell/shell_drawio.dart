part of 'shell_controller.dart';

final class ImportSummary {
  const ImportSummary({
    required this.imported,
    required this.failures,
    required this.warnings,
  });

  final int imported;

  int get total => imported + failures.length;

  final List<ShellNotice> failures;

  final List<ImportWarning> warnings;
}

extension DrawioFlows on ShellController {
  static const String _icons = 'aws';

  Future<DocumentSession?> importDrawio() async {
    final picked = await services.dialogs.openDrawios();
    if (picked.length < 2) {
      return picked.isEmpty ? null : importDrawioFile(picked.single);
    }
    await importDrawioFiles(picked);
    return null;
  }

  Future<DocumentSession?> importDrawioFile(PickedFile picked) async {
    final ImportResult result;
    try {
      result = await _readDrawio(picked);
    } on DrawioImportException catch (e) {
      notify(ImportFailedNotice(e.error, picked.name));
      return null;
    }
    final library = services.library;
    final s = _add(
      result.document,
      LibrarySource(library, library.newId()),
      assets: result.assets,
      needsSave: true,
    );
    await save(s);
    if (result.warnings.isNotEmpty) {
      await prompts?.showImportWarnings(result.warnings);
    }
    return s;
  }

  Future<ImportSummary> importDrawioFiles(List<PickedFile> picked) async {
    final started = _active;
    final failures = <ShellNotice>[];
    final warnings = <ImportWarning>[];
    var imported = 0;
    for (final file in picked) {
      await Future<void>.delayed(Duration.zero);
      try {
        final result = await _readDrawio(file);
        if (await _keep(result)) {
          imported++;
          warnings.addAll(result.warnings);
        } else {
          failures.add(SaveFailedNotice(file.name));
        }
      } on DrawioImportException catch (e) {
        failures.add(ImportFailedNotice(e.error, file.name));
      }
    }
    if (imported > 0 && _active == started) activate(null);
    final summary = ImportSummary(
      imported: imported,
      failures: failures,
      warnings: warnings,
    );
    await prompts?.showImportSummary(summary);
    return summary;
  }

  Future<ImportResult> _readDrawio(PickedFile picked) async {
    final packs = services.packs;
    await packs.load();
    final shapes = services.env.shapes();
    final installed = packs.pack(_icons)?.library.shapes;
    final known = (await packs.recipe(_icons))?.lock.allIds ?? const {};
    final result = DrawioImporter.import(
      DrawioImporter.textIn(picked.bytes) ?? '',
      shapes: shapes,
      iconIds: installed == null
          ? known
          : [for (final d in installed) d.id, ...known.where(shapes.has)],
    );
    ShellController._nameAfter(result.document, picked.name);
    return result;
  }

  Future<bool> _keep(ImportResult result) async {
    final library = services.library;
    final s = DocumentSession(
      document: result.document,
      source: LibrarySource(
        library,
        library.newId(),
        fileUnder: homeSubject.value,
      ),
      env: services.env,
      assets: result.assets,
      needsSave: true,
    );
    try {
      return await s.save();
    } finally {
      s.dispose();
    }
  }
}
