library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';

const String setPageBackgroundCommand = 'page.setBackground';

const String setPageGridCommand = 'page.setGrid';

const String setPageGridSizeCommand = 'page.setGridSize';

final class PageGridSizeArgument {
  const PageGridSizeArgument(this.size, {this.mergeKey});

  final double size;

  final String? mergeKey;
}

void ensurePageCommands(EditorController controller) {
  final r = controller.commands;
  void add(
    String id,
    Map<String, Object?>? Function(Object? arg) patchOf, {
    String? Function(Object? arg)? mergeKeyOf,
  }) {
    if (r[id] != null) return;
    r.register(
      Command(
        id: id,
        isEnabled: (c) => c.document.node(c.pageId) is PageNode,
        run: (c, arg) {
          final patch = patchOf(arg);
          if (patch == null) return;
          final page = c.document.node(c.pageId);
          if (page == null) return;
          final changed = patch.entries.any(
            (e) => !jsonEquals(page.props[e.key], e.value),
          );
          if (!changed) return;
          c.apply(
            [UpdateOp(c.pageId, patch)],
            label: 'Page settings',
            mergeKey: mergeKeyOf?.call(arg),
          );
        },
      ),
    );
  }

  add(setPageBackgroundCommand, (arg) {
    if (arg == null) return {K.bg: null};
    final color = ColorValue.fromJson(arg);
    return color == null ? null : {K.bg: color.toHex()};
  });
  add(setPageGridCommand, (arg) {
    for (final g in GridKind.values) {
      if (g.id == arg) return {K.grid: g.id};
    }
    return null;
  });
  add(
    setPageGridSizeCommand,
    (arg) {
      final size = switch (arg) {
        final num n => n.toDouble(),
        PageGridSizeArgument(:final size) => size,
        _ => null,
      };
      if (size == null || !size.isFinite || size <= 0) return null;
      return {K.gridSize: jsonNum(size)};
    },
    mergeKeyOf: (arg) => arg is PageGridSizeArgument ? arg.mergeKey : null,
  );
}
