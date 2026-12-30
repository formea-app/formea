library;

import 'package:board_core/board_core.dart';

typedef NodeListMigration = List<Json> Function(List<Json> nodes);

final class FormatMigrations {
  const FormatMigrations(this.steps);

  static const FormatMigrations standard = FormatMigrations(
    <int, NodeListMigration>{},
  );

  final Map<int, NodeListMigration> steps;

  bool canMigrate(int from, int to) {
    for (var v = from; v < to; v++) {
      if (!steps.containsKey(v)) return false;
    }
    return true;
  }

  List<Json> run(List<Json> nodes, {required int from, required int to}) {
    var current = nodes;
    for (var v = from; v < to; v++) {
      final step = steps[v];
      if (step == null) {
        throw StateError('no migration from format version $v');
      }
      current = step(current);
    }
    return current;
  }
}

List<Json> mapNodeObjects(
  List<Json> nodes,
  Json? Function(Json node) rewrite,
) => [for (final n in nodes) ?rewrite(n)];
