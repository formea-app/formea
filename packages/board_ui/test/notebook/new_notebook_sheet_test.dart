import 'package:board_core/board_core.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:board_ui/board_ui.dart';
import 'package:board_ui/src/notebook/notebook_pickers.dart'
    show paperTemplatesIn;
import 'package:board_ui/src/notebook/notebook_tiles.dart'
    show NotebookSwatchButton;
import 'package:board_view/board_view.dart';
import 'package:flutter/cupertino.dart' show CupertinoTextField;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'notebook_rig.dart';

Finder _tile(String id) => find.byKey(ValueKey('notebook:$id'));

void main() {
  late Future<NotebookSetup?> result;

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    NotebookSetup initial = const NotebookSetup(title: 'Notebook 1'),
    BoardDensity density = BoardDensity.touch,
  }) async {
    await pumpOpener(
      tester,
      (context) => result = showNewNotebookSheet(context, initial: initial),
      size: size,
      density: density,
    );
    await openSurface(tester);
  }

  Future<NotebookSetup?> create(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('notebook:create')));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('the name is pre-filled, selected, and typing replaces it', (
    tester,
  ) async {
    await open(tester, density: BoardDensity.mouse);
    expect(find.text('New notebook'), findsOneWidget);
    final field = tester.widget<CupertinoTextField>(
      find.descendant(
        of: find.byKey(const ValueKey('notebook:name')),
        matching: find.byType(CupertinoTextField),
      ),
    );
    expect(field.controller!.text, 'Notebook 1');
    expect(field.controller!.selection.start, 0);
    expect(field.controller!.selection.end, 'Notebook 1'.length);
    expect(field.focusNode?.hasFocus ?? true, isTrue);
    await tester.enterText(
      find.byKey(const ValueKey('notebook:name')),
      'Chemistry',
    );
    await tester.pump();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('notebook:preview:cover')),
        matching: find.text('Chemistry'),
      ),
      findsOneWidget,
    );
    expect((await create(tester))!.title, 'Chemistry');
  });

  testWidgets('under a finger the keyboard stays down until the name is '
      'tapped', (tester) async {
    await open(tester);
    final field = tester.widget<CupertinoTextField>(
      find.descendant(
        of: find.byKey(const ValueKey('notebook:name')),
        matching: find.byType(CupertinoTextField),
      ),
    );
    expect(field.autofocus, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('it opens on the paper tab, with the rulings in view', (
    tester,
  ) async {
    await open(tester);
    expect(find.byKey(const ValueKey('notebook:paper:dots')), findsOneWidget);
    expect(find.byKey(const ValueKey('notebook:cover:sunrise')), findsNothing);
  });

  for (final size in const [Size(320, 640), Size(375, 667), Size(390, 844)]) {
    for (final language in const ['en', 'es', 'de']) {
      testWidgets('the chosen paper and its name are above Create at '
          '${size.width.toInt()} × ${size.height.toInt()}, $language', (
        tester,
      ) async {
        await pumpOpener(
          tester,
          (context) => showNewNotebookSheet(
            context,
            initial: const NotebookSetup(title: 'Biology, second term'),
          ),
          size: size,
          locale: Locale(language),
        );
        await openSurface(tester);
        final paper = find.byKey(const ValueKey('notebook:paper:ruled.wide'));
        final create = find.byKey(const ValueKey('notebook:create'));
        expect(
          tester.getRect(paper).bottom,
          lessThanOrEqualTo(tester.getRect(create).top),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final size in const [Size(320, 568), Size(320, 640), Size(375, 667)]) {
    testWidgets('what is chosen comes out from under Create at '
        '${size.width.toInt()} × ${size.height.toInt()}', (tester) async {
      await open(tester, size: size);
      final create = tester.getRect(_tile('create'));
      final tabs = tester.getRect(_tile('tabs'));
      void inSight(String tile) {
        final r = tester.getRect(_tile(tile));
        expect(r.bottom, lessThanOrEqualTo(create.top), reason: tile);
        expect(r.top, greaterThanOrEqualTo(tabs.bottom), reason: tile);
      }

      inSight('paper:ruled.wide');
      final scroll = find.byKey(const ValueKey('notebook:scroll'));
      for (final group in PaperTemplates.groups.skip(1).take(2)) {
        final id = paperTemplatesIn(group).first.id;
        final tile = _tile('paper:$id');
        final position = tester
            .state<ScrollableState>(
              find
                  .descendant(of: scroll, matching: find.byType(Scrollable))
                  .first,
            )
            .position;
        while (position.pixels < position.maxScrollExtent &&
            (tile.evaluate().isEmpty ||
                tester.getRect(tile).top > create.top - 24)) {
          position.jumpTo(position.pixels + 4);
          await tester.pump();
        }
        await tester.tapAt(
          tester.getRect(tile).topCenter + const Offset(0, 14),
        );
        await tester.pumpAndSettle();
        inSight('paper:$id');
      }

      await tester.tap(find.text('Cover'));
      await tester.pumpAndSettle();
      inSight('cover:${const NotebookSetup(title: 'Notebook 1').cover}');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('cover tab: a design, a colour, and no cover', (tester) async {
    await open(tester);
    await tester.tap(find.text('Cover'));
    await tester.pumpAndSettle();
    await scrollAndTap(
      tester,
      find.byKey(const ValueKey('notebook:cover:sunrise')),
    );
    final colour = CoverDesigns.palette[4];
    await scrollAndTap(
      tester,
      find.byKey(ValueKey('notebook:coverColor:${colour.toHex()}')),
    );
    var setup = await create(tester);
    expect(setup!.cover, 'sunrise');
    expect(setup.coverColor, colour);

    await open(tester);
    await tester.tap(find.text('Cover'));
    await tester.pumpAndSettle();
    await scrollAndTap(tester, find.byKey(const ValueKey('notebook:noCover')));
    final swatch = tester.widget<NotebookSwatchButton>(
      find.byKey(ValueKey('notebook:coverColor:${colour.toHex()}')),
    );
    expect(swatch.onPressed, isNull);
    setup = await create(tester);
    expect(setup!.cover, isNull);
  });

  testWidgets('every cover design is offered with its name', (tester) async {
    await open(tester);
    await tester.tap(find.text('Cover'));
    await tester.pumpAndSettle();
    for (final d in CoverDesigns.all) {
      final tile = find.byKey(ValueKey('notebook:cover:${d.id}'));
      await tester.scrollUntilVisible(
        tile,
        120,
        scrollable: find
            .descendant(
              of: find.byKey(const ValueKey('notebook:scroll')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(
        find.descendant(of: tile, matching: find.byType(CoverView)),
        findsOneWidget,
      );
    }
  });

  testWidgets('paper tab: size, orientation, colour and ruling', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Paper'));
    await tester.pumpAndSettle();
    await scrollAndTap(
      tester,
      find.byKey(
        ValueKey('notebook:paperColor:${PaperColors.cream.color.toHex()}'),
      ),
    );
    await scrollAndTap(
      tester,
      find.byKey(const ValueKey('notebook:paper:music.staffTab')),
    );
    await scrollAndTap(tester, find.text('Letter'));
    await scrollAndTap(tester, find.text('Landscape'));
    final setup = await create(tester);
    expect(setup!.size.id, 'letter');
    expect(setup.landscape, isTrue);
    expect(setup.paperColor, PaperColors.cream.color);
    expect(setup.template, 'music.staffTab');
    expect(setup.pageProps[K.paperW], 792);
  });

  testWidgets('the preview shows the chosen sheet', (tester) async {
    await open(tester);
    await tester.tap(find.text('Paper'));
    await tester.pumpAndSettle();
    await scrollAndTap(tester, find.text('Landscape'));
    tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byKey(const ValueKey('notebook:scroll')),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    final sheet = tester.getSize(
      find.byKey(const ValueKey('notebook:preview:sheet')),
    );
    expect(sheet.width, greaterThan(sheet.height));
    final preview = tester.widget<PaperPreview>(
      find.descendant(
        of: find.byKey(const ValueKey('notebook:preview:sheet')),
        matching: find.byType(PaperPreview),
      ),
    );
    expect(preview.paperWidth, greaterThan(preview.paperHeight));
  });

  testWidgets('closing returns nothing', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(await result, isNull);
  });

  testWidgets('a centred panel on a tablet, creating from it', (tester) async {
    await open(tester, size: const Size(1024, 768));
    expect(find.byType(BoardSheet), findsNothing);
    final panel = tester.getRect(find.byType(NewNotebookSheet));
    expect(panel.center.dx, closeTo(512, 1));
    expect(panel.center.dy, closeTo(384, 1));
    await tester.tap(find.text('Cover'));
    await tester.pumpAndSettle();
    await scrollAndTap(
      tester,
      find.byKey(const ValueKey('notebook:cover:waves')),
    );
    expect((await create(tester))!.cover, 'waves');
  });
}
