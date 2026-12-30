import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

Widget _panel(EditorController c, {Locale locale = const Locale('en')}) => host(
  Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: BoardMetrics.libraryWidth,
      height: 700,
      child: LibraryPanel(controller: c),
    ),
  ),
  locale: locale,
);

Set<String> _ids(Iterable<ShapeSearchHit> hits) => {
  for (final h in hits) h.def.id,
};

Iterable<ShapeTile> _named(WidgetTester tester) => tester
    .widgetList<ShapeTile>(find.byType(ShapeTile))
    .where((tile) => tile.showName);

void main() {
  group('names under the shapes', () {
    Future<void> open(
      WidgetTester tester, {
      required double width,
      BoardDensity density = BoardDensity.touch,
      Locale locale = const Locale('es'),
    }) async {
      setSurface(tester, Size(width, 1200));
      final c = makeController(profile: BoardProfile.diagram);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        host(
          BoardDensityScope(
            initial: density,
            child: ShapeLibraryView(controller: c),
          ),
          locale: locale,
        ),
      );
      await tester.pump();
    }

    for (final width in const [320.0, 390.0]) {
      testWidgets('a phone of ${width.toInt()} px writes them', (tester) async {
        await open(tester, width: width);
        expect(_named(tester), isNotEmpty);
        expect(tester.takeException(), isNull);
        double size(String name) =>
            tester.widget<Text>(find.text(name)).style!.fontSize!;
        expect(size('Almacenamiento interno'), lessThan(size('Datos')));
        expect(
          size('Almacenamiento interno'),
          greaterThan(size('Datos') * 0.74),
        );
      });
    }

    testWidgets('the side panel and a mouse go without', (tester) async {
      await open(tester, width: BoardMetrics.libraryWidth);
      expect(_named(tester), isEmpty);
      await tester.pumpWidget(const SizedBox());
      await open(tester, width: 390, density: BoardDensity.mouse);
      expect(_named(tester), isEmpty);
    });
  });

  group('ShapeSearchIndex', () {
    final libs = StandardShapes.libraries;

    test('finds by English name', () {
      final hits = ShapeSearchIndex(libs, l10nOf('en')).search('database');
      expect(
        _ids(hits),
        containsAll(['flow.database', 'net.database', 'c4.database']),
      );
    });

    test('finds by Spanish name, accents optional', () {
      final index = ShapeSearchIndex(libs, l10nOf('es'));
      expect(
        _ids(index.search('base de datos')),
        containsAll(['flow.database', 'net.database', 'c4.database']),
      );
      expect(_ids(index.search('rectangulo')), contains('basic.rect'));
      expect(_ids(index.search('Cilindro')), contains('basic.cylinder'));
    });

    test('the words of other Spanish-speaking countries are found too', () {
      final index = ShapeSearchIndex(libs, l10nOf('es'));
      expect(_ids(index.search('bocadillo')), contains('basic.callout'));
      expect(_ids(index.search('portatil')), contains('net.laptop'));
      expect(_ids(index.search('cortafuegos')), contains('net.firewall'));
      expect(_ids(index.search('conmutador')), contains('net.switch'));
    });

    test('English keywords still work in Spanish', () {
      final index = ShapeSearchIndex(libs, l10nOf('es'));
      expect(_ids(index.search('database')), contains('flow.database'));
    });

    test('ranks names that start with the query first', () {
      final hits = ShapeSearchIndex(libs, l10nOf('en')).search('rect');
      expect(hits.first.def.id, startsWith('basic.rect'));
    });
  });

  testWidgets('typing in the panel filters the tiles', (tester) async {
    for (final (locale, query) in [
      ('en', 'database'),
      ('es', 'base de datos'),
    ]) {
      final c = makeController(profile: BoardProfile.diagram);
      await tester.pumpWidget(_panel(c, locale: Locale(locale)));
      await tester.enterText(find.byType(EditableText), query);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('flow.database')), findsOneWidget);
      expect(find.byKey(const ValueKey('flow.process')), findsNothing);

      await tester.enterText(find.byType(EditableText), 'zzzz-nothing');
      await tester.pumpAndSettle();
      expect(find.byType(ShapeTile), findsNothing);
      expect(find.textContaining('zzzz-nothing'), findsWidgets);
    }
  });

  testWidgets('the profile libraries come first and expanded', (tester) async {
    final c = makeController(profile: BoardProfile.diagram);
    await tester.pumpWidget(_panel(c));
    final first = StandardShapes.libraries
        .firstWhere((l) => l.id == 'flow')
        .shapes
        .first;
    expect(find.byKey(ValueKey(first.id)), findsOneWidget);
  });

  testWidgets('a capsule narrows the list to one library, open; All brings '
      'every library back', (tester) async {
    final c = makeController(profile: BoardProfile.diagram);
    await tester.pumpWidget(_panel(c));
    final er = StandardShapes.libraries.firstWhere((l) => l.id == 'er');
    final flowFirst = StandardShapes.libraries
        .firstWhere((l) => l.id == 'flow')
        .shapes
        .first;
    expect(find.byKey(ValueKey(er.shapes.first.id)), findsNothing);

    final capsule = find.byKey(const ValueKey('library:filter:er'));
    await tester.ensureVisible(capsule);
    await tester.tap(capsule);
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey(er.shapes.first.id)), findsOneWidget);
    expect(find.byKey(ValueKey(flowFirst.id)), findsNothing);
    final all = find.byKey(const ValueKey('library:filter:all'));

    await tester.ensureVisible(all);
    await tester.tap(all);
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey(flowFirst.id)), findsOneWidget);
    expect(find.byKey(ValueKey(er.shapes.first.id)), findsNothing);
  });

  testWidgets('a click puts the shape on the page; the next one goes '
      'beside it', (tester) async {
    final c = makeController();
    await tester.pumpWidget(_panel(c));
    final tile = find.byKey(const ValueKey('basic.rect'));
    await tester.tap(tile);
    await tester.pump();
    final first = c.selection.single!;
    expect((c.document.node(first)! as ShapeNode).shape, 'basic.rect');
    expect(c.toolId, 'select');

    await tester.tap(tile);
    await tester.pump();
    final second = c.selection.single!;
    expect(second, isNot(first));
    final a = c.scene.boundsOf(first), b = c.scene.boundsOf(second);
    expect(b.overlaps(a), isFalse);
    expect(b.left, greaterThan(a.right));
  });

  testWidgets('Enter on a focused tile inserts the shape', (tester) async {
    final c = makeController();
    await tester.pumpWidget(_panel(c));
    final thumb = find.descendant(
      of: find.byKey(const ValueKey('basic.ellipse')),
      matching: find.byType(ShapeThumbnail),
    );
    Focus.of(tester.element(thumb)).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    final id = c.selection.single;
    expect(id, isNotNull);
    expect((c.document.node(id!)! as ShapeNode).shape, 'basic.ellipse');
  });

  testWidgets('thumbnails are painted lazily and once', (tester) async {
    final cache = ShapeThumbnailCache.shared..clear();
    final before = cache.recorded;
    final c = makeController(profile: BoardProfile.diagram);
    await tester.pumpWidget(_panel(c));
    final firstPaint = cache.recorded - before;
    expect(firstPaint, greaterThan(0));
    final total = StandardShapes.libraries.fold<int>(
      0,
      (n, l) => n + l.shapes.length,
    );
    expect(firstPaint, lessThan(total), reason: 'only visible tiles paint');

    c.setTool('pen');
    await tester.pump();
    c.setTool('select');
    await tester.pump();
    expect(cache.recorded - before, firstPaint);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(cache.recorded - before, greaterThan(firstPaint));
  });
}
