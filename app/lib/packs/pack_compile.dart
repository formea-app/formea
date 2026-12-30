library;

import 'package:board_io/board_io.dart';
import 'package:flutter/foundation.dart';

final class PackSourceZip {
  const PackSourceZip(this.name, this.bytes);

  final String name;

  final Uint8List bytes;
}

final class PackCompileRequest {
  const PackCompileRequest({
    required this.recipe,
    required this.zips,
    this.lock,
    this.previous,
  });

  final String recipe;

  final List<PackSourceZip> zips;

  final String? lock;

  final Uint8List? previous;
}

final class PackCompileResult {
  const PackCompileResult({
    required this.icons,
    this.pack,
    this.lock,
    this.release,
    this.unreadableZip,
    this.report = '',
  });

  final int icons;

  final Uint8List? pack;

  final String? lock;

  final String? release;

  final String? unreadableZip;

  final String report;
}

typedef PackCompiler =
    Future<PackCompileResult> Function(PackCompileRequest request);

Future<PackCompileResult> compilePackOffThread(PackCompileRequest request) =>
    compute(compilePack, request, debugLabel: 'stencil pack build');

PackCompileResult compilePack(PackCompileRequest request) {
  final bundle = StencilRecipeBundle.decode(request.recipe);
  final recipe = bundle.recipe;
  var lock = bundle.lock;
  final saved = request.lock;
  if (saved != null) {
    try {
      final own = IdsLock.decode(saved);
      if (own.pack == recipe.id) lock = own;
    } on FormatException {}
  }
  final files = <StencilSourceFile>[];
  for (final zip in request.zips) {
    try {
      files.addAll(readStencilZip(zip.bytes));
    } on StencilSourceException {
      return PackCompileResult(icons: 0, unreadableZip: zip.name);
    }
  }
  PackDocument? previous;
  final old = request.previous;
  if (old != null) {
    try {
      final doc = PackDocument.decode(old);
      if (doc.id == recipe.id) previous = doc;
    } on FormatException {}
  }
  final build = const StencilPackBuilder().build(
    recipe: recipe,
    files: files,
    lock: lock,
    previous: previous,
  );
  final icons = build.report.icons;
  return PackCompileResult(
    icons: icons,
    pack: icons == 0 ? null : build.pack.encode(),
    lock: icons == 0 ? null : build.lock.encode(),
    release: build.report.release,
    report: build.report.toText(),
  );
}
