import 'package:board_app/shell/command_ids.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

const _flow = '''
flowchart LR
  A[Start] --> B{Ready?}
  B -->|Yes| C[Done]
  B -. No .-> A
''';

void main() {
  for (final language in testLanguages) {
    for (final width in testWidths) {
      testWidgets('typed text becomes shapes in one undo step, with no '
          'cloud, plan or account ($language, $width)', (tester) async {
        final shell = await pumpApp(
          tester,
          await memoryServices(),
          width: width,
          language: language,
        );
        final s = shell.newDocument(profile: BoardProfile.diagram);
        await frames(tester);
        expect(shell.offersAi, isFalse);
        expect(shell.canInsertMermaid(s), isTrue);
        final before = s.document.nodeCount;

        s.controller.run(ShellCommand.insertMermaid);
        await frames(tester, 12);
        expect(_key('mermaid:text'), findsOneWidget);
        expect(_key('mermaid:ready'), findsNothing);
        expect(_key('mermaid:problem'), findsNothing);

        await tester.enterText(_key('mermaid:text'), _flow);
        await frames(tester);
        expect(_key('mermaid:ready'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(_key('mermaid:insert'));
        await frames(tester, 12);
        expect(_key('mermaid:text'), findsNothing);
        expect(s.document.nodeCount, greaterThanOrEqualTo(before + 6));
        expect(s.controller.selection, hasLength(6));

        s.controller.undo();
        expect(s.controller.selection, isEmpty);
        expect(
          s.document.allNodes.whereType<ShapeNode>(),
          isEmpty,
          reason: 'one Undo removes the whole diagram',
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a text with a mistake says its line and cannot be drawn', (
    tester,
  ) async {
    final shell = await pumpApp(tester, await memoryServices(), width: 360);
    final s = shell.newDocument(profile: BoardProfile.board);
    await frames(tester);
    final revision = s.document.revision;
    s.controller.run(ShellCommand.insertMermaid);
    await frames(tester, 12);

    await tester.enterText(
      _key('mermaid:text'),
      'flowchart TD\n  A --> B\n  B -> C',
    );
    await frames(tester);
    final problem = tester.widget<Text>(_key('mermaid:problem'));
    expect(problem.data, contains('Line 3'));
    expect(_key('mermaid:ready'), findsNothing);

    await tester.tap(_key('mermaid:insert'), warnIfMissed: false);
    await frames(tester);
    expect(_key('mermaid:text'), findsOneWidget, reason: 'still open');
    expect(s.document.revision, revision);

    await tester.enterText(
      _key('mermaid:text'),
      'gantt\n  section One\n  A task: 2d',
    );
    await frames(tester);
    expect(
      tester.widget<Text>(_key('mermaid:problem')).data,
      contains('gantt'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('what will not be in the drawing is listed before anything is '
      'inserted, and the rest is drawn', (tester) async {
    final shell = await pumpApp(tester, await memoryServices(), width: 800);
    final s = shell.newDocument(profile: BoardProfile.diagram);
    await frames(tester);
    s.controller.run(ShellCommand.insertMermaid);
    await frames(tester, 12);
    await tester.enterText(
      _key('mermaid:text'),
      'sequenceDiagram\n  A->>B: Hi\n  link A: Wiki @ https://x.test\n'
      '  B-->>A: Hello\n  ??? what',
    );
    await frames(tester);
    expect(_key('mermaid:ready'), findsOneWidget);
    Finder said(String text) => find.descendant(
      of: _key('mermaid:notDrawn'),
      matching: find.textContaining(text),
    );
    expect(said('2 lines'), findsOneWidget);
    expect(said('Line 3: link A: Wiki @ https://x.test'), findsOneWidget);
    expect(said('Line 5: ??? what'), findsOneWidget);

    await tester.tap(_key('mermaid:insert'));
    await frames(tester, 12);
    final shapes = s.document.allNodes.whereType<ShapeNode>();
    expect(shapes.where((n) => n.shape == 'uml.lifeline'), hasLength(2));
    expect(s.document.allNodes.whereType<ConnectorNode>(), hasLength(2));

    s.controller.run(ShellCommand.insertMermaid);
    await frames(tester, 12);
    await tester.enterText(
      _key('mermaid:text'),
      'erDiagram\n  A ||--o{ B : has',
    );
    await frames(tester);
    expect(_key('mermaid:ready'), findsOneWidget);
    expect(_key('mermaid:notDrawn'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Paste fills the field from the clipboard', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => call.method == 'Clipboard.getData'
          ? <String, Object?>{'text': _flow}
          : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final shell = await pumpApp(tester, await memoryServices(), width: 800);
    final s = shell.newDocument(profile: BoardProfile.diagram);
    await frames(tester);
    s.controller.run(ShellCommand.insertMermaid);
    await frames(tester, 12);
    await tester.tap(_key('mermaid:paste'));
    await frames(tester);
    expect(_key('mermaid:ready'), findsOneWidget);
  });

  testWidgets('closing the sheet draws nothing; a notebook does not offer '
      'it', (tester) async {
    final shell = await pumpApp(tester, await memoryServices());
    final s = shell.newDocument(profile: BoardProfile.diagram);
    await frames(tester);
    final revision = s.document.revision;
    shell.askMermaid = () async => null;
    await shell.insertMermaid(s);
    expect(s.document.revision, revision);

    final notebook = shell.newDocument(profile: BoardProfile.notebook);
    await frames(tester);
    expect(shell.canInsertMermaid(notebook), isFalse);
    var asked = false;
    shell.askMermaid = () async {
      asked = true;
      return null;
    };
    await shell.insertMermaid(notebook);
    expect(asked, isFalse);
  });
}
