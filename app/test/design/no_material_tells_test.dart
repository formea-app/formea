import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const String _source =
    '../packages/board_ui/test/design/no_material_tells_test.dart';

const Map<String, Set<String>> _allowed = {
  'lib/platform/file_dialogs.dart': {r'\.toUpperCase\(\)'},
  'lib/ai/ai_shape.dart': {r'\.toUpperCase\(\)'},
  'lib/plan/my_account.dart': {r'\.toUpperCase\(\)'},
  'lib/plan/plus_pill.dart': {r'\bBoxShadow\('},
  'lib/shell/workspace_ai.dart': {r'\bBoxShadow\('},
};

Map<String, List<String>> _tells() {
  final text = File(_source).readAsStringSync();
  final start = text.indexOf('const Map<String, List<String>> _tells = {');
  final end = text.indexOf('\n};', start);
  if (start < 0 || end < 0) throw StateError('no list of tells in $_source');
  final body = text.substring(start, end);
  final tells = <String, List<String>>{};
  String? current;
  final name = RegExp(r"^\s*'([^']+)':\s*\[");
  final pattern = RegExp(r"r'([^']*)'");
  for (final line in body.split('\n')) {
    final n = name.firstMatch(line);
    if (n != null) {
      current = n.group(1);
      tells[current!] = [];
    }
    if (current == null) continue;
    for (final p in pattern.allMatches(line)) {
      tells[current]!.add(p.group(1)!);
    }
  }
  return tells;
}

final RegExp _comment = RegExp(r'''(?<![:"'])//.*$''');

List<String> _scan(File file, String path, Map<String, List<String>> tells) {
  final hits = <String>[];
  final lines = file.readAsLinesSync();
  final allowed = _allowed[path] ?? const <String>{};
  for (var i = 0; i < lines.length; i++) {
    final code = lines[i].replaceAll(_comment, '');
    for (final entry in tells.entries) {
      for (final pattern in entry.value) {
        if (allowed.contains(pattern)) continue;
        if (RegExp(pattern).hasMatch(code)) {
          hits.add('$path:${i + 1}: ${entry.key} (${lines[i].trim()})');
        }
      }
    }
  }
  return hits;
}

void main() {
  final files =
      Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) => !f.path.contains('/generated/'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  test('the sources and the list of tells are found', () {
    expect(files.map((f) => f.path), contains('lib/home/home_page.dart'));
    final tells = _tells();
    expect(tells.keys, contains('Material buttons'));
    expect(tells['Material buttons'], contains(r'\bFilledButton\b'));
    expect(tells.values.expand((p) => p).length, greaterThan(60));
  });

  test('no Material tell anywhere in lib/', () {
    final tells = _tells();
    final hits = <String>[
      for (final f in files) ..._scan(f, f.path.replaceAll(r'\', '/'), tells),
    ];
    expect(hits, isEmpty, reason: hits.join('\n'));
  });

  test('an allowance is still needed', () {
    final tells = _tells();
    for (final MapEntry(key: path, value: patterns) in _allowed.entries) {
      final code = File(path).readAsStringSync();
      for (final p in patterns) {
        expect(
          tells.values.expand((list) => list),
          contains(p),
          reason: '$p is not a tell',
        );
        expect(RegExp(p).hasMatch(code), isTrue, reason: '$path: $p');
      }
    }
  });
}
