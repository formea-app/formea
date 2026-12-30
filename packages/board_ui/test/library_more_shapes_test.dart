import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

final class _Filed extends ShapeDef {
  const _Filed(this.id, this.name, this.category);

  @override
  final String id;

  @override
  final String name;

  @override
  final String? category;

  @override
  String get library => 'vend';

  @override
  ShapeGeometry build(ShapeBuildContext context) => basicRect.build(context);
}

Widget _panel(
  EditorController c, {
  OpenLibraryManager? onMoreShapes,
  OpenLibraryManager? scope,
  Locale locale = const Locale('en'),
}) {
  Widget panel = Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: BoardMetrics.libraryWidth,
      height: 700,
      child: LibraryPanel(controller: c, onMoreShapes: onMoreShapes),
    ),
  );
  if (scope != null) panel = LibraryManagerScope(open: scope, child: panel);
  return host(panel, locale: locale);
}

void main() {
  final more = find.byKey(const ValueKey('library:more'));

  testWidgets('without a manager there is no More shapes entry', (
    tester,
  ) async {
    await tester.pumpWidget(_panel(makeController()));
    expect(more, findsNothing);
  });

  testWidgets('a callback gets the entry and runs on a click', (tester) async {
    BuildContext? opened;
    await tester.pumpWidget(
      _panel(makeController(), onMoreShapes: (context) => opened = context),
    );
    expect(find.text('More shapes…'), findsOneWidget);
    await tester.tap(more);
    await tester.pump();
    expect(opened, isNotNull);
  });

  testWidgets('the scope above gives every panel the entry, in Spanish too', (
    tester,
  ) async {
    var opened = 0;
    await tester.pumpWidget(
      _panel(
        makeController(),
        scope: (_) => opened++,
        locale: const Locale('es'),
      ),
    );
    expect(find.text('Más formas…'), findsOneWidget);
    await tester.tap(more);
    await tester.pump();
    expect(opened, 1);
  });

  testWidgets('a library with categories lists them as headings', (
    tester,
  ) async {
    final c = makeController(profile: BoardProfile.diagram);
    await tester.pumpWidget(_panel(c));
    final registry = c.shapes as MapShapeRegistry;
    registry.addLibrary(
      const ShapeLibrary(
        id: 'vend',
        name: 'Vendor',
        group: 'Cloud',
        shapes: [
          _Filed('vend.vm', 'Virtual machine', 'Compute'),
          _Filed('vend.fn', 'Function', 'Compute'),
          _Filed('vend.bucket', 'Bucket', 'Storage'),
        ],
      ),
    );
    await tester.pump();
    expect(find.text('Compute'), findsNothing);
    Future<void> scrollTo(Finder target) async {
      final list = find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first;
      for (var i = 0; i < 10 && target.evaluate().isEmpty; i++) {
        final position = tester.state<ScrollableState>(list).position;
        position.jumpTo(position.maxScrollExtent);
        await tester.pump();
      }
      await tester.ensureVisible(target);
      await tester.pump();
    }

    final header = find.descendant(
      of: find.byType(CustomScrollView),
      matching: find.text('Vendor'),
    );
    await scrollTo(header);
    await tester.tap(header);
    await tester.pump();
    await scrollTo(find.byKey(const ValueKey('vend.bucket')));
    final compute = tester.getTopLeft(find.text('Compute'));
    final storage = tester.getTopLeft(find.text('Storage'));
    expect(compute.dy, lessThan(storage.dy));
    final vm = tester.getTopLeft(find.byKey(const ValueKey('vend.vm')));
    final bucket = tester.getTopLeft(find.byKey(const ValueKey('vend.bucket')));
    expect(vm.dy, greaterThan(compute.dy));
    expect(bucket.dy, greaterThan(storage.dy));
  });

  test('group headings are localised; unknown groups keep their text', () {
    final es = l10nOf('es');
    expect(libraryGroupLabel(es, 'Cloud'), 'Nube');
    expect(libraryGroupLabel(es, 'Network'), 'Redes');
    expect(libraryGroupLabel(es, 'Robotics'), 'Robotics');
  });
}
