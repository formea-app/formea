library;

import 'dart:io';
import 'dart:typed_data';

import 'package:yaml/yaml.dart';

import 'board_io_stencil.dart';

const String recipeFileName = 'pack.yaml';

const String lockFileName = 'ids.lock';

Object? yamlToPlain(Object? node) => switch (node) {
  YamlMap() => {
    for (final e in node.nodes.entries)
      '${e.key is YamlNode ? (e.key as YamlNode).value : e.key}': yamlToPlain(
        e.value,
      ),
  },
  YamlList() => [for (final n in node.nodes) yamlToPlain(n)],
  YamlScalar() => node.value,
  Map() => {for (final e in node.entries) '${e.key}': yamlToPlain(e.value)},
  List() => [for (final v in node) yamlToPlain(v)],
  _ => node,
};

StencilRecipe readRecipe(Directory dir) {
  final file = File('${dir.path}/$recipeFileName');
  if (!file.existsSync()) {
    throw FormatException('no $recipeFileName in ${dir.path}');
  }
  final Object? yaml;
  try {
    yaml = loadYaml(file.readAsStringSync());
  } on YamlException catch (e) {
    throw FormatException('${file.path}: ${e.message}');
  }
  return StencilRecipe.fromJson(yamlToPlain(yaml));
}

IdsLock readLock(Directory dir, String packId) {
  final file = File('${dir.path}/$lockFileName');
  if (!file.existsSync()) return IdsLock.empty(packId);
  final lock = IdsLock.decode(file.readAsStringSync());
  if (lock.pack != packId) {
    throw FormatException('${file.path} belongs to pack "${lock.pack}"');
  }
  return lock;
}

List<StencilSourceFile> readSources(String source) {
  final type = FileSystemEntity.typeSync(source);
  if (type == FileSystemEntityType.directory) {
    final root = Directory(source).absolute.path;
    final out = <StencilSourceFile>[];
    for (final e in Directory(root).listSync(recursive: true)) {
      if (e is! File) continue;
      final rel = e.path.substring(root.length + 1).replaceAll('\\', '/');
      if (!isStencilSourcePath(rel)) continue;
      out.add(StencilSourceFile(rel, e.readAsBytesSync()));
    }
    return out;
  }
  if (type == FileSystemEntityType.file) {
    final Uint8List bytes = File(source).readAsBytesSync();
    return readStencilZip(bytes);
  }
  throw FormatException('no such file or directory: $source');
}
