library;

import 'dart:io';

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

String _n(double v) => v.toStringAsFixed(2);

String _rect(Rect2 r) =>
    '${_n(r.left)} ${_n(r.top)} ${_n(r.right)} ${_n(r.bottom)}';

String _snapshot() {
  final out = StringBuffer();
  for (final def in StandardShapes.registry().shapes) {
    final w = def.defaultWidth, h = def.defaultHeight;
    final g = def.build(ShapeBuildContext(w, h, def.resolveParams(const {})));
    out
      ..writeln('# ${def.id} ${_n(w)}x${_n(h)}')
      ..writeln('outline ${g.outlinePaint.name}: ${g.outline.toSvg()}')
      ..writeln('text: ${_rect(g.textBox)}');
    for (final d in g.details) {
      out.writeln('detail ${d.paint.name}: ${d.path.toSvg()}');
    }
    out.writeln(
      'ports: ${[for (final p in g.ports) '${p.id}(${_n(p.u)},${_n(p.v)})'].join(' ')}',
    );
    out.writeln();
  }
  return out.toString();
}

void main() {
  test('default geometry matches the golden snapshot', () {
    final file = File('test/goldens/shapes.txt');
    final actual = _snapshot();
    final update = Platform.environment['UPDATE_GOLDENS'] != null;
    if (update || !file.existsSync()) {
      file
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(actual);
      return;
    }
    final expected = file.readAsStringSync();
    if (expected == actual) return;
    final a = actual.split('\n\n'), e = expected.split('\n\n');
    for (var i = 0; i < a.length || i < e.length; i++) {
      final x = i < a.length ? a[i] : '<missing>';
      final y = i < e.length ? e[i] : '<missing>';
      if (x != y) {
        fail(
          'Snapshot differs; rerun with UPDATE_GOLDENS=1 if intended.\n'
          'expected:\n$y\nactual:\n$x',
        );
      }
    }
  });
}
