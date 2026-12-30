library;

import 'dart:convert';
import 'dart:io';

import 'package:stencil_pack/src/board_io_stencil.dart';
import 'package:stencil_pack/src/recipe_files.dart';
import 'package:stencil_pack/stencil_pack.dart';
import 'package:test/test.dart';

final class _Sink {
  final out = _Capture();
  final err = _Capture();
}

final class _Capture implements IOSink {
  final StringBuffer text = StringBuffer();

  @override
  Encoding encoding = utf8;

  @override
  void write(Object? object) => text.write(object);

  @override
  void writeln([Object? object = '']) => text.writeln(object);

  @override
  void writeAll(Iterable<Object?> objects, [String separator = '']) =>
      text.writeAll(objects, separator);

  @override
  void writeCharCode(int charCode) => text.writeCharCode(charCode);

  @override
  void add(List<int> data) => text.write(utf8.decode(data));

  @override
  void addError(Object error, [StackTrace? stackTrace]) => text.write(error);

  @override
  Future<void> addStream(Stream<List<int>> stream) async {}

  @override
  Future<void> close() async {}

  @override
  Future<void> get done async {}

  @override
  Future<void> flush() async {}
}

const _recipeYaml = r'''
id: demo
name: Demo
notice: Demo icons.
source:
  name: Demo set
  url: https://example.com
keys:
  - ['^.*?(icons/)', '$1']
categories:
  shapes: Shapes
files:
  - match: '(?:^|/)icons/(shapes)/([a-z-]+)\.svg$'
    category: '$1'
    name: '$2'
    keywords: ['demo']
  - match: '(?:^|/)icons/dark/'
    skip: true
names:
  - ['-', ' ']
''';

String _svg(String colour) =>
    '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="10" '
    'fill="$colour"/></svg>';

void main() {
  late Directory tmp;
  late Directory recipe;
  late Directory source;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('stencil_pack_test');
    recipe = Directory('${tmp.path}/recipe')..createSync();
    File('${recipe.path}/pack.yaml').writeAsStringSync(_recipeYaml);
    source = Directory('${tmp.path}/download/set-v1/icons/shapes')
      ..createSync(recursive: true);
    File('${source.path}/red-dot.svg').writeAsStringSync(_svg('#f00'));
    File('${source.path}/blue-dot.svg').writeAsStringSync(_svg('#00f'));
    Directory('${tmp.path}/download/set-v1/icons/dark').createSync();
    File(
      '${tmp.path}/download/set-v1/icons/dark/red-dot.svg',
    ).writeAsStringSync(_svg('#800'));
  });

  tearDown(() => tmp.deleteSync(recursive: true));

  int run(List<String> args, _Sink s) =>
      runStencilPack(args, out: s.out, err: s.err);

  test('build writes the pack, the report and the lock', () {
    final s = _Sink();
    final out = '${tmp.path}/demo.boardpack';
    final code = run([
      'build',
      recipe.path,
      '--source',
      '${tmp.path}/download',
      '--out',
      out,
      '--release',
      'v1',
    ], s);
    expect(code, 0, reason: s.err.text.toString());
    expect(s.out.text.toString(), contains('2 icons'));
    final pack = PackDocument.decode(File(out).readAsBytesSync());
    expect(pack.sourceRelease, 'v1');
    expect(pack.stencils.map((p) => p.id), ['demo.blueDot', 'demo.redDot']);
    expect(pack.stencils.first.name, 'blue dot');
    final report = File('$out.report.txt').readAsStringSync();
    expect(report, contains('skipped by the recipe (sizes, variants): 1'));
    final lock = File('${recipe.path}/ids.lock').readAsStringSync();
    expect(
      IdsLock.decode(lock).entries.map((e) => e.key),
      ['icons/shapes/blue-dot.svg', 'icons/shapes/red-dot.svg'],
      reason: 'keys do not depend on where the download was unpacked',
    );

    final moved = Directory('${tmp.path}/elsewhere');
    Directory('${tmp.path}/download').renameSync(moved.path);
    expect(
      run(['build', recipe.path, '-s', moved.path, '-o', out], _Sink()),
      0,
    );
    expect(File('${recipe.path}/ids.lock').readAsStringSync(), lock);
  });

  test('--no-lock leaves the lock alone; export writes the bundle', () {
    final out = '${tmp.path}/demo.boardpack';
    expect(
      run([
        'build',
        recipe.path,
        '-s',
        '${tmp.path}/download',
        '-o',
        out,
        '--no-lock',
      ], _Sink()),
      0,
    );
    expect(File('${recipe.path}/ids.lock').existsSync(), isFalse);

    final json = '${tmp.path}/demo.json';
    expect(run(['export', recipe.path, '--out', json], _Sink()), 0);
    final bundle = StencilRecipeBundle.decode(File(json).readAsStringSync());
    expect(bundle.recipe.id, 'demo');
    expect(bundle.lock.entries, isEmpty);
  });

  test('wrong usage and unreadable input give their exit codes', () {
    expect(run([], _Sink()), exitUsage);
    expect(run(['build'], _Sink()), exitUsage);
    expect(run(['build', recipe.path], _Sink()), exitUsage);
    expect(run(['--bogus'], _Sink()), exitUsage);
    expect(run(['export', recipe.path], _Sink()), exitUsage);
    expect(run(['--help'], _Sink()), 0);
    final s = _Sink();
    expect(
      run([
        'build',
        '${tmp.path}/nowhere',
        '-s',
        source.path,
        '-o',
        '${tmp.path}/x.boardpack',
      ], s),
      exitData,
    );
    expect(s.err.text.toString(), contains('pack.yaml'));
    expect(
      run([
        'build',
        recipe.path,
        '-s',
        '${tmp.path}/nothing-here',
        '-o',
        '${tmp.path}/x.boardpack',
      ], _Sink()),
      exitData,
    );
    final empty = Directory('${tmp.path}/empty')..createSync();
    expect(
      run([
        'build',
        recipe.path,
        '-s',
        empty.path,
        '-o',
        '${tmp.path}/x.boardpack',
      ], _Sink()),
      exitData,
      reason: 'no icon built',
    );
  });

  group('checked-in recipes and assets', () {
    final root = Directory.current.path.endsWith('stencil_pack')
        ? '${Directory.current.path}/../..'
        : Directory.current.path;
    final recipes = Directory('$root/tools/stencil_pack/recipes');
    final assets = '$root/packages/board_packs/assets';

    test('every recipe and its lock read', () {
      for (final id in ['k8s', 'aws', 'gcp']) {
        final dir = Directory('${recipes.path}/$id');
        final r = readRecipe(dir);
        expect(r.id, id);
        final lock = readLock(dir, id);
        expect(lock.entries, isNotEmpty, reason: '$id has been built');
      }
    });

    test('the bundled recipes are the export of the recipe folders', () {
      for (final id in ['aws', 'gcp']) {
        final dir = Directory('${recipes.path}/$id');
        final expected = StencilRecipeBundle(
          readRecipe(dir),
          readLock(dir, id),
        ).encode();
        expect(
          File('$assets/recipes/$id.json').readAsStringSync(),
          expected,
          reason: 'run `stencil_pack export recipes/$id` after a change',
        );
      }
    });

    test('the bundled Kubernetes pack matches its lock and its NOTICE', () {
      final pack = PackDocument.decode(
        File('$assets/packs/k8s.boardpack').readAsBytesSync(),
      );
      final lock = readLock(Directory('${recipes.path}/k8s'), 'k8s');
      expect(
        pack.stencils.where((s) => !s.legacy).map((s) => s.id).toSet(),
        lock.entries.map((e) => e.id).toSet(),
      );
      expect(pack.notice, contains('Apache-2.0'));
      expect(
        File('$assets/packs/k8s.LICENSE').readAsStringSync(),
        contains('Apache License'),
      );
      expect(
        File('$assets/packs/k8s.NOTICE').readAsStringSync(),
        contains('Copyright The Kubernetes'),
      );
    });
  });
}
