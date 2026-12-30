library;

import 'dart:convert';
import 'dart:typed_data';

import 'svg_compilation.dart';
import 'svg_issue.dart';
import 'svg_tree.dart';

final class SvgCompileLimits {
  const SvgCompileLimits({
    this.maxBytes = 4 << 20,
    this.maxElements = 50000,
    this.maxLayers = 5000,
    this.maxUseDepth = 16,
  });

  final int maxBytes;

  final int maxElements;

  final int maxLayers;

  final int maxUseDepth;
}

final class SvgStencilCompiler {
  const SvgStencilCompiler({this.limits = const SvgCompileLimits()});

  final SvgCompileLimits limits;

  CompiledArt compileBytes(Uint8List bytes) {
    if (bytes.length > limits.maxBytes) {
      return _failed(SvgIssueKind.tooLarge, '${bytes.length} bytes');
    }
    return compile(utf8.decode(bytes, allowMalformed: true));
  }

  CompiledArt compile(String source) {
    if (source.length > limits.maxBytes) {
      return _failed(SvgIssueKind.tooLarge, '${source.length} characters');
    }
    final SvgElement root;
    try {
      root = parseSvgTree(source, maxElements: limits.maxElements);
    } on SvgTreeException catch (e) {
      final kind = e.message == 'too many elements'
          ? SvgIssueKind.tooLarge
          : SvgIssueKind.malformed;
      return _failed(kind, e.message);
    }
    try {
      return SvgCompilation(root, limits).run();
    } on SvgLayerLimitExceeded {
      return _failed(
        SvgIssueKind.tooLarge,
        'more than ${limits.maxLayers} layers',
      );
    } catch (e) {
      return _failed(SvgIssueKind.malformed, '$e');
    }
  }

  static CompiledArt _failed(SvgIssueKind kind, String detail) => CompiledArt(
    width: 0,
    height: 0,
    layers: const [],
    issues: [SvgIssue(kind, detail)],
  );
}
