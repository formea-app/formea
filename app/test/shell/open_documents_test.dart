import 'package:board_app/ai/ai_actions_left.dart';
import 'package:board_app/l10n/generated/app_l10n.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_app/templates/templates.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

void main() {
  testWidgets('the shown document is in view with many open', (tester) async {
    final services = await memoryServices();
    final shell = await pumpApp(tester, services, width: 900);
    for (var i = 0; i < 9; i++) {
      shell.newDocument(profile: BoardProfile.board).rename('Document $i');
    }
    await frames(tester, 12);

    void expectInView() {
      final tab = tester.getRect(
        find.byKey(ValueKey('tab:${shell.active!.source.key}')),
      );
      expect(tab.left, greaterThanOrEqualTo(0));
      expect(tab.right, lessThanOrEqualTo(900));
    }

    expectInView();
    shell.activate(shell.sessions.first);
    await frames(tester, 12);
    expectInView();
    shell.activate(shell.sessions.last);
    await frames(tester, 12);
    expectInView();
    expect(tester.takeException(), isNull);
  });

  test('client and server: no wire goes over a third shape', () {
    for (final locale in AppL10n.supportedLocales) {
      final c = EditorController(
        document: Document.blank(profile: BoardProfile.diagram),
        shapes: StandardShapes.registry(),
      );
      documentTemplates
          .firstWhere((t) => t.id == 'clientServer')
          .buildInto(c, lookupAppL10n(locale));
      final shapes = c.document.allNodes.whereType<ShapeNode>().toList();
      final wires = c.document.allNodes.whereType<ConnectorNode>().toList();
      expect(shapes, hasLength(6));
      expect(wires, hasLength(6));
      for (final wire in wires) {
        final ends = {
          for (final end in [wire.from, wire.to])
            if (end case BoundEndpoint(:final node)) node,
        };
        final points = c.scene.routeOf(wire.id).points;
        for (final s in shapes.where((s) => !ends.contains(s.id))) {
          final box = c.scene.boundsOf(s.id);
          for (var i = 1; i < points.length; i++) {
            for (var k = 0; k <= 50; k++) {
              final p = points[i - 1] + (points[i] - points[i - 1]) * (k / 50);
              expect(
                p.x > box.left &&
                    p.x < box.right &&
                    p.y > box.top &&
                    p.y < box.bottom,
                isFalse,
                reason: '$locale: a wire over "${s.text.plainText}"',
              );
            }
          }
        }
      }
      c.dispose();
    }
  });

  testWidgets('the actions left are said, and nothing without an answer', (
    tester,
  ) async {
    Future<void> show(Future<int?> Function()? load) async {
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          localizationsDelegates: AppL10n.localizationsDelegates,
          supportedLocales: AppL10n.supportedLocales,
          home: AiActionsLeft(load: load),
        ),
      );
      await tester.pumpAndSettle();
    }

    await show(() async => 87);
    expect(find.text('87 AI actions left this month.'), findsOneWidget);
    await show(() async => null);
    expect(find.byKey(const ValueKey('ai:left')), findsNothing);
    await show(null);
    expect(find.byKey(const ValueKey('ai:left')), findsNothing);
  });

  test('going home saves the document with a new picture', () async {
    final services = await memoryServices();
    final shell = ShellController(services);
    final session = shell.newDocument(profile: BoardProfile.board);
    session.controller.insertShape('basic.rect');
    await session.save(withPreview: true);
    session.controller.insertShape('basic.ellipse');
    expect(session.isDirty, isTrue);
    shell.activate(null);
    await pumpEventQueue();
    await session.save();
    expect(session.isDirty, isFalse);
    shell.dispose();
  });
}
