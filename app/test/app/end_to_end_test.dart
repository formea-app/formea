import 'package:board_app/shell/shell_controller.dart';
import 'package:board_core/board_core.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

Future<void> chord(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await frames(tester);
}

Future<void> typeLabel(
  WidgetTester tester,
  ShellController shell,
  NodeId id,
  String text,
) async {
  final c = shell.active!.controller;
  c.beginTextEdit(id, selectAll: true);
  await frames(tester);
  final field = find.descendant(
    of: find.byType(BoardView),
    matching: find.byType(EditableText),
  );
  expect(field, findsOneWidget);
  await tester.enterText(field, text);
  await frames(tester);
  c.commitTextEdit();
  await frames(tester);
}

void main() {
  testWidgets('a diagram survives closing and reopening', (tester) async {
    final services = await memoryServices();
    final shell = await pumpApp(tester, services, width: 1400);

    await tester.tap(find.byKey(const ValueKey('home:new:diagram')));
    await frames(tester);
    final session = shell.active!;
    final c = session.controller;
    expect(c.document.root.profile, BoardProfile.diagram);

    final a = c.insertShape('flow.process', center: const Vec2(-160, 0));
    final b = c.insertShape('flow.decision', center: const Vec2(160, 0));
    c.select([a, b]);
    c.run('insert.connector');
    await frames(tester);
    expect(c.document.allNodes.whereType<ConnectorNode>(), hasLength(1));

    await typeLabel(tester, shell, a, 'Start');
    expect(documentJson(c.document), contains('Start'));
    await typeLabel(tester, shell, b, 'Oops');
    expect(documentJson(c.document), contains('Oops'));
    await chord(tester, LogicalKeyboardKey.keyZ);
    expect(documentJson(c.document), isNot(contains('Oops')));
    expect(documentJson(c.document), contains('Start'));

    await tester.tap(find.byKey(const ValueKey('workspace:title')));
    await frames(tester);
    await tester.enterText(find.byKey(const ValueKey('rename:field')), 'Plan');
    await tester.tap(find.byKey(const ValueKey('rename:ok')));
    await frames(tester);
    expect(session.title, 'Plan');

    await chord(tester, LogicalKeyboardKey.keyS);
    expect(session.isDirty, isFalse);
    final id = services.library.documents.single.id;
    expect(services.library.entry(id)!.title, 'Plan');
    final saved = documentJson(c.document);

    await tester.tap(find.byKey(ValueKey('tab:close:${session.source.key}')));
    await frames(tester);
    expect(shell.active, isNull);
    expect(shell.sessions, isEmpty);
    expect(find.text('Plan'), findsWidgets);

    await tester.tap(find.byKey(ValueKey('entry:$id')));
    await frames(tester);
    final reopened = shell.active!;
    expect(reopened, isNot(same(session)));
    expect(reopened.title, 'Plan');
    expect(documentJson(reopened.document), saved);
    expect(tester.takeException(), isNull);
  });
}
