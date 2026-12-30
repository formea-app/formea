import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

Widget _layer(EditorController c) => host(
  SizedBox(
    width: 1000,
    height: 800,
    child: Stack(
      children: [Positioned.fill(child: ContextualBarLayer(controller: c))],
    ),
  ),
);

ShapeNode _shape(EditorController c, NodeId id) =>
    c.document.node(id)! as ShapeNode;

void main() {
  testWidgets('appears with a selection and follows it', (tester) async {
    setSurface(tester, const Size(1000, 800));
    final c = makeController();
    await tester.pumpWidget(_layer(c));
    expect(find.byType(ContextualBar), findsNothing);

    final id = addRect(c, center: const Vec2(300, 400));
    await tester.pump();
    expect(find.byType(ContextualBar), findsOneWidget);
    final before = tester.getRect(find.byType(ContextualBar));
    final frame = c.scene.frameOf(id);
    expect(before.bottom, lessThanOrEqualTo(frame.top));
    expect(before.center.dx, closeTo(frame.left + frame.width / 2, 1));

    c.moveSelectionBy(const Vec2(200, 0));
    await tester.pump();
    final after = tester.getRect(find.byType(ContextualBar));
    expect(after.center.dx - before.center.dx, closeTo(200, 1));

    c.clearSelection();
    await tester.pump();
    expect(find.byType(ContextualBar), findsNothing);
  });

  testWidgets('hides while a drawing tool is armed', (tester) async {
    setSurface(tester, const Size(1000, 800));
    final c = makeController();
    await tester.pumpWidget(_layer(c));
    addRect(c);
    await tester.pump();
    expect(find.byType(ContextualBar), findsOneWidget);

    c.run('tool.pen');
    await tester.pump();
    expect(c.selection.isEmpty, isFalse);
    expect(find.byType(ContextualBar), findsNothing);

    c.run('tool.select');
    await tester.pump();
    expect(find.byType(ContextualBar), findsOneWidget);
  });

  testWidgets('a shape shows fill, line and text; a connector no fill', (
    tester,
  ) async {
    setSurface(tester, const Size(1000, 800));
    final c = makeController();
    await tester.pumpWidget(_layer(c));
    addRect(c);
    await tester.pump();
    expect(find.byType(FillButton), findsOneWidget);
    expect(find.byType(StrokeButton), findsOneWidget);
    expect(find.byType(TextColorButton), findsOneWidget);
    expect(find.byType(RouteButton), findsNothing);

    c.insertConnector(
      const FreeEndpoint(Vec2(100, 600)),
      const FreeEndpoint(Vec2(500, 600)),
    );
    await tester.pump();
    expect(c.document.node(c.selection.single!), isA<ConnectorNode>());
    expect(find.byType(RouteButton), findsOneWidget);
    expect(find.byType(MarkerButton), findsNWidgets(2));
    expect(find.byType(FillButton), findsNothing);
  });

  testWidgets('choosing a fill is one undo step', (tester) async {
    setSurface(tester, const Size(1000, 800));
    final c = makeController();
    await tester.pumpWidget(_layer(c));
    final id = addRect(c);
    await tester.pump();
    final original = _shape(c, id).fill;

    await tester.tap(find.byType(FillButton));
    await tester.pumpAndSettle();
    final color = c.profile.style.shapePalette.firstWhere(
      (p) => SolidFill(p) != original,
    );
    await tester.tap(find.byTooltip('Colour ${color.toHex()}').first);
    await tester.pump();
    expect(_shape(c, id).fill, SolidFill(color));

    c.undo();
    await tester.pump();
    expect(_shape(c, id).fill, original);
    expect(c.document.node(id), isNotNull, reason: 'only the fill undone');
  });

  testWidgets('scrubbing the line width is one undo step', (tester) async {
    setSurface(tester, const Size(1000, 800));
    final c = makeController();
    await tester.pumpWidget(_layer(c));
    final id = addRect(c);
    await tester.pump();
    final original = _shape(c, id).stroke.width;

    await tester.tap(find.byType(StrokeButton));
    await tester.pumpAndSettle();
    final slider = find.byType(ScrubSlider);
    expect(slider, findsOneWidget);
    final gesture = await tester.startGesture(tester.getCenter(slider));
    for (var i = 0; i < 8; i++) {
      await gesture.moveBy(const Offset(8, 0));
      await tester.pump();
    }
    await gesture.up();
    await tester.pump();
    expect(_shape(c, id).stroke.width, isNot(original));

    c.undo();
    await tester.pump();
    expect(_shape(c, id).stroke.width, original);
    expect(c.document.node(id), isNotNull);
  });

  testWidgets('scrubbing the font size is one undo step', (tester) async {
    setSurface(tester, const Size(1000, 800));
    final c = makeController();
    await tester.pumpWidget(_layer(c));
    final id = addRect(c);
    await tester.pump();
    final original = _shape(c, id).textStyle.fontSize;

    final handle = find.descendant(
      of: find.byType(NumberField),
      matching: find.byType(Icon),
    );
    final gesture = await tester.startGesture(tester.getCenter(handle));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(4, 0));
      await tester.pump();
    }
    await gesture.up();
    await tester.pump();
    expect(_shape(c, id).textStyle.fontSize, greaterThan(original));

    c.undo();
    await tester.pump();
    expect(_shape(c, id).textStyle.fontSize, original);
    expect(c.document.node(id), isNotNull);
  });

  testWidgets('bold toggles through its command', (tester) async {
    setSurface(tester, const Size(1000, 800));
    final c = makeController();
    await tester.pumpWidget(_layer(c));
    final id = addRect(c);
    await tester.pump();
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is ChromeButton && w.icon == CommandUi.icon('format.bold'),
      ),
    );
    await tester.pump();
    expect(_shape(c, id).textStyle.bold, isTrue);
  });

  group('an icon whose library is not installed', () {
    final button = find.byKey(const ValueKey('bar:addIcons'));
    late List<String> added;

    Future<EditorController> pump(
      WidgetTester tester, {
      bool scope = true,
      BoardDensity? density,
      Size size = const Size(1000, 800),
      Locale locale = const Locale('en'),
    }) async {
      setSurface(tester, size);
      added = [];
      final c = makeController()..viewportSize = Vec2(size.width, size.height);
      Widget bar = SizedBox.fromSize(
        size: size,
        child: Stack(
          children: [
            Positioned.fill(
              child: ContextualBarLayer(
                controller: c,
                compact: size.width < 700,
              ),
            ),
          ],
        ),
      );
      if (density != null) {
        bar = BoardDensityScope(initial: density, child: bar);
      }
      if (scope) {
        bar = LibraryManagerScope(
          open: (_) {},
          missing: MissingLibraries(
            nameOf: (id) async => id == 'aws' ? 'AWS' : null,
            add: (_, id) => added.add(id),
          ),
          child: bar,
        );
      }
      await tester.pumpWidget(host(bar, locale: locale));
      return c;
    }

    Future<void> select(
      WidgetTester tester,
      EditorController c,
      List<String> ids,
    ) async {
      final nodes = [
        for (final (i, id) in ids.indexed)
          c.insertShape(id, center: Vec2(150 + 90.0 * i, 400)),
      ];
      c.select(nodes);
      await tester.pump();
      await tester.pump();
    }

    testWidgets('offers to add it, first in the bar', (tester) async {
      final c = await pump(tester);
      await select(tester, c, ['aws.lambda']);
      expect(find.text('Add AWS icons'), findsOneWidget);
      expect(
        tester.getRect(button).left,
        lessThan(tester.getRect(find.byType(FillButton)).left),
      );
      await tester.tap(button);
      expect(added, ['aws']);
    });

    testWidgets('also among shapes that are here, and in Spanish', (
      tester,
    ) async {
      final c = await pump(tester, locale: const Locale('es'));
      await select(tester, c, ['basic.rect', 'aws.ec2']);
      expect(find.text('Agregar iconos de AWS'), findsOneWidget);
    });

    testWidgets('goes when the library arrives', (tester) async {
      final c = await pump(tester);
      await select(tester, c, ['aws.lambda']);
      expect(button, findsOneWidget);
      (c.shapes as MapShapeRegistry).addLibrary(
        ShapeLibrary(
          id: 'aws',
          name: 'AWS',
          shapes: [missingIcon('aws.lambda')!],
        ),
      );
      await tester.pump();
      expect(button, findsNothing);
    });

    testWidgets('nothing for what cannot be added', (tester) async {
      final c = await pump(tester);
      await select(tester, c, ['vendor.thing']);
      expect(button, findsNothing);
      await select(tester, c, ['flow.future']);
      expect(button, findsNothing);
      await select(tester, c, ['basic.rect']);
      expect(button, findsNothing);
    });

    testWidgets('nothing without a host that can add libraries', (
      tester,
    ) async {
      final c = await pump(tester, scope: false);
      await select(tester, c, ['aws.lambda']);
      expect(find.byType(ContextualBar), findsOneWidget);
      expect(button, findsNothing);
    });

    testWidgets('on a phone a plus and the name, said in full', (tester) async {
      final c = await pump(
        tester,
        density: BoardDensity.touch,
        size: const Size(390, 800),
      );
      await select(tester, c, ['aws.lambda']);
      expect(find.text('Add AWS icons'), findsNothing);
      expect(
        find.descendant(of: button, matching: find.text('AWS')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Add AWS icons'), findsOneWidget);
    });

    for (final width in [320.0, 360.0, 390.0]) {
      testWidgets('is whole and a full target on a $width px phone', (
        tester,
      ) async {
        final c = await pump(
          tester,
          size: Size(width, 700),
          density: BoardDensity.touch,
        );
        await select(tester, c, ['aws.lambda']);
        final r = tester.getRect(button);
        expect(r.left, greaterThanOrEqualTo(0));
        expect(r.right, lessThanOrEqualTo(width - 52));
        expect(tester.getSize(button).height, greaterThanOrEqualTo(44));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
