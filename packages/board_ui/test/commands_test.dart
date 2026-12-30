import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  group('formatChord', () {
    test('Apple platforms use the modifier symbols', () {
      final l = l10nOf('en');
      expect(
        CommandUi.formatChord(
          'primary+shift+z',
          l,
          platform: TargetPlatform.macOS,
        ),
        '⇧⌘Z',
      );
    });

    test('other platforms spell the modifiers in the app language', () {
      expect(
        CommandUi.formatChord(
          'primary+shift+z',
          l10nOf('en'),
          platform: TargetPlatform.windows,
        ),
        'Ctrl+Shift+Z',
      );
      final es = CommandUi.formatChord(
        'Delete',
        l10nOf('es'),
        platform: TargetPlatform.linux,
      );
      expect(es, l10nOf('es').keyDelete);
      expect(es, isNot('Delete'));
    });

    test('the tooltip of a bound command carries its chord', () {
      final c = makeController();
      final tip = CommandUi.tooltip(
        c,
        'edit.undo',
        l10nOf('en'),
        platform: TargetPlatform.windows,
      );
      expect(tip, '${CommandUi.label(l10nOf('en'), 'edit.undo')} (Ctrl+Z)');
    });

    test('an argument picks the matching binding', () {
      final c = makeController();
      expect(CommandUi.chordOf(c, 'tool.shape', argument: 'note.sticky'), 's');
      expect(CommandUi.chordOf(c, 'tool.shape', argument: 'basic.rect'), 'r');
    });
  });

  group('page commands', () {
    test('are registered once and each is one undo step', () {
      final c = makeController();
      ensurePageCommands(c);
      ensurePageCommands(c);
      PageNode page() => c.document.node(c.pageId)! as PageNode;

      c.run(setPageGridCommand, 'lines');
      expect(page().grid, GridKind.lines);
      c.run(setPageBackgroundCommand, '#FFF8E1');
      expect(page().background, ColorValue.fromJson('#FFF8E1'));
      c.run(setPageBackgroundCommand);
      expect(page().background, isNull);

      c.run(
        setPageGridSizeCommand,
        const PageGridSizeArgument(30, mergeKey: 'k'),
      );
      c.run(
        setPageGridSizeCommand,
        const PageGridSizeArgument(40, mergeKey: 'k'),
      );
      expect(page().gridSize, 40);
      c.undo();
      expect(page().gridSize, 20, reason: 'the scrub is one step');
      c.undo();
      expect(page().background, ColorValue.fromJson('#FFF8E1'));
    });

    test('ignore invalid arguments', () {
      final c = makeController();
      ensurePageCommands(c);
      final before = c.history.undoLabel;
      c.run(setPageGridSizeCommand, -4);
      c.run(setPageGridCommand, 'hexagons');
      expect(c.history.undoLabel, before);
    });
  });

  test('the context menu offers node commands on a node, canvas commands '
      'elsewhere', () {
    const onNode = ContextMenuRequest(
      screenPosition: Vec2(10, 10),
      pagePosition: Vec2(10, 10),
      target: NodeId('e1'),
    );
    const onCanvas = ContextMenuRequest(
      screenPosition: Vec2(10, 10),
      pagePosition: Vec2(10, 10),
    );
    expect(contextMenuIds(onNode), contains('edit.delete'));
    expect(contextMenuIds(onCanvas), isNot(contains('edit.delete')));
    expect(contextMenuIds(onCanvas), contains('edit.paste'));
  });

  testWidgets('a command menu shows labels and shortcuts, disables what '
      'cannot run, and closes before running', (tester) async {
    final c = makeController();
    final id = addRect(c);
    final events = <String>[];
    await tester.pumpWidget(
      hostCentered(
        CommandMenu(
          controller: c,
          ids: const [null, 'edit.duplicate', null, null, 'edit.paste', null],
          onDone: () => events.add('done'),
        ),
      ),
    );
    final l = l10nOf('en');
    expect(find.text(CommandUi.label(l, 'edit.duplicate')), findsOneWidget);
    expect(find.byType(CommandMenuItem), findsNWidgets(2));
    await tester.tap(find.text(CommandUi.label(l, 'edit.duplicate')));
    await tester.pump();
    expect(events, ['done']);
    expect(c.selection.single, isNot(id));
  });
}
