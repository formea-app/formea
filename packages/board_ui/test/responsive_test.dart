import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';
import 'support/overflow.dart';

typedef _Case = Widget Function(EditorController c);

final Map<String, _Case> _cases = {
  'dock with the pen row': (c) {
    c.setTool('pen');
    return ToolDock(controller: c);
  },
  'dock spanning the width': (c) => ToolDock(controller: c, spanWidth: true),
  'contextual bar on a shape': (c) {
    addRect(c);
    return ContextualBar(controller: c);
  },
  'contextual bar on a shape and a connector': (c) {
    addRect(c);
    final a = c.selection.single!;
    final b = c.insertConnector(
      const FreeEndpoint(Vec2(10, 10)),
      const FreeEndpoint(Vec2(200, 10)),
    );
    c.select([a, b]);
    return ContextualBar(controller: c);
  },
  'inspector, page': (c) => SizedBox(
    width: BoardMetrics.inspectorWidth,
    height: 700,
    child: InspectorPanel(controller: c),
  ),
  'inspector, shape': (c) {
    addRect(c);
    return SizedBox(
      width: BoardMetrics.inspectorWidth,
      height: 700,
      child: InspectorPanel(controller: c),
    );
  },
  'library panel': (c) => SizedBox(
    width: BoardMetrics.libraryWidth,
    height: 700,
    child: LibraryPanel(controller: c),
  ),
  'shapes popover': (c) => ShapesPopover(controller: c),
  'zoom pill': (c) => ZoomPill(controller: c),
  'view toggles': (c) => ViewToggles(controller: c),
};

void main() {
  for (final width in const [360.0, 800.0, 1400.0]) {
    for (final locale in testLocales) {
      for (final brightness in Brightness.values) {
        for (final entry in _cases.entries) {
          testWidgets(
            '${entry.key}: ${width.toInt()} px, ${locale.languageCode}, '
            '${brightness.name}',
            (tester) async {
              setSurface(tester, Size(width, 800));
              final c = makeController(profile: BoardProfile.diagram);
              await tester.pumpWidget(
                hostCentered(
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: width - 16),
                    child: entry.value(c),
                  ),
                  locale: locale,
                  brightness: brightness,
                ),
              );
              await tester.pump();
              expect(tester.takeException(), isNull);
              expect(overflowingFlexes(tester), isEmpty);
            },
          );
        }
      }
    }
  }
}
