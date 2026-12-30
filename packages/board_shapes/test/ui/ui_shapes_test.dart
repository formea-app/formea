library;

import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:test/test.dart';

const List<String> uiIds = [
  'ui.phone',
  'ui.browser',
  'ui.card',
  'ui.modal',
  'ui.button',
  'ui.textField',
  'ui.dropdown',
  'ui.checkbox',
  'ui.radio',
  'ui.toggle',
  'ui.slider',
  'ui.image',
  'ui.icon',
  'ui.navBar',
  'ui.tabBar',
  'ui.listItem',
];

ShapeDef _d(String id) => uiShapes.firstWhere((d) => d.id == id);

void main() {
  test('the library lists exactly the frozen ids, in order', () {
    expect(uiShapes.map((d) => d.id).toList(), uiIds);
    expect(StandardShapes.ui.shapes, same(uiShapes));
    expect(StandardShapes.ui.group, 'Design');
  });

  test('frames are containers; controls are not', () {
    for (final d in uiShapes) {
      final frame = const [
        'ui.phone',
        'ui.browser',
        'ui.card',
        'ui.modal',
      ].contains(d.id);
      expect(d.isContainer, frame, reason: d.id);
    }
    expect(_d('ui.button').styleRole, StyleRole.surface);
    expect(_d('ui.textField').styleRole, StyleRole.outline);
  });

  test('a checkbox keeps its box at 16 units whatever the row', () {
    final d = _d('ui.checkbox');
    Rect2 box(double w, double h) =>
        d.build(ShapeBuildContext(w, h)).details.first.path.bounds;
    expect(box(150, 28).width, closeTo(16, 1e-6));
    expect(box(600, 80).width, closeTo(16, 1e-6));
    expect(box(600, 80).height, closeTo(16, 1e-6));
    final g = d.build(const ShapeBuildContext(150, 28));
    expect(g.textBox.left, greaterThan(box(150, 28).right));
  });

  test('the slider knob follows value and stays inside the track', () {
    final d = _d('ui.slider');
    double knobX(double v) {
      final g = d.build(
        ShapeBuildContext(200, 24, d.resolveParams({'value': v})),
      );
      return g.details.last.path.bounds.center.x;
    }

    expect(knobX(0.5), closeTo(100, 1e-6));
    expect(knobX(0), closeTo(8, 1e-6));
    expect(knobX(1), closeTo(192, 1e-6));
  });
}
