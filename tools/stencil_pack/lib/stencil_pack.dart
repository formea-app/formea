library;

import 'dart:io';

import 'package:args/args.dart';

import 'src/board_io_stencil.dart';
import 'src/recipe_files.dart';

const int exitUsage = 64;

const int exitData = 65;

int runStencilPack(List<String> arguments, {IOSink? out, IOSink? err}) {
  final o = out ?? stdout;
  final e = err ?? stderr;
  final build = ArgParser()
    ..addMultiOption(
      'source',
      abbr: 's',
      help: 'Directory or zip of SVG files.',
    )
    ..addOption('out', abbr: 'o', help: 'The .boardpack to write.')
    ..addOption('report', help: 'Build report (default: <out>.report.txt).')
    ..addOption('previous', help: 'Pack of the previous release (legacy art).')
    ..addOption('release', help: "Override the owner's release name.")
    ..addFlag('lock', defaultsTo: true, help: 'Rewrite the recipe ids.lock.');
  final export = ArgParser()..addOption('out', abbr: 'o', help: 'JSON file.');
  final parser = ArgParser()
    ..addFlag('help', abbr: 'h', negatable: false)
    ..addCommand('build', build)
    ..addCommand('export', export);
  final ArgResults args;
  try {
    args = parser.parse(arguments);
  } on FormatException catch (x) {
    e.writeln(x.message);
    e.writeln(_usage(parser));
    return exitUsage;
  }
  final command = args.command;
  if (args.flag('help') || command == null || command.rest.length != 1) {
    (command == null && !args.flag('help') ? e : o).writeln(_usage(parser));
    return args.flag('help') ? 0 : exitUsage;
  }
  final recipeDir = Directory(command.rest.single);
  try {
    final recipe = readRecipe(recipeDir);
    final lock = readLock(recipeDir, recipe.id);
    switch (command.name) {
      case 'build':
        return _build(recipe, lock, recipeDir, command, o, e);
      case 'export':
        final path = command.option('out');
        if (path == null) {
          e.writeln('export needs --out');
          return exitUsage;
        }
        File(
          path,
        ).writeAsStringSync(StencilRecipeBundle(recipe, lock).encode());
        o.writeln('Wrote $path');
        return 0;
    }
  } on FormatException catch (x) {
    e.writeln('error: ${x.message}');
    return exitData;
  } on StencilSourceException catch (x) {
    e.writeln('error: ${x.message}');
    return exitData;
  } on FileSystemException catch (x) {
    e.writeln('error: ${x.message} ${x.path ?? ''}');
    return exitData;
  }
  return exitUsage;
}

int _build(
  StencilRecipe recipe,
  IdsLock lock,
  Directory recipeDir,
  ArgResults args,
  IOSink o,
  IOSink e,
) {
  final sources = args.multiOption('source');
  final outPath = args.option('out');
  if (sources.isEmpty || outPath == null) {
    e.writeln('build needs --source and --out');
    return exitUsage;
  }
  final files = [for (final s in sources) ...readSources(s)];
  final previousPath = args.option('previous');
  final previous = previousPath == null
      ? null
      : PackDocument.decode(File(previousPath).readAsBytesSync());
  final result = const StencilPackBuilder().build(
    recipe: recipe,
    files: files,
    lock: lock,
    previous: previous,
    release: args.option('release'),
  );
  if (result.report.icons == 0) {
    e.writeln('error: no icon was built; is --source the right download?');
    e.write(result.report.toText());
    return exitData;
  }
  final bytes = result.pack.encode();
  File(outPath).writeAsBytesSync(bytes);
  final reportPath = args.option('report') ?? '$outPath.report.txt';
  File(reportPath).writeAsStringSync(result.report.toText());
  if (args.flag('lock')) {
    File(
      '${recipeDir.path}/$lockFileName',
    ).writeAsStringSync(result.lock.encode());
  }
  final r = result.report;
  o.writeln(
    'Built $outPath: ${r.icons} icons, ${r.legacyDrawn} legacy, '
    '${bytes.length} bytes; ${r.failed.length} failed, '
    '${r.iconsWithUnsupported} with unsupported features. '
    'Report: $reportPath',
  );
  return 0;
}

String _usage(ArgParser p) =>
    'Usage: stencil_pack build <recipe dir> --source <dir|zip> '
    '--out <file.boardpack> [options]\n'
    '       stencil_pack export <recipe dir> --out <file.json>\n\n'
    'build options:\n${p.commands['build']!.usage}';
